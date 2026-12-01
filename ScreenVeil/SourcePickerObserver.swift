import ScreenCaptureKit

enum PickerResult {
    case selected(SCContentFilter)
    case cancelled
    case failed(Error)
}

final class SourcePickerObserver: NSObject, SCContentSharingPickerObserver {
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

