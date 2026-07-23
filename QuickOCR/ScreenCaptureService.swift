internal import AppKit
import Foundation

enum ScreenCaptureError: LocalizedError {
    case cancelled
    case commandFailed(Int32)
    case imageLoadFailed

    var errorDescription: String? {
        switch self {
        case .cancelled:
            return "화면 영역 선택이 취소됐어."

        case .commandFailed(let status):
            return "화면 캡처에 실패했어. 종료 코드: \(status)"

        case .imageLoadFailed:
            return "캡처한 이미지를 불러오지 못했어."
        }
    }
}

struct ScreenCaptureService {
    static func captureSelection() async throws -> CGImage {
        try await Task.detached(priority: .userInitiated) {
            let temporaryURL = FileManager.default.temporaryDirectory
                .appendingPathComponent("quick-ocr-\(UUID().uuidString).png")

            defer {
                try? FileManager.default.removeItem(at: temporaryURL)
            }

            let process = Process()

            process.executableURL = URL(
                fileURLWithPath: "/usr/sbin/screencapture"
            )

            process.arguments = [
                "-i",
                "-x",
                temporaryURL.path
            ]

            try process.run()
            process.waitUntilExit()
            
            let fileExists = FileManager.default.fileExists(
                atPath: temporaryURL.path
            )

            guard process.terminationStatus == 0, fileExists else {
                throw ScreenCaptureError.cancelled
            }

            guard
                let image = NSImage(contentsOf: temporaryURL),
                let cgImage = image.cgImage(
                    forProposedRect: nil,
                    context: nil,
                    hints: nil
                )
            else {
                throw ScreenCaptureError.imageLoadFailed
            }

            return cgImage
        }.value
    }
}
