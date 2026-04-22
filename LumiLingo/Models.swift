import Foundation

struct LessonWord: Identifiable, Hashable {
    let id: String
    let spanish: String
    let russian: String
    let phrase: String
    let phraseTranslation: String
    let imageSymbol: String
    let imageColors: [String]
    let keywordHook: String
}

struct StorySegment: Identifiable, Hashable {
    let id = UUID()
    let text: String
    let wordId: String?

    init(_ text: String, wordId: String? = nil) {
        self.text = text
        self.wordId = wordId
    }
}

struct Riddle {
    let prompt: String
    let options: [String]
    let answer: String
    let successText: String
    let failureText: String
}

struct Episode {
    let title: String
    let subtitle: String
    let storySegments: [StorySegment]
    let words: [LessonWord]
    let riddle: Riddle
}
