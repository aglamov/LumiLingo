import AVFoundation
import SwiftUI

enum QuizRound: CaseIterable {
    case recognition
    case recall

    var title: String {
        switch self {
        case .recognition:
            "Узнавание"
        case .recall:
            "Вспоминание"
        }
    }

    var prompt: String {
        switch self {
        case .recognition:
            "Выбери перевод"
        case .recall:
            "Выбери испанское слово"
        }
    }
}

struct ContentView: View {
    private let episode = EpisodeContent.first

    @State private var selectedWord: LessonWord?
    @State private var selectedAnswer: String?
    @State private var hasFinishedStory = false
    @State private var isQuizUnlocked = false
    @State private var isRecallRoundUnlocked = false
    @State private var hasCompletedRecognitionRound = false
    @State private var hasCompletedRecallRound = false
    @State private var selectedRecognitionOption: String?
    @State private var selectedRecallOption: String?
    @State private var cardIndex = 0
    @State private var recognitionIndex = 0
    @State private var recallIndex = 0
    @State private var recognitionScore = 0
    @State private var recallScore = 0
    @State private var quizAttempt = 1
    @State private var shouldShowRetry = false
    @State private var isRiddleUnlocked = false
    @State private var isRecognitionAudioMuted = false
    @State private var isRecallAudioMuted = false

    private var currentCard: LessonWord {
        episode.words[cardIndex]
    }

    private var isAnswerCorrect: Bool {
        selectedAnswer == episode.riddle.answer
    }

    private var maxQuizScore: Int {
        episode.words.count * QuizRound.allCases.count
    }

    private var quizScore: Int {
        recognitionScore + recallScore
    }

    var body: some View {
        NavigationStack {
            ScrollViewReader { proxy in
                ScrollView {
                    VStack(alignment: .leading, spacing: 24) {
                        header
                        story
                        storyContinueButton(proxy: proxy)

                        if hasFinishedStory {
                            flashcards
                                .id("flashcards")

                            quizContinueButton(proxy: proxy)

                            if isQuizUnlocked {
                                quizRoundView(round: .recognition, proxy: proxy)
                                    .id("recognitionQuiz")

                                if hasCompletedRecognitionRound {
                                    recallRoundContinueButton(proxy: proxy)
                                }

                                if isRecallRoundUnlocked {
                                    quizRoundView(round: .recall, proxy: proxy)
                                        .id("recallQuiz")
                                }

                                if hasCompletedRecallRound {
                                    quizResult(proxy: proxy)
                                }
                            }

                            if isRiddleUnlocked {
                                riddle(proxy: proxy)
                                    .id("riddle")

                                if isAnswerCorrect {
                                    memoryPalace
                                        .id("memoryPalace")
                                }
                            }
                        }
                    }
                    .padding(20)
                }
                .background(Color.lumiBackground)
                .navigationTitle("LumiLingo")
                .navigationBarTitleDisplayMode(.inline)
            }
        }
        .sheet(item: $selectedWord) { word in
            WordDetailSheet(word: word)
                .presentationDetents([.medium])
                .presentationDragIndicator(.visible)
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(episode.title.uppercased())
                .font(.caption.weight(.bold))
                .foregroundStyle(Color.lumiMoss)

            Text(episode.subtitle)
                .font(.largeTitle.weight(.bold))
                .foregroundStyle(Color.lumiInk)

            Text("Нажимай на испанские слова, если хочешь подсказку.")
                .font(.subheadline)
                .foregroundStyle(Color.lumiMuted)
        }
        .padding(.top, 8)
    }

    private var story: some View {
        return VStack(alignment: .leading, spacing: 16) {
            Text("История")
                .font(.headline)
                .foregroundStyle(Color.lumiInk)

            FlowText(segments: episode.storySegments, words: episode.words) { word in
                selectedWord = word
            }
            .font(.title3)
            .lineSpacing(7)
        }
        .padding(18)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .shadow(color: .black.opacity(0.06), radius: 18, y: 8)
    }

    private func storyContinueButton(proxy: ScrollViewProxy) -> some View {
        Button {
            withAnimation(.spring(response: 0.45, dampingFraction: 0.86)) {
                hasFinishedStory = true
            }
            scrollTo("flashcards", proxy: proxy)
        } label: {
            Label(hasFinishedStory ? "Глава прочитана" : "Перейти к карточкам", systemImage: hasFinishedStory ? "checkmark.circle.fill" : "rectangle.stack.fill")
                .frame(maxWidth: .infinity)
        }
        .buttonStyle(.borderedProminent)
        .tint(Color.lumiMoss)
        .controlSize(.large)
        .disabled(hasFinishedStory)
    }

