# CzechDrive

Czech driving school examination app built with SwiftUI, Redwood design language, Metal shaders, and CoreML.

## Design Language
Full 1:1 port of **redwood-clean-writer** CSS design system:
- **Golden ratio spacing**: 8, 13, 21, 34, 55, 89
- **Redwood palette**: `#FDFBF7` bg, `#333333` text, `#F15060` coral accent
- **Space Mono** typography with tracked uppercase labels
- **1px hairline** borders with opacity-based hierarchy
- **44px** minimum touch targets throughout

## Three Modes

### Chapters Mode
- Module cards with expandable chapter lists
- Quiz modes: Test / Learn / Review (SM-2 spaced repetition)
- Real-time progress with Metal ripple shader

### Journal Mode
- Daily session tracking with calendar strip
- Mood picker (😊😐😤🤓😴🎉)
- Per-session breakdown with time tracking
- Notes field with auto-expand

### Roman Mode
- Three-pane manuscript layout (220px | content | 180px)
- Parts + Chapters hierarchy
- Manuscript format toggle (Courier Prime, double-spaced)
- Progress tracker with segmented bars

## Architecture
- **SwiftData** for persistence
- **SM-2** spaced repetition algorithm
- **Metal** shader microanimations (6 shaders)
- **CoreML** on-device translation
- **Offline-first** with bundled JSON dataset

## Metal Shaders
| Shader | Effect |
|---|---|
| `waveGradient` | Animated coral-cream background waves |
| `grainTexture` | Subtle paper texture overlay |
| `accentGlow` | Pulsing coral glow behind active elements |
| `pulseCircle` | Expanding ring feedback |
| `correctFlash` | Green success flash |
| `incorrectShake` | Redwood red error flash |
| `progressRipple` | Ripple effect on progress bars |

## Structure
```
CzechDrive/
├── CzechDriveApp.swift
├── Design/
│   ├── DesignTokens.swift      # Golden ratio, colors, typography
│   ├── Theme.swift             # Environment-based theme injection
│   └── RWComponents.swift      # Redwood component library
├── Models/
│   ├── Question.swift
│   ├── QuizSession.swift
│   └── SRReview.swift
├── Engine/
│   ├── QuizEngine.swift
│   ├── SRScheduler.swift
│   ├── Translator.swift
│   └── DataImporter.swift
├── Views/
│   ├── ContentView.swift       # Mode switcher
│   ├── QuizView.swift          # Quiz interface with shaders
│   ├── ResultView.swift        # Score breakdown
│   ├── JournalView.swift       # Daily journal + mood + calendar
│   ├── RomanView.swift         # Three-pane manuscript layout
│   └── ShaderView.swift        # Metal shader views
├── Shaders/
│   └── QuizShaders.metal       # 7 Redwood-themed shaders
└── Resources/
    └── questions.json          # 50 Czech driving questions
```

## Scripts
```bash
# Generate question data
python3 scripts/scrape_czech_driving.py

# Setup Xcode project
bash scripts/setup_xcode.sh
```

## Flowdeck CLI
```bash
# Development workflow
flowdeck run dev

# CI pipeline
flowdeck run ci

# Release build
flowdeck run release

# Refresh data
flowdeck run refresh
```

## Maestro E2E Tests
```bash
# Full test suite
maestro test maestro/flow.yaml

# Journal mode tests
maestro test maestro/journal.yaml

# Roman mode tests
maestro test maestro/roman.yaml
```
