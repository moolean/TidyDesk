import AppKit
import SwiftUI
import TidyDeskCore

struct PlanView: View {
    @EnvironmentObject private var store: TidyStore
    let category: FileCategory?

    private var visibleItems: [TidyPlanItem] {
        guard let category else {
            return store.plan.items
        }
        if category == .largeFile {
            return store.plan.items.filter { $0.file.isLargeFile }
        }
        return store.plan.items.filter { $0.file.category == category }
    }

    var body: some View {
        ZStack {
            Color(nsColor: .controlBackgroundColor)
                .opacity(0.55)
                .ignoresSafeArea()

            VStack(spacing: 0) {
                HeaderView(category: category, visibleItems: visibleItems)

                if let lastError = store.lastError {
                    PermissionBanner(message: lastError)
                        .padding(.horizontal, 20)
                        .padding(.bottom, 12)
                }

                if store.isBusy {
                    ProgressView(progressText)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else if !store.hasScanned {
                    EmptyStateView(
                        title: "Ready to scan",
                        message: "TidyDesk previews a plan before moving anything."
                    )
                } else if visibleItems.isEmpty {
                    EmptyStateView(
                        title: "Nothing here",
                        message: "No matching files were found in the selected folders."
                    )
                } else {
                    List {
                        ForEach(visibleItems) { item in
                            PlanRow(
                                item: item,
                                isSelected: Binding(
                                    get: { store.selectedPlanItemIDs.contains(item.id) },
                                    set: { newValue in
                                        if newValue {
                                            store.selectedPlanItemIDs.insert(item.id)
                                        } else {
                                            store.selectedPlanItemIDs.remove(item.id)
                                        }
                                    }
                                )
                            )
                            .listRowSeparator(.hidden)
                            .listRowBackground(Color.clear)
                            .listRowInsets(EdgeInsets(top: 5, leading: 18, bottom: 5, trailing: 18))
                        }
                    }
                    .scrollContentBackground(.hidden)
                    .listStyle(.plain)
                }
            }
        }
    }

    private var progressText: String {
        if store.isOrganizing {
            return "Organizing selected files..."
        }
        if store.isRestoring {
            return "Restoring previous organize action..."
        }
        return "Scanning selected folders..."
    }
}

private struct HeaderView: View {
    @EnvironmentObject private var store: TidyStore
    let category: FileCategory?
    let visibleItems: [TidyPlanItem]

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(alignment: .center, spacing: 14) {
                HeroIcon(category: category)

                VStack(alignment: .leading, spacing: 5) {
                    Text(category?.displayName ?? "Overview")
                        .font(.largeTitle.bold())
                    Text(summaryText)
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                }

                Spacer()

                StatusPill(title: "\(store.todayCount) today", systemImage: "clock")

                Button {
                    store.organizeSelected()
                } label: {
                    Label("Organize Selected", systemImage: "tray.and.arrow.down.fill")
                }
                .buttonStyle(.borderedProminent)
                .disabled(!store.hasSelectedMoveableItems)
            }

            HStack(spacing: 12) {
                SummaryTile(title: "Found", value: "\(visibleItems.count)", systemImage: "doc", color: .blue)
                SummaryTile(title: "Moveable", value: "\(visibleItems.filter(\.isMoveable).count)", systemImage: "checkmark.circle", color: .green)
                SummaryTile(title: "Selected", value: "\(store.selectedMoveableItems.count)", systemImage: "checklist", color: .teal)
                SummaryTile(title: "Review", value: "\(visibleItems.filter { !$0.isMoveable }.count)", systemImage: "exclamationmark.triangle", color: .orange)
            }
        }
        .padding(22)
        .background(.thinMaterial)
    }

    private var summaryText: String {
        if visibleItems.isEmpty {
            return "No file movements are planned until you scan selected folders."
        }
        return "Review the plan below. TidyDesk moves only selected, moveable files."
    }
}