    private var flashcards: some View {
        return VStack(alignment: .leading, spacing: 16) {
            Text("Карточки")
                .font(.headline)
                .foregroundStyle(Color.lumiInk)

            WordCard(word: currentCard)

            HStack {
                Button {
                    withAnimation {
                        cardIndex = max(cardIndex - 1, 0)
                    }
                } label: {
                    Label("Назад", systemImage: "chevron.left")
                }
                .disabled(cardIndex == 0)

                Spacer()

                Text("\(cardIndex + 1) / \(episode.words.count)")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Color.lumiMuted)

                Spacer()

                Button {
                    withAnimation {
                        cardIndex = min(cardIndex + 1, episode.words.count - 1)
                    }
                } label: {
                    Label("Дальше", systemImage: "chevron.right")
                        .labelStyle(.titleAndIcon)
                }
                .disabled(cardIndex == episode.words.count - 1)
            }
            .buttonStyle(.bordered)
        }
        .transition(.move(edge: .bottom).combined(with: .opacity))
    }

    private func quizContinueButton(proxy: ScrollViewProxy) -> some View {
        Button {
            if !isQuizUnlocked {
                withAnimation(.spring(response: 0.45, dampingFraction: 0.86)) {
                    isQuizUnlocked = true
                }
            }
            scrollTo("recognitionQuiz", proxy: proxy)
        } label: {
            Label(isQuizUnlocked ? "Перейти к первому раунду" : "Перейти к проверке", systemImage: isQuizUnlocked ? "arrow.down.circle.fill" : "questionmark.circle.fill")
                .frame(maxWidth: .infinity)
        }
        .buttonStyle(.borderedProminent)
        .tint(Color.lumiMoss)
        .controlSize(.large)
        .transition(.move(edge: .bottom).combined(with: .opacity))
    }

    private func quizRoundView(round: QuizRound, proxy: ScrollViewProxy) -> some View {
        let index = quizIndex(for: round)
        let word = episode.words[index]
        let selectedOption = selectedOption(for: round)
        let isRoundCompleted = hasCompletedRound(round)

        return VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text(round.title)
                    .font(.headline)
                    .foregroundStyle(Color.lumiInk)

                Spacer()

                Text("Попытка \(quizAttempt) · \(index + 1) / \(episode.words.count)")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Color.lumiMuted)

                quizMuteButton(for: round)
            }

            VStack(spacing: 14) {
                WordImage(word: word)
                    .frame(height: 138)

                if round == .recognition {
                    HStack(spacing: 10) {
                        Text(word.spanish)
                            .font(.largeTitle.weight(.bold))
                            .foregroundStyle(Color.lumiInk)

                        SpeechButton(text: word.spanish)
                    }
                } else {
                    Text(word.russian)
                        .font(.largeTitle.weight(.bold))
                        .foregroundStyle(Color.lumiInk)
                }

                Text(round.prompt)
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(Color.lumiMuted)
            }
            .padding(18)
            .frame(maxWidth: .infinity)
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
            .shadow(color: .black.opacity(0.06), radius: 18, y: 8)

            VStack(spacing: 10) {
                ForEach(quizOptions(for: index, round: round), id: \.self) { option in
                    Button {
                        guard selectedOption == nil, !isRoundCompleted else { return }

                        speakSelectedQuizOption(option, round: round)

                        withAnimation(.spring(response: 0.35, dampingFraction: 0.84)) {
                            selectQuizOption(option, round: round)
                        }
                    } label: {
                        HStack {
                            Text(option)
                                .font(.headline)

                            Spacer()

                            if selectedOption == option {
                                Image(systemName: option == correctOption(for: word, round: round) ? "checkmark.circle.fill" : "xmark.circle.fill")
                                    .font(.title3.weight(.semibold))
                            }
                        }
                        .foregroundStyle(quizAnswerForeground(for: option, word: word, round: round, selectedOption: selectedOption))
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(quizAnswerBackground(for: option, word: word, round: round, selectedOption: selectedOption))
                        .overlay {
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .stroke(quizAnswerBorder(for: option, word: word, round: round, selectedOption: selectedOption), lineWidth: 1.5)
                        }
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                    }
                    .buttonStyle(.plain)
                }
            }

            VStack(alignment: .leading, spacing: 10) {
                Group {
                    if isRoundCompleted {
                        Text(round == .recognition ? "Первый раунд готов. Второй раунд откроется ниже." : "Второй раунд готов.")
                            .foregroundStyle(Color.lumiMoss)
                    } else if let selectedOption {
                        Text(feedbackText(for: word, round: round, selectedOption: selectedOption))
                            .foregroundStyle(selectedOption == correctOption(for: word, round: round) ? Color.lumiMoss : Color.lumiRust)
                    } else {
                        Text(" ")
                            .foregroundStyle(Color.clear)
                    }
                }
                .font(.body.weight(.medium))
                .frame(minHeight: 44, alignment: .topLeading)

                if selectedOption != nil && selectedOption != correctOption(for: word, round: round) && !isRoundCompleted {
                    Button {
                        moveToNextQuizCard(round: round)
                    } label: {
                        Label("Следующее слово", systemImage: "arrow.right.circle.fill")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(Color.lumiMoss)
                    .controlSize(.large)
                } else if isRoundCompleted {
                    Button {
                        restartRound(round)
                    } label: {
                        Label("Пройти ещё раз", systemImage: "arrow.clockwise.circle.fill")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(Color.lumiMoss)
                    .controlSize(.large)
                } else {
                    Color.clear
                        .frame(height: 52)
                }
            }
            .padding(.top, 4)
        }
        .padding(18)
        .background(Color.white.opacity(0.58))
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .transition(.move(edge: .bottom).combined(with: .opacity))
    }

    private func recallRoundContinueButton(proxy: ScrollViewProxy) -> some View {
        Button {
            if !isRecallRoundUnlocked {
                withAnimation(.spring(response: 0.45, dampingFraction: 0.86)) {
                    isRecallRoundUnlocked = true
                }
            }
            scrollTo("recallQuiz", proxy: proxy)
        } label: {
            Label(isRecallRoundUnlocked ? "Перейти ко второму раунду" : "Начать второй раунд", systemImage: isRecallRoundUnlocked ? "arrow.down.circle.fill" : "brain.head.profile")
                .frame(maxWidth: .infinity)
        }
        .buttonStyle(.borderedProminent)
        .tint(Color.lumiMoss)
        .controlSize(.large)
    }

    private func quizResult(proxy: ScrollViewProxy) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(quizScore == maxQuizScore ? "Результат: \(quizScore) из \(maxQuizScore). Теперь можно разгадать сюжетную подсказку." : "Ты набрал \(quizScore) из \(maxQuizScore). Можно пройти проверку ещё раз.")
                .font(.body.weight(.medium))
                .foregroundStyle(quizScore == maxQuizScore ? Color.lumiMoss : Color.lumiMuted)

            if quizScore == maxQuizScore {
                Button {
                    withAnimation(.spring(response: 0.45, dampingFraction: 0.86)) {
                        isRiddleUnlocked = true
                    }
                    scrollTo("riddle", proxy: proxy)
                } label: {
                    Label(isRiddleUnlocked ? "Загадка открыта" : "Открыть загадку", systemImage: "sparkles")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .tint(Color.lumiMoss)
                .controlSize(.large)
                .disabled(isRiddleUnlocked)
            }
        }
    }

    private func quizMuteButton(for round: QuizRound) -> some View {
        Button {
            switch round {
            case .recognition:
                isRecognitionAudioMuted.toggle()
            case .recall:
                isRecallAudioMuted.toggle()
            }
        } label: {
            Image(systemName: isAudioMuted(for: round) ? "speaker.slash.fill" : "speaker.wave.2.fill")
                .font(.system(size: 15, weight: .bold))
                .foregroundStyle(Color.lumiMoss)
                .frame(width: 34, height: 34)
                .background(Color.lumiMoss.opacity(0.12))
                .clipShape(Circle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(isAudioMuted(for: round) ? "Включить озвучку" : "Выключить озвучку")
    }

    private func riddle(proxy: ScrollViewProxy) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Загадка")
                .font(.headline)
                .foregroundStyle(Color.lumiInk)

            Text(episode.riddle.prompt)
                .font(.title3.weight(.semibold))
                .foregroundStyle(Color.lumiInk)

            ForEach(episode.riddle.options, id: \.self) { option in
                Button {
                    withAnimation {
                        selectedAnswer = option
                    }

                    if option == episode.riddle.answer {
                        scrollTo("memoryPalace", proxy: proxy)
                    }
                } label: {
                    HStack {
                        Text(option)
                            .font(.headline)
                        Spacer()
                        if selectedAnswer == option {
                            Image(systemName: isAnswerCorrect ? "checkmark.circle.fill" : "xmark.circle.fill")
                        }
                    }
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(riddleAnswerBackground(for: option))
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                }
                .buttonStyle(.plain)
            }

            if let selectedAnswer {
                Text(selectedAnswer == episode.riddle.answer ? episode.riddle.successText : episode.riddle.failureText)
                    .font(.body.weight(.medium))
                    .foregroundStyle(selectedAnswer == episode.riddle.answer ? Color.lumiMoss : Color.lumiRust)
                    .padding(.top, 4)
            }
        }
        .padding(18)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .shadow(color: .black.opacity(0.06), radius: 18, y: 8)
        .padding(.bottom, 32)
    }

    private var memoryPalace: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Карта леса")
                        .font(.headline)
                        .foregroundStyle(Color.lumiInk)

                    Text("Первая точка памяти зажглась")
                        .font(.subheadline)
                        .foregroundStyle(Color.lumiMuted)
                }

                Spacer()

                Image(systemName: "sparkles")
                    .font(.title2.weight(.bold))
                    .foregroundStyle(Color.lumiMoss)
            }

            ZStack {
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [Color(hex: "DDEDD7"), Color(hex: "BBD7C0"), Color(hex: "8FB6A0")],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )

                ForestPath()
                    .stroke(Color.white.opacity(0.72), style: StrokeStyle(lineWidth: 6, lineCap: .round, lineJoin: .round, dash: [2, 12]))
                    .padding(34)

                MemoryPoint(title: "Дом", symbol: "house.fill", isUnlocked: true)
                    .position(x: 72, y: 144)

                MemoryPoint(title: "Поляна", symbol: "sun.max.fill", isUnlocked: true)
                    .position(x: 178, y: 72)

                MemoryPoint(title: "Река", symbol: "drop.fill", isUnlocked: false)
                    .position(x: 276, y: 154)

                MemoryPoint(title: "Роща", symbol: "leaf.fill", isUnlocked: false)
                    .position(x: 202, y: 220)
            }
            .frame(height: 260)
            .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .stroke(Color.white.opacity(0.78), lineWidth: 1)
            }

            VStack(alignment: .leading, spacing: 10) {
                Text("Слова, которые вернули свет")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Color.lumiInk)

                FlowLayout(spacing: 8) {
                    ForEach(episode.words) { word in
                        Text("\(word.spanish) · \(word.russian)")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(Color.lumiInk)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 7)
                            .background(Color.white.opacity(0.78))
                            .clipShape(Capsule())
                    }
                }
            }

            Text("За старым деревом вспыхнул новый след. Он ведёт к реке, где agua больше не отражает небо.")
                .font(.body.weight(.medium))
                .foregroundStyle(Color.lumiMoss)
        }
        .padding(18)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .shadow(color: .black.opacity(0.06), radius: 18, y: 8)
        .padding(.bottom, 32)
    }

    private func feedbackText(for word: LessonWord, round: QuizRound, selectedOption: String) -> String {
        if selectedOption == correctOption(for: word, round: round) {
            return "Верно: \(word.spanish) - \(word.russian)."
        }

        return "Почти. \(word.russian) - это \(word.spanish)."
    }

    private func quizIndex(for round: QuizRound) -> Int {
        switch round {
        case .recognition:
            recognitionIndex
        case .recall:
            recallIndex
        }
    }

    private func selectedOption(for round: QuizRound) -> String? {
        switch round {
        case .recognition:
            selectedRecognitionOption
        case .recall:
            selectedRecallOption
        }
    }

    private func hasCompletedRound(_ round: QuizRound) -> Bool {
        switch round {
        case .recognition:
            hasCompletedRecognitionRound
        case .recall:
            hasCompletedRecallRound
        }
    }

    private func correctOption(for word: LessonWord, round: QuizRound) -> String {
        switch round {
        case .recognition:
            word.russian
        case .recall:
            word.spanish
        }
    }

    private func quizOptions(for index: Int, round: QuizRound) -> [String] {
        let allOptions = round == .recognition ? episode.words.map(\.russian) : episode.words.map(\.spanish)
        let correct = round == .recognition ? episode.words[index].russian : episode.words[index].spanish
        let decoys = allOptions.filter { $0 != correct }
        let baseOptions = [correct] + decoys.prefix(2)
        let offset = index % baseOptions.count

        return Array(baseOptions[offset...]) + Array(baseOptions[..<offset])
    }

    private func selectQuizOption(_ option: String, round: QuizRound) {
        switch round {
        case .recognition:
            selectedRecognitionOption = option
        case .recall:
            selectedRecallOption = option
        }

        handleQuizAnswer(option, round: round)
    }

    private func moveToNextQuizCard(round: QuizRound) {
        withAnimation(.spring(response: 0.4, dampingFraction: 0.86)) {
            switch round {
            case .recognition:
                if recognitionIndex == episode.words.count - 1 {
                    finishQuizRound(round: .recognition)
                } else {
                    recognitionIndex += 1
                    selectedRecognitionOption = nil
                }
            case .recall:
                if recallIndex == episode.words.count - 1 {
                    finishQuizRound(round: .recall)
                } else {
                    recallIndex += 1
                    selectedRecallOption = nil
                }
            }
        }
    }

    private func handleQuizAnswer(_ option: String, round: QuizRound) {
        let word = episode.words[quizIndex(for: round)]

        guard option == correctOption(for: word, round: round) else {
            return
        }

        switch round {
        case .recognition:
            recognitionScore += 1
        case .recall:
            recallScore += 1
        }

        Task {
            try? await Task.sleep(for: .milliseconds(850))
            await MainActor.run {
                moveToNextQuizCard(round: round)
            }
        }
    }

    private func speakSelectedQuizOption(_ option: String, round: QuizRound) {
        guard !isAudioMuted(for: round) else { return }

        let selectedWord: LessonWord?

        switch round {
        case .recognition:
            selectedWord = episode.words.first { $0.russian == option }
        case .recall:
            selectedWord = episode.words.first { $0.spanish == option }
        }

        SpanishSpeechPlayer.shared.speakSpanish(selectedWord?.spanish ?? option)
    }

    private func isAudioMuted(for round: QuizRound) -> Bool {
        switch round {
        case .recognition:
            isRecognitionAudioMuted
        case .recall:
            isRecallAudioMuted
        }
    }

    private func finishQuizRound(round: QuizRound) {
        switch round {
        case .recognition:
            selectedRecognitionOption = nil
            hasCompletedRecognitionRound = true
        case .recall:
            selectedRecallOption = nil
            hasCompletedRecallRound = true
            shouldShowRetry = quizScore != maxQuizScore
        }
    }

    private func restartRound(_ round: QuizRound) {
        withAnimation(.spring(response: 0.4, dampingFraction: 0.86)) {
            quizAttempt += 1
            switch round {
            case .recognition:
                recognitionIndex = 0
                recognitionScore = 0
                selectedRecognitionOption = nil
                hasCompletedRecognitionRound = false
            case .recall:
                recallIndex = 0
                recallScore = 0
                selectedRecallOption = nil
                hasCompletedRecallRound = false
            }
            shouldShowRetry = false
        }
    }

    private func scrollTo(_ id: String, proxy: ScrollViewProxy) {
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.28) {
            withAnimation(.easeInOut(duration: 0.35)) {
                proxy.scrollTo(id, anchor: UnitPoint(x: 0.5, y: -0.08))
            }
        }
    }

    private func quizAnswerBackground(for option: String, word: LessonWord, round: QuizRound, selectedOption: String?) -> Color {
        guard let selectedOption else {
            return Color.white
        }

        if option == correctOption(for: word, round: round) {
            return Color.lumiMoss.opacity(0.2)
        }

        if selectedOption == option {
            return Color.lumiRust.opacity(0.18)
        }

        return Color.white
    }

    private func quizAnswerForeground(for option: String, word: LessonWord, round: QuizRound, selectedOption: String?) -> Color {
        guard let selectedOption else {
            return Color.lumiInk
        }

        if option == correctOption(for: word, round: round) {
            return Color.lumiMoss
        }

        if selectedOption == option {
            return Color.lumiRust
        }

        return Color.lumiInk
    }

    private func quizAnswerBorder(for option: String, word: LessonWord, round: QuizRound, selectedOption: String?) -> Color {
        guard let selectedOption else {
            return Color.lumiMoss.opacity(0.34)
        }

        if option == correctOption(for: word, round: round) {
            return Color.lumiMoss.opacity(0.72)
        }

        if selectedOption == option {
            return Color.lumiRust.opacity(0.68)
        }

        return Color.lumiMist
    }

    private func riddleAnswerBackground(for option: String) -> Color {
        guard let selectedAnswer else {
            return Color.lumiMist
        }

        if option == episode.riddle.answer, selectedAnswer == option {
            return Color.lumiMoss.opacity(0.18)
        }

        if selectedAnswer == option {
            return Color.lumiRust.opacity(0.16)
        }

        return Color.lumiMist
    }
}

