import SwiftUI
import TidyDeskCore

struct SettingsView: View {
    @EnvironmentObject private var store: TidyStore

    var body: some View {
        TabView {
            scanFolders
                .tabItem {
                    Label("Folders", systemImage: "folder")
                }

            rules
                .tabItem {
                    Label("Rules", systemImage: "slider.horizontal.3")
                }
        }
        .padding(20)
    }

    private var scanFolders: some View {
        VStack(alignment: .leading, spacing: 16) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Scan Folders")
                    .font(.title2.bold())
                Text("TidyDesk reads file metadata only and never moves files without confirmation.")
                    .foregroundStyle(.secondary)
            }

            List {
                ForEach(store.scanDirectories, id: \.self) { url in
                    HStack {
                        Image(systemName: "folder")
                        Text(url.path)
                            .lineLimit(1)
                        Spacer()
                        Button {
                            AppKitBridge.openFolder(url)
                        } label: {
                            Label("Open", systemImage: "arrow.up.forward.app")
                        }
                        .labelStyle(.iconOnly)
                        .buttonStyle(.borderless)
                        .help("Open folder")

                        Button {
                            store.removeScanDirectory(url)
                        } label: {
                            Label("Remove", systemImage: "minus.circle")
                        }
                        .labelStyle(.iconOnly)
                        .buttonStyle(.borderless)
                        .help("Remove folder")
                    }
                }
            }
            .frame(minHeight: 240)

            HStack {
                Button {
                    if let url = AppKitBridge.chooseDirectory() {
                        store.addScanDirectory(url)
                    }
                } label: {
                    Label("Add Folder", systemImage: "plus")
                }

                Button("Restore Defaults") {
                    store.resetDefaults()
                }

                Spacer()
            }
        }
    }

    private var rules: some View {
        VStack(alignment: .leading, spacing: 16) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Organize Rules")
                    .font(.title2.bold())
                Text("Edit extension-based rules. Large files appear as a badge without changing their category.")
                    .foregroundStyle(.secondary)
            }

            List {
                ForEach(store.rules) { rule in
                    RuleRow(rule: rule)
                }
            }
        }
    }
}

private struct RuleRow: View {
    @EnvironmentObject private var store: TidyStore
    let rule: TidyRule

    var body: some View {
        HStack(spacing: 12) {
            Toggle("", isOn: Binding(
                get: { rule.enabled },
                set: { store.setRuleEnabled(category: rule.category, enabled: $0) }
            ))
            .labelsHidden()
            .disabled(!rule.category.isMoveableByDefault)

            VStack(alignment: .leading, spacing: 4) {
                Text(rule.category.displayName)
                    .font(.headline)
                Text(rule.category.isMoveableByDefault ? rule.destinationURL.path : "Review only")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                if rule.category.isMoveableByDefault {
                    TextField(
                        "Extensions",
                        text: Binding(
                            get: { rule.extensions.joined(separator: ", ") },
                            set: { store.setRuleExtensions(category: rule.category, extensionsText: $0) }
                        )
                    )
                    .textFieldStyle(.roundedBorder)
                    .font(.caption)
                }
            }

            Spacer()

            Button {
                if let url = AppKitBridge.chooseDirectory() {
                    store.setRuleDestination(category: rule.category, destinationURL: url)
                }
            } label: {
                Label("Choose", systemImage: "folder.badge.gearshape")
            }
            .disabled(!rule.category.isMoveableByDefault)
        }
        .padding(.vertical, 4)
    }
}