private struct HeroIcon: View {
    let category: FileCategory?

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 8)
                .fill((category?.accentColor ?? .teal).opacity(0.18))
            RoundedRectangle(cornerRadius: 8)
                .strokeBorder((category?.accentColor ?? .teal).opacity(0.35))
            Image(systemName: category?.symbolName ?? "tray.full")
                .font(.system(size: 28, weight: .semibold))
                .foregroundStyle(category?.accentColor ?? .teal)
        }
        .frame(width: 58, height: 58)
    }
}

private struct StatusPill: View {
    let title: String
    let systemImage: String

    var body: some View {
        Label(title, systemImage: systemImage)
            .font(.callout.weight(.medium))
            .foregroundStyle(.secondary)
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(.regularMaterial, in: Capsule())
    }
}

private struct SummaryTile: View {
    let title: String
    let value: String
    let systemImage: String
    let color: Color

    var body: some View {
        HStack(spacing: 10) {
            ZStack {
                RoundedRectangle(cornerRadius: 6)
                    .fill(color.opacity(0.16))
                Image(systemName: systemImage)
                    .font(.title3)
                    .foregroundStyle(color)
            }
            .frame(width: 34, height: 34)

            VStack(alignment: .leading, spacing: 2) {
                Text(value)
                    .font(.title3.bold())
                Text(title)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer(minLength: 0)
        }
        .padding(14)
        .frame(maxWidth: .infinity, minHeight: 76)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 8))
        .overlay {
            RoundedRectangle(cornerRadius: 8)
                .strokeBorder(.white.opacity(0.08))
        }
    }
}

private struct PlanRow: View {
    let item: TidyPlanItem
    @Binding var isSelected: Bool

    var body: some View {
        HStack(spacing: 12) {
            Toggle("", isOn: $isSelected)
                .labelsHidden()
                .disabled(!item.isMoveable)

            ZStack {
                RoundedRectangle(cornerRadius: 7)
                    .fill(item.file.category.accentColor.opacity(item.isMoveable ? 0.18 : 0.08))
                Image(systemName: item.file.category.symbolName)
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(item.isMoveable ? item.file.category.accentColor : .secondary)
            }
            .frame(width: 40, height: 40)

            VStack(alignment: .leading, spacing: 4) {
                Text(item.file.name)
                    .font(.headline)
                    .lineLimit(1)
                HStack(spacing: 8) {
                    Text(item.file.category.displayName)
                        .font(.caption.weight(.medium))
                        .foregroundStyle(item.file.category.accentColor)
                    if item.file.isLargeFile {
                        Label("Large", systemImage: "internaldrive")
                            .font(.caption.weight(.medium))
                            .foregroundStyle(.orange)
                    }
                    Text(detailText)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 4) {
                Text(TidyFormatters.fileSize(item.file.size))
                    .font(.callout)
                Text(item.file.category.displayName)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Button {
                AppKitBridge.revealInFinder(item.file.url)
            } label: {
                Label("Reveal", systemImage: "finder")
            }
            .labelStyle(.iconOnly)
            .buttonStyle(.borderless)
            .help("Reveal in Finder")
        }
        .padding(12)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 8))
        .overlay {
            RoundedRectangle(cornerRadius: 8)
                .strokeBorder(item.isMoveable ? item.file.category.accentColor.opacity(0.18) : Color.secondary.opacity(0.10))
        }
    }

    private var detailText: String {
        if let destinationURL = item.destinationURL {
            return "To \(destinationURL.deletingLastPathComponent().path)"
        }
        return item.note
    }

}

private struct PermissionBanner: View {
    let message: String

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: "exclamationmark.triangle")
            Text(message)
            Spacer()
        }
        .padding(12)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 8))
    }
}

private struct EmptyStateView: View {
    let title: String
    let message: String

    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: "tray")
                .font(.system(size: 42))
                .foregroundStyle(.secondary)
            Text(title)
                .font(.title2.bold())
            Text(message)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