struct FlowText: View {
    let segments: [StorySegment]
    let words: [LessonWord]
    let onWordTap: (LessonWord) -> Void

    var body: some View {
        Text(buildAttributedText())
            .environment(\.openURL, OpenURLAction { url in
                guard url.scheme == "lumilingo",
                      url.host == "word",
                      let wordId = url.pathComponents.dropFirst().first,
                      let word = words.first(where: { $0.id == wordId }) else {
                    return .discarded
                }
                onWordTap(word)
                return .handled
            })
    }

    private func buildAttributedText() -> AttributedString {
        var result = AttributedString()

        for segment in segments {
            var piece = AttributedString(segment.text)

            if let wordId = segment.wordId {
                piece.foregroundColor = .lumiMoss
                piece.font = .title3.bold()
                piece.link = URL(string: "lumilingo://word/\(wordId)")
                piece.underlineStyle = .single
            } else {
                piece.foregroundColor = .lumiInk
            }

            result += piece
        }

        return result
    }
}

struct WordDetailSheet: View {
    let word: LessonWord

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            WordImage(word: word)
                .frame(height: 120)

            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 10) {
                    Text(word.spanish)
                        .font(.largeTitle.weight(.bold))
                        .foregroundStyle(Color.lumiInk)

                    SpeechButton(text: word.spanish)
                }

                Text(word.russian)
                    .font(.title3)
                    .foregroundStyle(Color.lumiMuted)
            }

            Divider()

            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 8) {
                    Text(word.phrase)
                        .font(.headline)
                        .foregroundStyle(Color.lumiInk)

                    SpeechButton(text: word.phrase, size: 30)
                }

                Text(word.phraseTranslation)
                    .font(.body)
                    .foregroundStyle(Color.lumiMuted)
            }

            Text(word.keywordHook)
                .font(.body)
                .foregroundStyle(Color.lumiInk)

            Spacer()
        }
        .padding(24)
        .background(Color.lumiBackground)
    }
}

