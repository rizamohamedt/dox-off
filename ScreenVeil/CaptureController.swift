import AppKit
import Combine
import CoreMedia
import ScreenCaptureKit
@MainActor
final class CaptureController: ObservableObject {
    @Published var frame: NSImage?
    @Published var isCapturing = false
    @Published var status = "Choose a window or display in the macOS picker to begin."
    @Published var hasError = false
    @Published var hasSource = false
    @Published var isChoosingWindow = false
    @Published var sourceName = "No window selected"
    @Published var isDisplaySource = false
    @Published var customTerms = UserDefaults.standard.string(forKey: "customTerms") ?? "" { didSet { UserDefaults.standard.set(customTerms, forKey: "customTerms") } }
    @Published var hideEmails = UserDefaults.standard.object(forKey: "hideEmails") as? Bool ?? true { didSet { UserDefaults.standard.set(hideEmails, forKey: "hideEmails") } }
    @Published var hideNumbers = UserDefaults.standard.object(forKey: "hideNumbers") as? Bool ?? true { didSet { UserDefaults.standard.set(hideNumbers, forKey: "hideNumbers") } }
    @Published var hideAddresses = UserDefaults.standard.object(forKey: "hideAddresses") as? Bool ?? true { didSet { UserDefaults.standard.set(hideAddresses, forKey: "hideAddresses") } }
    @Published var hideMoney = UserDefaults.standard.object(forKey: "hideMoney") as? Bool ?? true { didSet { UserDefaults.standard.set(hideMoney, forKey: "hideMoney") } }

    private var stream: SCStream?
    private var output: RedactingStreamOutput?
    private var selectedFilter: SCContentFilter?
    private var pickerObserver: SourcePickerObserver?

    init() {}

    func chooseWindow() {
        guard !isChoosingWindow else { return }
        isChoosingWindow = true
        let picker = SCContentSharingPicker.shared
        var config = SCContentSharingPickerConfiguration()
        config.allowedPickerModes = [.singleWindow, .singleDisplay]
        if let bundleID = Bundle.main.bundleIdentifier { config.excludedBundleIDs = [bundleID] }
        config.allowsChangingSelectedContent = false
        picker.defaultConfiguration = config
        if let pickerObserver { picker.remove(pickerObserver) }
        let observer = SourcePickerObserver { [weak self] result in
            Task { @MainActor [weak self] in
                guard let self else { return }
                self.isChoosingWindow = false
                switch result {
                case .selected(let filter):
                    guard filter.style == .window || filter.style == .display else {
                        self.hasError = true
                        self.status = "Choose a window or a display to protect."
                        return
                    }
                    self.selectedFilter = filter
                    self.hasSource = true
                    self.isDisplaySource = filter.style == .display
                    if filter.style == .display {
                        self.sourceName = "Entire display"
                    } else if #available(macOS 15.2, *), let window = filter.includedWindows.first {
                        self.sourceName = window.title ?? "Selected window"
                    } else {
                        self.sourceName = "Selected window"
                    }
                    self.hasError = false
                    self.status = "Source ready. Review your selection, then start protection."
                case .cancelled:
                    self.status = "Window selection cancelled."
                case .failed(let error):
                    self.hasError = true
                    self.status = "Could not open the window picker: \(error.localizedDescription)"
                }
            }
        }
        pickerObserver = observer
        picker.add(observer)
        picker.isActive = true
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 250_000_000)
            guard isChoosingWindow else { return }
            picker.present(using: .window)
        }
        status = "Choose a window or display in the macOS picker."
    }

    func cancelPicker() {
        guard isChoosingWindow else { return }
        SCContentSharingPicker.shared.isActive = false
        isChoosingWindow = false
        status = "Source selection cancelled."
    }

    func start() async {
        guard let filter = selectedFilter else { return }
        await stop()
        frame = nil
        hasError = false
        status = "Starting capture…"

        let configuration = SCStreamConfiguration()
        configuration.width = max(320, Int(filter.contentRect.width * CGFloat(filter.pointPixelScale)))
        configuration.height = max(240, Int(filter.contentRect.height * CGFloat(filter.pointPixelScale)))
        configuration.minimumFrameInterval = CMTime(value: 1, timescale: 5)
        configuration.queueDepth = 3
        configuration.showsCursor = false
        configuration.pixelFormat = kCVPixelFormatType_32BGRA

        let options = RedactionOptions(
            hideEmails: hideEmails, hideNumbers: hideNumbers,
            hideAddresses: hideAddresses, hideMoney: hideMoney,
            customTerms: customTerms.split(separator: ",").map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
        )
        let output = RedactingStreamOutput(options: options, onFrame: { [weak self] image in
            Task { @MainActor [weak self] in
                guard let self, self.isCapturing else { return }
                self.frame = image
                self.status = "Private preview is live. Share the Dox Off Safe View window."
            }
        }, onStop: { [weak self] error in
            Task { @MainActor [weak self] in
                guard let self, self.isCapturing else { return }
                self.isCapturing = false
                self.frame = nil
                self.hasError = true
                self.status = "Capture stopped: \(error.localizedDescription)"
            }
        })
        let stream = SCStream(filter: filter,
                              configuration: configuration, delegate: output)
        do {
            try stream.addStreamOutput(output, type: .screen,
                                       sampleHandlerQueue: DispatchQueue(label: "ScreenVeil.frames", qos: .userInitiated))
            try await stream.startCapture()
            self.stream = stream
            self.output = output
            isCapturing = true
            status = "Checking the first frame…"
        } catch {
            frame = nil
            hasError = true
            status = "Could not capture that window: \(error.localizedDescription)"
        }
    }

    func stop() async {
        isCapturing = false
        frame = nil
        if let stream {
            try? await stream.stopCapture()
        }
        stream = nil
        output = nil
        status = "Private preview is off."
    }
}

