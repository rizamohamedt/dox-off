# Architecture

Dox Off is a local macOS capture pipeline. The main window configures it; the separate Safe View window is the only output intended for a meeting app.

```text
macOS content picker
       ↓ SCContentFilter
ScreenCaptureKit stream
       ↓ complete CMSampleBuffer frames
Core Image → CGImage
       ↓
Vision text recognition
       ↓ matching + black rectangles
Safe View window
       ↓
user selects Safe View in Discord / meeting app
```

## Source selection

`CaptureController` only uses the filter returned by `SCContentSharingPicker`. The picker offers one window or one display and is opened after a user action. The app does not call the global screen access request or enumerate every window at startup. A source is selected before capture starts, which gives the user a chance to inspect its name. The picker can be canceled and reopened.

The selected filter remains in memory. It is never serialized. When the app relaunches, the user selects a source again.

## Frame path

`RedactingStreamOutput` accepts only complete screen frames, converts the pixel buffer to a `CGImage`, then calls `Redactor`. `Redactor` runs Vision text recognition and paints opaque black rectangles over observations whose text matches the configured rules. The output callback receives only the redacted image. If OCR or image creation fails, that frame is dropped; an unchecked image is never published to Safe View.

Capture is configured for five frames per second. OCR runs on a dedicated user-initiated queue. The UI publishes the resulting `NSImage` on the main actor. Rule values are snapshotted at capture start so one stream does not change behavior halfway through a call.

## Windows and privacy boundary

The main window contains controls and a fictional sample. The Safe View window contains the processed live frame. A meeting app must capture Safe View. Capturing the original source or the entire unprocessed desktop bypasses redaction.

On macOS 15 and later, once the first redacted frame exists, the app uses SwiftUI's required window sharing offer to ask an available ScreenCaptureKit session to share Safe View. If no compatible session accepts the offer, Safe View opens normally and the person must stop the original share and choose Safe View in the meeting app. The app never equates an active local capture with a protected outgoing call; the meeting preview is the source of truth. A previous display share may remain active even if Safe View is offered.

For display capture, put Safe View on another monitor; otherwise it can appear inside the display being captured. Dox Off does not replace another app's system sharing picker.

Captured frames are not written to disk or sent to a server. Rule choices and custom phrases are stored in macOS user defaults. The sample screenshots are fictional and checked into the repository.

## Failure modes

- ScreenCaptureKit can stop a stream if the selected content disappears or macOS revokes access; the controller clears the frame and reports the error.
- OCR may miss small, stylized, moving, or image-based text. The user must review the actual Safe View before sharing.
- A source picker dismissal leaves capture stopped. The primary action becomes available again so the picker can be reopened.
- An entire display is a broader source than a single window. The UI calls out the mirror-loop risk.
