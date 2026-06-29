import SwiftUI
import TidyDeskCore

enum TidySection: Hashable {
    case overview
    case category(FileCategory)
    case history
}

struct ContentView: View {
    @EnvironmentObject private var store: TidyStore
    @State private var selection: TidySection? = .overview

    var body: some View {
        NavigationSplitView {
            SidebarView(selection: $selection)
                .navigationSplitViewColumnWidth(min: 220, ideal: 240)
        } detail: {
            switch selection ?? .overview {
            case .overview:
                PlanView(category: nil)
            case .category(let category):
                PlanView(category: category)
            case .history:
                HistoryView()
            }
        }
        .toolbar {
            ToolbarItemGroup {
                Button {
                    store.scan()
                } label: {
                    Label("Scan", systemImage: "arrow.clockwise")
                }
                .disabled(store.isBusy)

                Button {
                    store.organizeSelected()
                } label: {
                    Label("Organize", systemImage: "tray.and.arrow.down.fill")
                }
                .disabled(!store.hasSelectedMoveableItems)

                Button {
                    store.undoLastOrganize()
                } label: {
                    Label("Undo", systemImage: "arrow.uturn.backward")
                }
                .disabled(!store.canUndoLastOrganize)
            }
        }
    }
}
