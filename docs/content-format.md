# Content Format

Episode content should be represented as structured JSON or TypeScript objects.

```ts
export type LessonWord = {
  id: string;
  spanish: string;
  russian: string;
  phrase: string;
  phraseTranslation: string;
  memoryRoom: string;
  keywordHook: string;
  phoneticHook?: string;
};

export type Episode = {
  id: string;
  title: string;
  order: number;
  introAnimation: string;
  backgroundImage: string;
  storyBlocks: Array<{
    text: string;
    highlightedWordIds: string[];
  }>;
  dialogue: Array<{
    characterId: string;
    line: string;
    translation?: string;
  }>;
  words: LessonWord[];
  riddle: {
    prompt: string;
    options: string[];
    answer: string;
    successText: string;
    failureText: string;
  };
};
```

## Episode 1 Draft Data

```ts
export const episodeOne = {
  id: "episode-001",
  title: "El Bosque Secreto",
  order: 1,
  words: [
    {
      id: "luz",
      spanish: "luz",
      russian: "свет",
      phrase: "La luz se pierde.",
      phraseTranslation: "Свет исчезает.",
      memoryRoom: "Солнечная поляна",
      keywordHook: "luz звучит как луч: луч света пропадает между веток.",
    },
  ],
};
```