private enum PickerResult {
    case selected(SCContentFilter)
    case cancelled
    case failed(Error)
}

private final class SourcePickerObserver: NSObject, SCContentSharingPickerObserver {
    let onResult: (PickerResult) -> Void
    init(onResult: @escaping (PickerResult) -> Void) { self.onResult = onResult }

    func contentSharingPicker(_ picker: SCContentSharingPicker, didUpdateWith filter: SCContentFilter, for stream: SCStream?) {
        onResult(.selected(filter))
    }

    func contentSharingPicker(_ picker: SCContentSharingPicker, didCancelFor stream: SCStream?) {
        onResult(.cancelled)
    }

    func contentSharingPickerStartDidFailWithError(_ error: Error) {
        onResult(.failed(error))
    }
}

private final class RedactingStreamOutput: NSObject, SCStreamOutput, SCStreamDelegate {
    let options: RedactionOptions
    let onFrame: (NSImage) -> Void
    let onStop: (Error) -> Void
    private let context = CIContext(options: [.useSoftwareRenderer: false])

    init(options: RedactionOptions, onFrame: @escaping (NSImage) -> Void,
         onStop: @escaping (Error) -> Void) {
        self.options = options
        self.onFrame = onFrame
        self.onStop = onStop
    }

    func stream(_ stream: SCStream, didOutputSampleBuffer sampleBuffer: CMSampleBuffer,
                of type: SCStreamOutputType) {
        guard type == .screen,
              CMSampleBufferIsValid(sampleBuffer),
              let pixelBuffer = sampleBuffer.imageBuffer else { return }
        let status = (CMSampleBufferGetSampleAttachmentsArray(sampleBuffer, createIfNecessary: false) as? [[SCStreamFrameInfo: Any]])?.first?[.status] as? Int
        guard status == SCFrameStatus.complete.rawValue else { return }

        let image = CIImage(cvPixelBuffer: pixelBuffer)
        guard let cgImage = context.createCGImage(image, from: image.extent),
              let safeFrame = Redactor.redact(cgImage, options: options) else { return }
        onFrame(safeFrame)
    }

    func stream(_ stream: SCStream, didStopWithError error: Error) {
        onStop(error)
    }
}