struct WordCard: View {
    let word: LessonWord

    var body: some View {
        VStack(spacing: 18) {
            WordImage(word: word)
                .frame(height: 160)

            VStack(spacing: 8) {
                HStack(spacing: 10) {
                    Text(word.spanish)
                        .font(.largeTitle.weight(.bold))
                        .foregroundStyle(Color.lumiInk)

                    SpeechButton(text: word.spanish)
                }

                Text(word.russian)
                    .font(.title3)
                    .foregroundStyle(Color.lumiMuted)
            }

            VStack(spacing: 6) {
                HStack(spacing: 8) {
                    Text(word.phrase)
                        .font(.headline)
                        .foregroundStyle(Color.lumiInk)

                    SpeechButton(text: word.phrase, size: 30)
                }

                Text(word.phraseTranslation)
                    .font(.body)
                    .foregroundStyle(Color.lumiMuted)
            }

            Text(word.keywordHook)
                .font(.callout)
                .foregroundStyle(Color.lumiInk)
                .multilineTextAlignment(.center)
        }
        .padding(22)
        .frame(maxWidth: .infinity)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .shadow(color: .black.opacity(0.07), radius: 20, y: 10)
    }
}

struct SpeechButton: View {
    let text: String
    var size: CGFloat = 34

    var body: some View {
        Button {
            SpanishSpeechPlayer.shared.speakSpanish(text)
        } label: {
            Image(systemName: "speaker.wave.2.fill")
                .font(.system(size: size * 0.42, weight: .bold))
                .foregroundStyle(Color.lumiMoss)
                .frame(width: size, height: size)
                .background(Color.lumiMoss.opacity(0.12))
                .clipShape(Circle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Прослушать \(text)")
    }
}

final class SpanishSpeechPlayer {
    static let shared = SpanishSpeechPlayer()

    private let synthesizer = AVSpeechSynthesizer()

    private init() {}

    func speakSpanish(_ text: String) {
        speak(text, language: "es-ES", rate: 0.45, pitch: 1.03)
    }

    func speakRussian(_ text: String) {
        speak(text, language: "ru-RU", rate: 0.46, pitch: 1.0)
    }

    private func speak(_ text: String, language: String, rate: Float, pitch: Float) {
        if synthesizer.isSpeaking {
            synthesizer.stopSpeaking(at: .immediate)
        }

        let utterance = AVSpeechUtterance(string: text)
        utterance.voice = AVSpeechSynthesisVoice(language: language)
        utterance.rate = rate
        utterance.pitchMultiplier = pitch
        synthesizer.speak(utterance)
    }
}

struct WordImage: View {
    let word: LessonWord

    var body: some View {
        let colors = word.imageColors.map { Color(hex: $0) }

        ZStack {
            LinearGradient(
                colors: colors,
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            Image(systemName: word.imageSymbol)
                .font(.system(size: 58, weight: .bold))
                .foregroundStyle(.white.opacity(0.94))
                .shadow(color: .black.opacity(0.14), radius: 12, y: 8)
        }
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
    }
}

struct ForestPath: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX + 28, y: rect.midY + 44))
        path.addCurve(
            to: CGPoint(x: rect.midX, y: rect.minY + 28),
            control1: CGPoint(x: rect.minX + 76, y: rect.midY + 24),
            control2: CGPoint(x: rect.midX - 52, y: rect.minY + 28)
        )
        path.addCurve(
            to: CGPoint(x: rect.maxX - 30, y: rect.midY + 42),
            control1: CGPoint(x: rect.midX + 56, y: rect.minY + 30),
            control2: CGPoint(x: rect.maxX - 80, y: rect.midY + 18)
        )
        path.addCurve(
            to: CGPoint(x: rect.midX + 12, y: rect.maxY - 28),
            control1: CGPoint(x: rect.maxX - 16, y: rect.midY + 92),
            control2: CGPoint(x: rect.midX + 80, y: rect.maxY - 14)
        )
        return path
    }
}

