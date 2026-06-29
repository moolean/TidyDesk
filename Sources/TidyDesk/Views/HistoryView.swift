import SwiftUI
import TidyDeskCore

struct HistoryView: View {
    @EnvironmentObject private var store: TidyStore

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            VStack(alignment: .leading, spacing: 4) {
                Text("History")
                    .font(.largeTitle.bold())
                Text("Recent organize actions are stored locally.")
                    .foregroundStyle(.secondary)
            }
            .padding(20)

            if store.history.isEmpty {
                VStack(spacing: 8) {
                    Image(systemName: "clock.arrow.circlepath")
                        .font(.system(size: 42))
                        .foregroundStyle(.secondary)
                    Text("No activity yet")
                        .font(.title2.bold())
                Text("Moved files will appear here after you organize selected items.")
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                List(store.history) { entry in
                    HistoryRow(entry: entry)
                }
                .listStyle(.inset)
            }
        }
    }
}

private struct HistoryRow: View {
    let entry: TidyHistoryEntry

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: iconName)
                .foregroundStyle(color)
                .frame(width: 24)

            VStack(alignment: .leading, spacing: 4) {
                Text(entry.source.lastPathComponent)
                    .font(.headline)
                    .lineLimit(1)
                Text(entry.message)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }

            Spacer()

            Text(TidyFormatters.dateString(entry.timestamp))
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding(.vertical, 6)
    }

    private var iconName: String {
        switch entry.status {
        case .moved:
            "checkmark.circle"
        case .skipped:
            "minus.circle"
        case .failed:
            "xmark.octagon"
        case .restored:
            "arrow.uturn.backward.circle"
        }
    }

    private var color: Color {
        switch entry.status {
        case .moved:
            .green
        case .skipped:
            .secondary
        case .failed:
            .red
        case .restored:
            .blue
        }
    }
}
