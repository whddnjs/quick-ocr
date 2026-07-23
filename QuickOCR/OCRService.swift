import CoreGraphics
import Foundation
import Vision

enum OCRError: LocalizedError {
    case noTextFound
    case invalidResult

    var errorDescription: String? {
        switch self {
        case .noTextFound:
            return "선택한 영역에서 텍스트를 찾지 못했어."

        case .invalidResult:
            return "OCR 결과를 읽는 중 문제가 발생했어."
        }
    }
}

struct OCRService {
    static func recognizeText(from image: CGImage) async throws -> String {
        try await Task.detached(priority: .userInitiated) {
            var recognizedLines: [String] = []
            var requestError: Error?

            let request = VNRecognizeTextRequest { request, error in
                if let error {
                    requestError = error
                    return
                }

                guard
                    let observations =
                        request.results as? [VNRecognizedTextObservation]
                else {
                    return
                }

                recognizedLines = observations.compactMap { observation in
                    observation.topCandidates(1).first?.string
                }
            }

            request.recognitionLevel = .accurate
            request.recognitionLanguages = [
                "en-US",
                "ko-KR"
            ]
            
            request.usesLanguageCorrection = true
            request.automaticallyDetectsLanguage = true

            let handler = VNImageRequestHandler(
                cgImage: image,
                orientation: .up,
                options: [:]
            )

            try handler.perform([request])

            if let requestError {
                throw requestError
            }

            let result = recognizedLines
                .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
                .filter { !$0.isEmpty }
                .joined(separator: "\n")
                .trimmingCharacters(in: .whitespacesAndNewlines)

            guard !result.isEmpty else {
                throw OCRError.noTextFound
            }

            return result
        }.value
    }
}
