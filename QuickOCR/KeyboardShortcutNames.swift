internal import AppKit
import KeyboardShortcuts

extension KeyboardShortcuts.Name {
    static let captureOCR = Self(
        "captureOCR",
        initial: .init(
            .two,
            modifiers: [.command, .shift]
        )
    )
}
