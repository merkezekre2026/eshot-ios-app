import SwiftUI

struct LinesView: View {
    @EnvironmentObject private var store: TransitStore

    var body: some View {
        NavigationStack {
            List {
                if store.isLoading {
                    ProgressView("Hatlar yükleniyor...")
                } else if store.filteredLines.isEmpty {
                    EmptyStateView(systemImage: "bus", title: "Hat bulunamadı", message: "Arama kriterini değiştirerek tekrar dene.")
                } else {
                    ForEach(store.filteredLines) { line in
                        NavigationLink(destination: LineDetailView(line: line)) {
                            LineRow(line: line)
                        }
                    }
                }
            }
            .searchable(text: $store.query, prompt: "Hat no, güzergah veya durak ara")
            .navigationTitle("Hatlar")
        }
    }
}

struct LineRow: View {
    let line: BusLine

    var body: some View {
        HStack(spacing: 14) {
            LineBadge(number: line.number, colorHex: line.colorHex)
            VStack(alignment: .leading, spacing: 4) {
                Text(line.title).font(.headline)
                Text("\(line.startStop) → \(line.endStop)")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Text(line.routeDescription.isEmpty ? "Canlı hareket saatleri detayda" : line.routeDescription)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
        }
        .padding(.vertical, 4)
    }
}
