import Foundation

enum EpisodeContent {
    static let first = Episode(
        title: "Глава 1",
        subtitle: "Свет в старом лесу",
        storySegments: [
            StorySegment("Люми проснулся раньше солнца. Его маленькая "),
            StorySegment("casa", wordId: "casa"),
            StorySegment(" обычно светилась теплым янтарным огнем, но сегодня стены были холодными."),
            StorySegment("\n\nУ двери ждала Мила, его лучшая "),
            StorySegment("amiga", wordId: "amiga"),
            StorySegment(". Она держала в лапках орех и смотрела туда, где начинался "),
            StorySegment("bosque", wordId: "bosque"),
            StorySegment("."),
            StorySegment("\n\n- La "),
            StorySegment("luz", wordId: "luz"),
            StorySegment(" se pierde, - прошептала Мила. Люми понял почти сразу: исчезал свет."),
            StorySegment("\n\nОни пошли к тропе у реки. Там "),
            StorySegment("agua", wordId: "agua"),
            StorySegment(" больше не блестела, а отражала только серое небо."),
            StorySegment("\n\nЛюми хотел "),
            StorySegment("comer", wordId: "comer"),
            StorySegment(", чтобы набраться храбрости, но ягоды в роще стали прозрачными. Тогда Мила показала на старое дерево: за корой дрожало фиолетовое сияние.")
        ],
        words: [
            LessonWord(
                id: "casa",
                spanish: "casa",
                russian: "дом",
                phrase: "mi casa",
                phraseTranslation: "мой дом",
                imageSymbol: "house.fill",
                imageColors: ["DCA15D", "7A4E35"],
                keywordHook: "Касса стоит у входа в дом: casa - дом."
            ),
            LessonWord(
                id: "amiga",
                spanish: "amiga",
                russian: "подруга",
                phrase: "mi amiga",
                phraseTranslation: "моя подруга",
                imageSymbol: "person.2.fill",
                imageColors: ["F3B6A5", "8E5572"],
                keywordHook: "Амиго и амига звучат как дружеское обращение: amiga - подруга."
            ),
            LessonWord(
                id: "bosque",
                spanish: "bosque",
                russian: "лес",
                phrase: "el bosque secreto",
                phraseTranslation: "тайный лес",
                imageSymbol: "tree.fill",
                imageColors: ["78A083", "2F6F5E"],
                keywordHook: "Боскет - маленькая роща. bosque - лес."
            ),
            LessonWord(
                id: "luz",
                spanish: "luz",
                russian: "свет",
                phrase: "La luz se pierde.",
                phraseTranslation: "Свет исчезает.",
                imageSymbol: "sun.max.fill",
                imageColors: ["F7D774", "E88D67"],
                keywordHook: "luz звучит как луч: луч света пропадает между веток."
            ),
            LessonWord(
                id: "agua",
                spanish: "agua",
                russian: "вода",
                phrase: "el agua brilla",
                phraseTranslation: "вода блестит",
                imageSymbol: "drop.fill",
                imageColors: ["8AC6D1", "3D7EA6"],
                keywordHook: "agua похоже на аква: вода, аквариум, акварель."
            ),
            LessonWord(
                id: "comer",
                spanish: "comer",
                russian: "есть",
                phrase: "quiero comer",
                phraseTranslation: "я хочу есть",
                imageSymbol: "fork.knife",
                imageColors: ["F0C987", "D65A31"],
                keywordHook: "Комар хочет есть: comer - есть."
            )
        ],
        riddle: Riddle(
            prompt: "Что первым начало исчезать из леса?",
            options: ["agua", "luz", "casa"],
            answer: "luz",
            successText: "Фиолетовое сияние стало ярче. Оно звало Люми к старому дереву.",
            failureText: "Мила качает головой: вспомни фразу La luz se pierde."
        )
    )
}
