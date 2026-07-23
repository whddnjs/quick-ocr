internal import AppKit
import SwiftUI

@main
struct QuickOCRApp: App {
    @StateObject private var appModel: AppModel
    @StateObject private var loginItemManager: LoginItemManager

    init() {
        let appModel = AppModel()
        let loginItemManager = LoginItemManager()

        _appModel = StateObject(
            wrappedValue: appModel
        )

        _loginItemManager = StateObject(
            wrappedValue: loginItemManager
        )
    }

    var body: some Scene {
        MenuBarExtra(
            "Quick OCR",
            systemImage: "text.viewfinder"
        ) {
            SettingsLink {
                Text("설정")
            }

            Divider()

            Button("종료") {
                NSApplication.shared.terminate(nil)
            }
            .keyboardShortcut("q")
        }

        Settings {
            SettingsView(
                loginItemManager: loginItemManager
            )
        }
    }
}
