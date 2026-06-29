import AppKit
import SwiftUI

struct MenuBarContentView: View {
    @EnvironmentObject private var store: TidyStore
    @Environment(\.openWindow) private var openWindow

    var body: some View {
        VStack(alignment: .leading) {
            Text("TidyDesk")
                .font(.headline)

            Divider()

            Label("\(store.todayCount) new today", systemImage: "clock")
            Label("\(store.installerCount) installers", systemImage: "externaldrive")
            Label("\(store.largeFileCount) large files", systemImage: "archivebox")

            Divider()

            Button("Open TidyDesk") {
                openWindow(id: "main")
                NSApp.activate(ignoringOtherApps: true)
            }

            Button("Scan Now") {
                store.scan()
            }
            .disabled(store.isBusy)

            Button("Organize Selected") {
                store.organizeSelected()
            }
            .disabled(!store.hasSelectedMoveableItems)

            Button("Undo Last Organize") {
                store.undoLastOrganize()
            }
            .disabled(!store.canUndoLastOrganize)

            Divider()

            Button("Settings") {
                NSApp.sendAction(Selector(("showSettingsWindow:")), to: nil, from: nil)
                NSApp.activate(ignoringOtherApps: true)
            }

            Button("Quit TidyDesk") {
                NSApp.terminate(nil)
            }
        }
        .padding(6)
    }
}
