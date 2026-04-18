import SwiftUI
import SwiftData
import Charts

struct HomeView: View {
    var body: some View {
        TabView {
            BreatheDashboardView()
                .tabItem {
                    Label("Breathe", systemImage: "house.fill")
                }

            JournalView()
                .tabItem {
                    Label("Journal", systemImage: "doc.text.fill")
                }

            SettingsView()
                .tabItem {
                    Label("Settings", systemImage: "gearshape.fill")
                }
        }
        .tint(.teal)
        .background(Color(.systemBackground))
    }
}

private struct BreatheDashboardView: View {
    @AppStorage("isGuestUser") private var isGuestUser = false
    @AppStorage("userName") private var userName = ""
    @Environment(\.modelContext) private var modelContext

    @State private var selectedMood: String?
    @State private var sessions = 14
    @State private var isPlaying = false
    @State private var playingSound: String?
    @State private var selectedExercise: ExerciseItem?
    private let moods = ["😌 Calm", "😰 Anxious", "😴 Tired", "😤 Stressed", "🙂 Happy"]
    private let routines: [RoutineItem] = [
        .init(symbol: "sunrise.fill", title: "Morning breath", subtitle: "4-7-8 · 5 min", badge: "Done", isDone: true),
        .init(symbol: "moon.fill", title: "Wind-down session", subtitle: "Box breathing · 8 min", badge: "8 min", isDone: false),
        .init(symbol: "figure.mind.and.body", title: "Body scan", subtitle: "Guided · 10 min", badge: "10 min", isDone: false)
    ]
    private let sounds: [SoundItem] = [
        .init(symbol: "waveform", name: "Rain sounds", duration: "∞ loop"),
        .init(symbol: "music.note", name: "Lo-fi beats", duration: "60 min"),
        .init(symbol: "wind", name: "White noise", duration: "∞ loop"),
        .init(symbol: "leaf.fill", name: "Forest walk", duration: "45 min")
    ]
    private let exercises: [ExerciseItem] = [
        .init(id: "box-breath", symbol: "lungs.fill", title: "Box breath", duration: "4 min"),
        .init(id: "body-scan", symbol: "brain.head.profile", title: "Body scan", duration: "10 min"),
        .init(id: "mindful-walk", symbol: "figure.walk", title: "Mindful walk", duration: "15 min"),
        .init(id: "eye-relax", symbol: "eyes", title: "Eye relax", duration: "3 min")
    ]
    private let weekMoodData: [WeekMoodPoint] = [
        .init(day: "Mon", score: 2),
        .init(day: "Tue", score: 3),
        .init(day: "Wed", score: 2),
        .init(day: "Thu", score: 4),
        .init(day: "Fri", score: 3),
        .init(day: "Sat", score: 5),
        .init(day: "Sun", score: 4)
    ]

