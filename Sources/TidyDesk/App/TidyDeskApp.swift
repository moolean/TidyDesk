import AppKit
import SwiftUI
import TidyDeskCore

@main
struct TidyDeskApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    @StateObject private var store = TidyStore()

    var body: some Scene {
        WindowGroup("TidyDesk", id: "main") {
            ContentView()
                .environmentObject(store)
                .frame(minWidth: 900, minHeight: 560)
                .task {
                    store.scan()
                }
        }
        .commands {
            CommandMenu("TidyDesk") {
                Button("Scan Now") {
                    store.scan()
                }
                .keyboardShortcut("r", modifiers: [.command])

                Button("Organize Selected") {
                    store.organizeSelected()
                }
                .keyboardShortcut("o", modifiers: [.command])
                .disabled(!store.hasSelectedMoveableItems)

                Button("Undo Last Organize") {
                    store.undoLastOrganize()
                }
                .keyboardShortcut("z", modifiers: [.command])
                .disabled(!store.canUndoLastOrganize)
            }
        }

        MenuBarExtra {
            MenuBarContentView()
                .environmentObject(store)
        } label: {
            Label("TidyDesk", systemImage: "tray.and.arrow.down")
        }
        .menuBarExtraStyle(.menu)

        Settings {
            SettingsView()
                .environmentObject(store)
                .frame(width: 720, height: 520)
        }
    }
}

final class AppDelegate: NSObject, NSApplicationDelegate {
    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.applicationIconImage = NSImage(named: "TidyDesk")
        NSApp.setActivationPolicy(.regular)
        NSApp.activate(ignoringOtherApps: true)
    }
}
