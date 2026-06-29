import SwiftUI
import TidyDeskCore

struct SidebarView: View {
    @EnvironmentObject private var store: TidyStore
    @Binding var selection: TidySection?

    var body: some View {
        List(selection: $selection) {
            Label("Overview", systemImage: "tray.full")
                .tag(TidySection.overview)

            Section("Categories") {
                ForEach(FileCategory.allCases) { category in
                    SidebarCategoryRow(
                        category: category,
                        count: count(for: category)
                    )
                    .tag(TidySection.category(category))
                }
            }

            Section("Activity") {
                Label("History", systemImage: "clock.arrow.circlepath")
                    .tag(TidySection.history)
            }
        }
        .listStyle(.sidebar)
    }

    private func count(for category: FileCategory) -> Int {
        if category == .largeFile {
            return store.plan.items.filter { $0.file.isLargeFile }.count
        }
        return store.plan.items.filter { $0.file.category == category }.count
    }
}

private struct SidebarCategoryRow: View {
    let category: FileCategory
    let count: Int

    var body: some View {
        HStack {
            Label(category.displayName, systemImage: category.symbolName)
            Spacer()
            if count > 0 {
                Text("\(count)")
                    .foregroundStyle(.secondary)
            }
        }
    }
}
