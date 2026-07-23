internal import AppKit
import Foundation
import KeyboardShortcuts
internal import Combine

@MainActor
final class AppModel: ObservableObject {
    @Published var recognizedText = ""
    @Published var statusMessage = ""
    @Published var isProcessing = false
    @Published var didCopy = false

    private var resultWindowController: ResultWindowController?

    init() {
        KeyboardShortcuts.onKeyUp(for: .captureOCR) { [weak self] in
            Task { @MainActor in
                self?.startCapture()
            }
        }
    }

    func startCapture() {
        guard !isProcessing else {
            return
        }

        isProcessing = true
        didCopy = false
        recognizedText = ""
        statusMessage = "영역을 선택해."

        closeResultPopup()

        Task {
            do {
                let image =
                    try await ScreenCaptureService.captureSelection()

                let text =
                    try await OCRService.recognizeText(from: image)

                recognizedText = text
                statusMessage = "텍스트 인식이 완료됐어."
                isProcessing = false

                showResultPopup()
            } catch ScreenCaptureError.cancelled {
                statusMessage = "영역 선택을 취소했어."
                isProcessing = false
            } catch {
                recognizedText = ""
                statusMessage = error.localizedDescription
                isProcessing = false
            }
        }
    }

    func copyText() {
        guard !recognizedText.isEmpty else {
            return
        }

        ClipboardService.copy(recognizedText)

        didCopy = true
        statusMessage = "클립보드에 복사했어."

        Task {
            try? await Task.sleep(for: .seconds(1.5))

            guard !Task.isCancelled else {
                return
            }

            didCopy = false
        }
    }

    func showResultPopup() {
        if resultWindowController == nil {
            resultWindowController =
                ResultWindowController(appModel: self)
        }

        resultWindowController?.show()
    }

    func closeResultPopup() {
        resultWindowController?.close()
    }
}