    var body: some View {
        NavigationStack {
            ScrollView(.vertical, showsIndicators: false) {
                LazyVStack(alignment: .leading, spacing: 24) {
                    greetingView
                    breathingRingView
                    moodChipsView
                    streakCard
                    routineSection
                    focusSoundsSection
                    weeklyMoodSection
                    quickExercisesSection
                    quoteCard
                    Spacer(minLength: 40)
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)
                .padding(.bottom, 20)
                .fontDesign(.rounded)
            }
            .background(Color(.systemBackground))
            .sheet(item: $selectedExercise) { exercise in
                NavigationStack {
                    VStack(spacing: 12) {
                        Text("Starting soon...")
                            .font(.body)
                            .fontDesign(.rounded)
                            .foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(Color(.systemBackground))
                    .navigationTitle(exercise.title)
                    .navigationBarTitleDisplayMode(.inline)
                }
            }
        }
    }

    private var greetingText: String {
        if isGuestUser {
            return "Hi, Guest 👋"
        }
        return userName.isEmpty ? "Good morning 👋" : "Good morning, \(userName) 👋"
    }

    private func metric(_ text: String) -> some View {
        Text(text)
            .font(.headline.weight(.semibold))
            .fontDesign(.rounded)
            .foregroundStyle(.primary)
    }

    private var greetingView: some View {
        HStack {
            Text(greetingText)
                .font(.title3.weight(.semibold))
                .fontDesign(.rounded)
                .foregroundStyle(.primary)
            Spacer()
            Image(systemName: "person.circle.fill")
                .font(.system(size: 30))
                .foregroundStyle(.teal)
        }
    }

    private var breathingRingView: some View {
        BreathingRingView { duration in
            if let mood = selectedMood {
                modelContext.insert(MoodEntry(date: .now, mood: mood, sessionDuration: duration))
                sessions += 1
            }
        }
        .frame(maxWidth: .infinity)
    }

    private var moodChipsView: some View {
        Group {
            HStack {
                Text("How are you feeling?")
                    .font(.headline)
                    .fontDesign(.rounded)
                    .foregroundStyle(.primary)
                Spacer()
            }

            LazyVGrid(columns: [GridItem(.adaptive(minimum: 110), spacing: 10)], spacing: 10) {
                ForEach(moods, id: \.self) { mood in
                    MoodChipView(title: mood, isSelected: selectedMood == mood) {
                        selectedMood = mood
                    }
                }
            }
        }
    }

    private var streakCard: some View {
        RoundedRectangle(cornerRadius: 16)
            .fill(Color(.secondarySystemBackground))
            .overlay {
                HStack {
                    Text("🔥 3-day streak")
                        .font(.headline)
                        .fontDesign(.rounded)
                    Spacer()
                    Text("\(sessions) sessions")
                        .font(.headline)
                        .fontDesign(.rounded)
                }
                .padding(16)
            }
            .frame(height: 56)
            .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    private var routineSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Today's routine")
                    .font(.headline)
                    .fontDesign(.rounded)
                Spacer()
                Image(systemName: "chevron.right")
                    .foregroundStyle(.secondary)
                    .font(.caption)
            }

            VStack(spacing: 0) {
                routineRow(routines[0])
                Divider().padding(.leading, 56)
                routineRow(routines[1])
                Divider().padding(.leading, 56)
                routineRow(routines[2])
            }
            .background(Color(.secondarySystemBackground))
            .clipShape(RoundedRectangle(cornerRadius: 16))
        }
    }

    private func routineRow(_ item: RoutineItem) -> some View {
        HStack(spacing: 12) {
            Circle()
                .fill(Color.teal.opacity(0.12))
                .frame(width: 40, height: 40)
                .overlay {
                    Image(systemName: item.symbol)
                        .font(.system(size: 20))
                        .foregroundStyle(.teal)
                }

            VStack(alignment: .leading, spacing: 2) {
                Text(item.title)
                    .font(.subheadline.weight(.medium))
                    .fontDesign(.rounded)
                    .foregroundStyle(.primary)
                Text(item.subtitle)
                    .font(.caption)
                    .fontDesign(.rounded)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            Text(item.badge)
                .font(.caption.weight(.semibold))
                .fontDesign(.rounded)
                .foregroundStyle(item.isDone ? .white : .secondary)
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(
                    Capsule()
                        .fill(item.isDone ? Color.teal : Color.gray.opacity(0.1))
                )
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
    }

    private var focusSoundsSection: some View {
        Group {
            HStack {
                Text("Focus sounds")
                    .font(.headline)
                    .fontDesign(.rounded)
                Spacer()
            }
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(sounds) { sound in
                        Button {
                            if playingSound == sound.name {
                                isPlaying.toggle()
                                if !isPlaying { playingSound = nil }
                            } else {
                                playingSound = sound.name
                                isPlaying = true
                            }
                        } label: {
                            RoundedRectangle(cornerRadius: 14)
                                .fill(Color(.secondarySystemBackground))
                                .frame(width: 140, height: 100)
                                .overlay(alignment: .bottomTrailing) {
                                    Circle()
                                        .fill(.teal)
                                        .frame(width: 28, height: 28)
                                        .overlay {
                                            Image(systemName: (isPlaying && playingSound == sound.name) ? "pause.fill" : "play.fill")
                                                .font(.system(size: 12, weight: .semibold))
                                                .foregroundStyle(.white)
                                        }
                                        .padding(10)
                                }
                                .overlay {
                                    VStack(spacing: 6) {
                                        Image(systemName: sound.symbol)
                                            .font(.system(size: 28))
                                            .foregroundStyle(.teal)
                                        Text(sound.name)
                                            .font(.caption.weight(.medium))
                                            .fontDesign(.rounded)
                                            .foregroundStyle(.primary)
                                        Text(sound.duration)
                                            .font(.caption2)
                                            .fontDesign(.rounded)
                                            .foregroundStyle(.secondary)
                                    }
                                }
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 4)
            }
            .padding(.horizontal, -20)
        }
    }

    private var weeklyMoodSection: some View {
        Group {
            VStack(alignment: .leading, spacing: 2) {
                HStack {
                    Text("This week")
                        .font(.headline)
                        .fontDesign(.rounded)
                    Spacer()
                }
                Text("Your mood trend")
                    .font(.caption)
                    .fontDesign(.rounded)
                    .foregroundStyle(.secondary)
            }

            RoundedRectangle(cornerRadius: 16)
                .fill(Color(.secondarySystemBackground))
                .frame(height: 160)
                .overlay {
                    Chart(weekMoodData) { item in
                        AreaMark(x: .value("Day", item.day), y: .value("Mood", item.score))
                            .foregroundStyle(Color.teal.opacity(0.15))
                        LineMark(x: .value("Day", item.day), y: .value("Mood", item.score))
                            .foregroundStyle(.teal)
                            .lineStyle(.init(lineWidth: 2))
                        PointMark(x: .value("Day", item.day), y: .value("Mood", item.score))
                            .foregroundStyle(.teal)
                            .symbolSize(8)
                    }
                    .chartYScale(domain: 1...5)
                    .chartYAxis(.hidden)
                    .chartXAxis {
                        AxisMarks(values: weekMoodData.map(\.day)) { value in
                            AxisValueLabel {
                                if let label = value.as(String.self) {
                                    Text(label)
                                        .font(.caption2)
                                        .fontDesign(.rounded)
                                }
                            }
                        }
                    }
                    .frame(height: 120)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 12)
                }
                .clipShape(RoundedRectangle(cornerRadius: 16))
        }
    }

    private var quickExercisesSection: some View {
        Group {
            HStack {
                Text("Quick exercises")
                    .font(.headline)
                    .fontDesign(.rounded)
                Spacer()
            }
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                ForEach(exercises) { exercise in
                    Button {
                        selectedExercise = exercise
                    } label: {
                        RoundedRectangle(cornerRadius: 14)
                            .fill(Color(.secondarySystemBackground))
                            .frame(height: 90)
                            .overlay(alignment: .topLeading) {
                                VStack(alignment: .leading, spacing: 4) {
                                    Image(systemName: exercise.symbol)
                                        .font(.system(size: 20))
                                        .foregroundStyle(.teal)
                                    Text(exercise.title)
                                        .font(.subheadline.weight(.medium))
                                        .fontDesign(.rounded)
                                        .foregroundStyle(.primary)
                                    Text(exercise.duration)
                                        .font(.caption)
                                        .fontDesign(.rounded)
                                        .foregroundStyle(.secondary)
                                }
                                .padding(12)
                            }
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private var quoteCard: some View {
        let quote = quoteOfTheDay
        return RoundedRectangle(cornerRadius: 16)
            .fill(Color(.secondarySystemBackground))
            .overlay(alignment: .topLeading) {
                VStack(alignment: .leading, spacing: 8) {
                    Image(systemName: "quote.bubble.fill")
                        .font(.system(size: 16))
                        .foregroundStyle(.teal)

                    Text(quote.text)
                        .font(.subheadline)
                        .fontDesign(.rounded)
                        .italic()
                        .foregroundStyle(.primary)
                        .lineSpacing(1.4)

                    HStack {
                        Spacer()
                        Text("— \(quote.author)")
                            .font(.caption)
                            .fontDesign(.rounded)
                            .foregroundStyle(.secondary)
                    }
                }
                .padding(16)
            }
            .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    private var quoteOfTheDay: QuoteItem {
        let quotes: [QuoteItem] = [
            .init(text: "Almost everything will work again if you unplug it for a few minutes. Including you.", author: "Anne Lamott"),
            .init(text: "You don't have to control your thoughts. You just have to stop letting them control you.", author: "Dan Millman"),
            .init(text: "Within you, there is a stillness and a sanctuary to which you can retreat at any time.", author: "Hermann Hesse")
        ]
        let index = Calendar.current.component(.day, from: Date()) % 3
        return quotes[index]
    }
}

private struct RoutineItem {
    let symbol: String
    let title: String
    let subtitle: String
    let badge: String
    let isDone: Bool
}

private struct SoundItem: Identifiable {
    let id = UUID()
    let symbol: String
    let name: String
    let duration: String
}

private struct WeekMoodPoint: Identifiable {
    let id = UUID()
    let day: String
    let score: Int
}

private struct ExerciseItem: Identifiable {
    let id: String
    let symbol: String
    let title: String
    let duration: String
}

private struct QuoteItem {
    let text: String
    let author: String
}

