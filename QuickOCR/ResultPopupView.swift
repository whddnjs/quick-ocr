import SwiftUI

struct ResultPopupView: View {
    @ObservedObject var appModel: AppModel

    var body: some View {
        VStack(spacing: 16) {
            resultEditor

            buttonArea
        }
        .padding(.horizontal, 20)
        .padding(.top, 20)
        .padding(.bottom, 24)
        .frame(
            minWidth: 420,
            idealWidth: 480,
            minHeight: 250,
            idealHeight: 300
        )
    }

    private var resultEditor: some View {
        TextEditor(text: $appModel.recognizedText)
            .font(.system(.body, design: .monospaced))
            .scrollContentBackground(.hidden)
            .padding(8)
            .background {
                RoundedRectangle(cornerRadius: 8)
                    .fill(Color(nsColor: .textBackgroundColor))
            }
            .overlay {
                RoundedRectangle(cornerRadius: 8)
                    .stroke(Color.secondary.opacity(0.2))
            }
            .frame(minHeight: 170)
    }

    private var buttonArea: some View {
        HStack {
            Button {
                appModel.startCapture()
            } label: {
                Label("다시 선택", systemImage: "viewfinder")
                    .frame(minWidth: 100)
            }

            Spacer(minLength: 40)

            Button {
                appModel.copyText()
            } label: {
                Label(
                    appModel.didCopy ? "복사 완료" : "복사",
                    systemImage: appModel.didCopy
                        ? "checkmark"
                        : "doc.on.doc"
                )
                .frame(minWidth: 100)
            }
            .keyboardShortcut(.return, modifiers: [.command])
            .disabled(appModel.recognizedText.isEmpty)
        }
    }
}
