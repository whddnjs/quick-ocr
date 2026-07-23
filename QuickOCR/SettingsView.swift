import KeyboardShortcuts
import SwiftUI

struct SettingsView: View {
    @ObservedObject var loginItemManager: LoginItemManager

    var body: some View {
        VStack(alignment: .leading, spacing: 24) {

            Text("일반")
                .font(.headline)

            Toggle("로그인할 때 자동 실행", isOn: launchAtLoginBinding)

            Divider()

            Text("단축키")
                .font(.headline)

            KeyboardShortcuts.Recorder(
                "영역 선택",
                name: .captureOCR
            )

            Spacer()
        }
        .padding(24)
        .frame(width: 440, height: 220)
        .onAppear {
            loginItemManager.refreshStatus()
        }
    }

    private var launchAtLoginBinding: Binding<Bool> {
        Binding(
            get: {
                loginItemManager.isEnabled
            },
            set: { newValue in
                loginItemManager.setEnabled(newValue)
            }
        )
    }
}
