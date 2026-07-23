internal import AppKit
import SwiftUI

@MainActor
final class ResultWindowController: NSObject, NSWindowDelegate {
    private weak var appModel: AppModel?
    private var panel: NSPanel?

    init(appModel: AppModel) {
        self.appModel = appModel
        super.init()
    }

    func show() {
        guard let appModel else {
            return
        }

        if let panel {
            position(panel)
            panel.makeKeyAndOrderFront(nil)
            NSApp.activate(ignoringOtherApps: true)
            return
        }

        let rootView = ResultPopupView(appModel: appModel)

        let hostingController = NSHostingController(
            rootView: rootView
        )

        let panel = NSPanel(
            contentRect: NSRect(
                x: 0,
                y: 0,
                width: 480,
                height: 300
            ),
            styleMask: [
                .titled,
                .closable,
                .resizable
            ],
            backing: .buffered,
            defer: false
        )

        panel.title = "Quick OCR"

        panel.isFloatingPanel = true
        panel.level = .floating

        panel.isReleasedWhenClosed = false
        panel.hidesOnDeactivate = false

        panel.collectionBehavior = [
            .canJoinAllSpaces,
            .fullScreenAuxiliary
        ]

        panel.minSize = NSSize(
            width: 420,
            height: 250
        )

        panel.contentViewController = hostingController
        panel.delegate = self

        self.panel = panel

        position(panel)

        panel.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }

    func close() {
        panel?.orderOut(nil)
    }

    func windowWillClose(_ notification: Notification) {
        panel?.orderOut(nil)
    }

    private func position(_ panel: NSPanel) {
        guard let screen = NSScreen.main else {
            panel.center()
            return
        }

        let visibleFrame = screen.visibleFrame

        let x = visibleFrame.maxX
            - panel.frame.width
            - 20

        let y = visibleFrame.maxY
            - panel.frame.height
            - 20

        panel.setFrameOrigin(
            NSPoint(x: x, y: y)
        )
    }
}
