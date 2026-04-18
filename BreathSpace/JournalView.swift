import SwiftUI
import SwiftData

struct JournalView: View {
    @Query(sort: \MoodEntry.date, order: .reverse) private var entries: [MoodEntry]

    var body: some View {
        NavigationStack {
            List {
                ForEach(groupedByDay, id: \.date) { section in
                    Section(section.date.formatted(date: .abbreviated, time: .omitted)) {
                        ForEach(section.items) { entry in
                            HStack {
                                Text(entry.mood)
                                    .fontDesign(.rounded)
                                Spacer()
                                Text("\(entry.sessionDuration)s")
                                    .font(.subheadline)
                                    .fontDesign(.rounded)
                                    .foregroundStyle(.secondary)
                            }
                            .padding(.vertical, 2)
                        }
                    }
                }
            }
            .listStyle(.insetGrouped)
            .navigationTitle("Journal")
            .background(Color(.systemBackground))
        }
    }

    private var groupedByDay: [(date: Date, items: [MoodEntry])] {
        let cal = Calendar.current
        let grouped = Dictionary(grouping: entries) { cal.startOfDay(for: $0.date) }
        return grouped
            .map { ($0.key, $0.value) }
            .sorted { $0.0 > $1.0 }
    }
}
