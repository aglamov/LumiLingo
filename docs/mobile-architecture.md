# Mobile App Architecture

## Recommended Stack

- SwiftUI.
- Swift.
- NavigationStack for early navigation.
- Observable state for local progress and review sessions.
- UserDefaults or SwiftData for early local progress.
- SF Symbols and lightweight SwiftUI illustration placeholders for the prototype.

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
LumiLingo/
  LumiLingoApp.swift
  ContentView.swift
  Models.swift
  EpisodeContent.swift
  Assets.xcassets/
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
