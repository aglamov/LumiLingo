# Mobile App Architecture

## Recommended Stack

- React Native with Expo.
- TypeScript.
- Expo Router for navigation.
- Zustand or Redux Toolkit for local app state.
- SQLite or AsyncStorage for early local progress.
- Lottie or Rive for character animations.

## Main Screens

- Episode Library
- Episode Reader
- Dialogue Scene
- Vocabulary Detail
- Review Session
- Memory Palace Map
- Riddle Unlock
- Settings

## Suggested Source Layout

```text
app/
  (tabs)/
    episodes.tsx
    review.tsx
    memory-palace.tsx
  episode/[id].tsx
src/
  components/
  content/
  features/
    episodes/
    review/
    memory-palace/
    riddles/
  storage/
  theme/
assets/
  images/
  animations/
docs/
```

## Content Should Be Data-Driven

Episodes should be stored as structured data. This allows the writing, memory hooks, and vocabulary to evolve without rewriting screens.

## Offline First

The MVP should work without accounts or network. Progress, review schedules, unlocked episodes, and settings can live locally.

## Accessibility

- Large readable text.
- Reduced motion support.
- Captions for voice lines.
- High contrast mode later.
- Tap targets of at least 44 x 44 points.