struct MemoryPoint: View {
    let title: String
    let symbol: String
    let isUnlocked: Bool

    var body: some View {
        VStack(spacing: 6) {
            ZStack {
                Circle()
                    .fill(isUnlocked ? Color(hex: "FFF4B8") : Color.white.opacity(0.64))
                    .frame(width: 56, height: 56)
                    .shadow(color: isUnlocked ? Color(hex: "F7D774").opacity(0.82) : .black.opacity(0.08), radius: isUnlocked ? 18 : 5)

                Image(systemName: symbol)
                    .font(.title3.weight(.bold))
                    .foregroundStyle(isUnlocked ? Color.lumiMoss : Color.lumiMuted)
            }

            Text(title)
                .font(.caption.weight(.bold))
                .foregroundStyle(isUnlocked ? Color.lumiInk : Color.lumiMuted)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(Color.white.opacity(isUnlocked ? 0.86 : 0.58))
                .clipShape(Capsule())
        }
    }
}

struct FlowLayout<Content: View>: View {
    let spacing: CGFloat
    @ViewBuilder let content: Content

    var body: some View {
        LazyVGrid(
            columns: [GridItem(.adaptive(minimum: 92), spacing: spacing, alignment: .leading)],
            alignment: .leading,
            spacing: spacing
        ) {
            content
        }
    }
}

extension Color {
    static let lumiBackground = Color(hex: "F6F1E7")
    static let lumiInk = Color(hex: "26312B")
    static let lumiMuted = Color(hex: "6F776D")
    static let lumiMoss = Color(hex: "3F7D58")
    static let lumiRust = Color(hex: "B5523B")
    static let lumiMist = Color(hex: "E9E5DA")

    init(hex: String) {
        let scanner = Scanner(string: hex)
        var value: UInt64 = 0
        scanner.scanHexInt64(&value)

        let red = Double((value >> 16) & 0xFF) / 255.0
        let green = Double((value >> 8) & 0xFF) / 255.0
        let blue = Double(value & 0xFF) / 255.0

        self.init(red: red, green: green, blue: blue)
    }
}

#Preview {
    ContentView()
}
