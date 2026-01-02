# Filler Word Counter - iPhone App Plan v2

## 1. Product Vision and Outcomes

**Core Question:** "How many times did I say 'um' or 'like'?"

**Mission:** Help users become more confident, polished speakers by providing real-time awareness and actionable insights about their filler word habits.

**Success Outcomes:**
- Users gain immediate awareness of filler word usage during speaking
- Post-session breakdowns reveal patterns by filler type
- Progress tracking demonstrates improvement over time
- Shareable reports enable coaching, accountability, and celebration of progress

---

## 2. Target Users and Use Cases

### Primary Users
| User Type | Context | Key Need |
|-----------|---------|----------|
| **Professionals** | Meetings, client calls, all-hands | Appear polished and credible |
| **Job Seekers** | Interview preparation | Reduce nervous habits |
| **Students** | Class presentations, thesis defense | Build confidence |
| **Public Speakers** | Talks, podcasts, videos | Professional delivery |
| **Coaches/Trainers** | Client feedback sessions | Objective measurement tools |

### Primary Use Case Flow
1. User starts a session before/during a meeting or presentation
2. Speaks naturally while app listens in background
3. Reviews clear summary with breakdown by filler type
4. Tracks improvement trend over multiple sessions
5. Shares progress with coach, mentor, or social network

---

## 3. Experience Principles

1. **Minimal and distraction-free** - The app should fade into the background during active speaking; no cognitive overhead
2. **Privacy-first by default** - All processing on-device; no audio stored; user controls all data
3. **Actionable insights, not just raw counts** - Show trends, comparisons, and specific improvement opportunities
4. **Positive reinforcement without shaming** - Celebrate improvements; frame high counts as opportunities, not failures
5. **Instant value** - First session delivers useful insight with zero configuration

---

## 4. MVP Feature Scope

### 4.1 Live Session
- **Controls:** Start, pause, resume, stop
- **Display:** Session timer, live total filler count, top 3 offenders with individual counts
- **Audio indicator:** Subtle waveform or pulsing dot to confirm listening
- **Offline capable:** Full functionality without network via on-device recognition

### 4.2 Post-Session Summary
- Total filler count with session grade (visual: A-F or encouraging emoji scale)
- Fillers per minute (FPM) rate - the key normalized metric
- Breakdown by filler type (bar chart or pie chart)
- Comparison to last session and rolling average
- Session duration

### 4.3 History and Progress
- Session list with date, duration, total fillers, FPM
- Weekly and monthly trend charts for FPM
- Calendar view with session indicators
- Personal best tracking

### 4.4 Sharing and Export
- Export summary as image or PDF via system share sheet
- Pre-formatted for social media, email, or messaging

### 4.5 Settings
- Toggle individual filler words on/off
- Adjust detection sensitivity (confidence threshold)
- Privacy controls and data deletion
- Microphone permission management

---

## 5. Post-MVP Feature Expansion

### Phase 2: Enhanced Analytics
- Timeline view showing when fillers occurred within session
- Optional transcript with highlighted fillers (user-controlled storage)
- Detailed comparison views (session vs. session, week vs. week)
- Filter and search session history

### Phase 3: Personalization
- Custom filler word library (add personal phrases, regional variants)
- Goal setting with progress tracking (e.g., "Reduce 'um' by 50% in 30 days")
- Streak tracking and personal milestones
- Session tagging and categorization (Interview, Meeting, Presentation)

### Phase 4: Active Coaching
- Subtle haptic feedback mode (optional tap when filler detected)
- Visual flash coaching mode (optional peripheral flash)
- Post-session coaching tips based on patterns detected

### Phase 5: Platform Expansion
- Calendar integration for automatic session naming
- Widgets showing streak, last session stats, weekly trend
- Live Activities for ongoing sessions
- Apple Watch companion (start/stop, live count, haptics)
- Siri Shortcuts ("Hey Siri, start filler tracking")
- CloudKit sync for multi-device access

### Phase 6: Advanced Intelligence
- Multi-speaker detection (best-effort isolation of user's voice)
- Speaking pace analysis (words per minute)
- Pause/silence detection (complementary metric)
- Pattern recognition (filler clusters, high-stress moments)

---

## 6. Filler Word Intelligence

### 6.1 Default Library (User-Editable)

| Category | Words/Phrases |
|----------|---------------|
| Hesitation | "um", "uh", "er", "ah" |
| Filler phrases | "you know", "I mean", "kind of", "sort of" |
| Hedge words | "like", "basically", "actually", "literally" |
| Connectors | "so", "right", "okay", "anyway" |

### 6.2 Detection Approach

```
┌─────────────────────────────────────────────────────────────┐
│                    Audio Input Stream                        │
└─────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────┐
│              Speech Framework (On-Device)                    │
│         SFSpeechRecognizer + requiresOnDeviceRecognition    │
└─────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────┐
│                  Text Normalization                          │
│    • Lowercase conversion                                    │
│    • Punctuation trimming                                    │
│    • Whitespace normalization                                │
└─────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────┐
│                  Filler Matching Engine                      │
│    • Word boundary detection (\b regex)                      │
│    • Single word + multi-word phrase matching                │
│    • Confidence threshold filtering (configurable)           │
│    • Timestamp capture for each occurrence                   │
└─────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────┐
│                  Real-Time Aggregation                       │
│    • Running totals by filler type                           │
│    • FPM calculation                                         │
│    • Occurrence list with timestamps                         │
└─────────────────────────────────────────────────────────────┘
```

### 6.3 Handling Ambiguous Words

Some words (like "like", "right", "so") have legitimate non-filler uses:
- **"I like pizza"** vs **"It was, like, amazing"**
- **"Turn right"** vs **"So, right, the thing is..."**

**Mitigation strategies:**
1. **User toggles:** Allow disabling ambiguous words per-user preference
2. **Confidence weighting:** Lower confidence scores for ambiguous matches
3. **Context hints:** Adjacent pause detection may indicate filler usage
4. **Transparency:** Show confidence levels; let users manually correct
5. **Learning (future):** User corrections train personal model

### 6.4 Metrics Definitions

| Metric | Definition | Purpose |
|--------|------------|---------|
| **Total Fillers** | Count of all matched filler occurrences in session | Raw awareness |
| **Fillers Per Minute (FPM)** | Total fillers ÷ session duration in minutes | Normalized comparison across sessions |
| **Top Fillers** | Highest-count words/phrases ranked | Focus improvement efforts |
| **Improvement %** | ((Previous FPM - Current FPM) ÷ Previous FPM) × 100 | Progress tracking |
| **Streak** | Consecutive sessions with FPM below personal average | Motivation |

---

## 7. UX Flow and Screens

### 7.1 Onboarding (First Launch)
1. **Welcome:** Brief value proposition (3 screens max)
2. **Permission request:** Microphone access with clear explanation of on-device processing
3. **Quick tutorial:** How to start a session (optional skip)
4. **First session prompt:** Encourage immediate trial

### 7.2 Screen Inventory

#### Home Dashboard
```
┌─────────────────────────────────────┐
│  [Streak: 7 days]      [Settings]  │
├─────────────────────────────────────┤
│                                     │
│         ┌───────────────┐           │
│         │               │           │
│         │  START        │           │
│         │  SESSION      │           │
│         │               │           │
│         └───────────────┘           │
│                                     │
├─────────────────────────────────────┤
│  Last Session: 4.2 FPM (↓12%)      │
│  This Week: 3.8 FPM avg            │
├─────────────────────────────────────┤
│  Recent Sessions                    │
│  ├─ Team Standup (2h ago) 3.1 FPM  │
│  ├─ Client Call (yesterday) 5.2 FPM│
│  └─ See all →                       │
└─────────────────────────────────────┘
```

#### Active Session
```
┌─────────────────────────────────────┐
│  Recording...              12:34   │
├─────────────────────────────────────┤
│                                     │
│              ┌────┐                 │
│              │ 23 │ total fillers   │
│              └────┘                 │
│                                     │
│   um: 12    like: 8    so: 3       │
│                                     │
│         ~ ~ ~ ~ ~ ~ ~ ~            │
│         (audio waveform)            │
│                                     │
├─────────────────────────────────────┤
│     [  PAUSE  ]    [  STOP  ]      │
└─────────────────────────────────────┘
```

#### Session Summary
```
┌─────────────────────────────────────┐
│  Session Complete              [X] │
├─────────────────────────────────────┤
│         Great Progress! B+          │
│                                     │
│   23 fillers in 12:34 (1.8 FPM)    │
│   ↓ 15% vs last session            │
├─────────────────────────────────────┤
│   [====== Bar Chart by Type ======]│
│   um ████████████  12              │
│   like ████████  8                 │
│   so ███  3                        │
├─────────────────────────────────────┤
│  [  SHARE  ]  [  SAVE  ]           │
│             [  DISCARD  ]          │
└─────────────────────────────────────┘
```

#### History & Analytics
- Calendar heat map view (darker = more fillers)
- Trend line chart (FPM over time)
- Session list with filters (date range, tags)
- Tap session for detailed breakdown

#### Settings
- Filler word library management
- Detection sensitivity slider
- Haptic/visual feedback toggles
- Privacy controls (delete data, export data)
- Appearance (dark mode follows system)
- About, Help, Feedback

### 7.3 Design Principles

- **During session:** Maximum simplicity; minimal distraction; glanceable info
- **Post-session:** Rich but scannable; key insight within 2 seconds
- **Progress views:** Encouraging tone; celebrate improvements prominently
- **Accessibility:** Full VoiceOver support, Dynamic Type, high contrast mode
- **Dark mode:** System-following with manual override option

---

## 8. Data Model

```swift
// MARK: - Core Entities

@Model
class Session {
    @Attribute(.unique) var id: UUID
    var name: String
    var startTime: Date
    var endTime: Date?
    var duration: TimeInterval
    var totalFillers: Int
    var fillersPerMinute: Double
    var tags: [String]
    var transcript: String?  // Optional, user-controlled
    var grade: String?       // A-F or emoji

    @Relationship(deleteRule: .cascade)
    var occurrences: [FillerOccurrence]
}

@Model
class FillerOccurrence {
    @Attribute(.unique) var id: UUID
    var word: String
    var timestamp: TimeInterval  // Offset from session start
    var confidence: Double       // 0.0 - 1.0 from speech recognition

    var session: Session?
}

@Model
class FillerWord {
    @Attribute(.unique) var id: UUID
    var word: String
    var category: String         // hesitation, hedge, connector, etc.
    var isDefault: Bool
    var isEnabled: Bool
    var isAmbiguous: Bool        // Flag for words with non-filler uses
}

@Model
class UserGoal {
    @Attribute(.unique) var id: UUID
    var targetWord: String?      // nil = all fillers
    var targetFPM: Double?       // Target fillers per minute
    var targetReduction: Double? // Percentage reduction
    var startDate: Date
    var endDate: Date?
    var isActive: Bool
}

@Model
class UserStats {
    var currentStreak: Int
    var longestStreak: Int
    var totalSessions: Int
    var totalFillers: Int
    var personalBestFPM: Double
    var averageFPM: Double
}
```

---

## 9. Technical Architecture

### 9.1 System Overview

```
┌─────────────────────────────────────────────────────────────────┐
│                         UI Layer                                 │
│    SwiftUI Views │ Swift Charts │ Animations │ Haptics          │
├─────────────────────────────────────────────────────────────────┤
│                      ViewModel Layer                             │
│  SessionViewModel │ AnalyticsViewModel │ SettingsViewModel      │
├─────────────────────────────────────────────────────────────────┤
│                       Service Layer                              │
│ ┌─────────────────┐ ┌─────────────────┐ ┌─────────────────────┐ │
│ │ AudioService    │ │ SpeechService   │ │ FillerDetector      │ │
│ │ AVAudioSession  │ │ SFSpeechRecog.  │ │ Pattern Matching    │ │
│ │ Audio routing   │ │ On-device mode  │ │ Confidence filter   │ │
│ └─────────────────┘ └─────────────────┘ └─────────────────────┘ │
├─────────────────────────────────────────────────────────────────┤
│                        Data Layer                                │
│   SwiftData │ UserDefaults │ CloudKit (optional) │ Keychain     │
└─────────────────────────────────────────────────────────────────┘
```

### 9.2 Key Technical Constraints

| Constraint | Requirement | Rationale |
|------------|-------------|-----------|
| **On-device recognition** | `requiresOnDeviceRecognition = true` | Privacy, offline support, unlimited duration |
| **Background audio** | Proper `AVAudioSession` category | Continue during screen lock |
| **No audio storage** | Process stream, discard raw audio | Privacy-first design |
| **Minimal battery** | Optimize sampling, batch UI updates | User won't use if drains battery |

### 9.3 Key Frameworks

| Framework | Purpose |
|-----------|---------|
| `Speech` | On-device speech recognition via `SFSpeechRecognizer` |
| `AVFoundation` | Audio session management, microphone access |
| `SwiftUI` | Declarative UI |
| `Swift Charts` | Progress visualization |
| `SwiftData` | Local persistence (iOS 17+) or Core Data fallback |
| `CloudKit` | Optional cross-device sync |
| `WidgetKit` | Home screen widgets |
| `ActivityKit` | Live Activities for ongoing sessions |
| `WatchConnectivity` | Apple Watch companion communication |

### 9.4 Speech Recognition Implementation

```swift
// Key implementation considerations

class SpeechService {
    private let recognizer: SFSpeechRecognizer
    private var recognitionTask: SFSpeechRecognitionTask?

    init() {
        recognizer = SFSpeechRecognizer(locale: Locale.current)!
        // CRITICAL: Enforce on-device for privacy + unlimited duration
        recognizer.supportsOnDeviceRecognition  // Check capability
    }

    func startListening() {
        let request = SFSpeechAudioBufferRecognitionRequest()
        request.requiresOnDeviceRecognition = true  // REQUIRED
        request.shouldReportPartialResults = true   // Real-time updates

        // Process partial results for live counting
        recognitionTask = recognizer.recognitionTask(with: request) { result, error in
            guard let result = result else { return }
            let transcript = result.bestTranscription.formattedString
            // Send to FillerDetector for analysis
        }
    }
}
```

---

## 10. Privacy, Security, and Permissions

### 10.1 Permission Flow

1. **Microphone:** Request on first session start with clear rationale
   - "Filler Word Counter needs microphone access to listen during your sessions. All processing happens on your device - no audio is uploaded or stored."

2. **Speech Recognition:** Required for functionality
   - Bundled with microphone permission explanation

### 10.2 Privacy Guarantees

| Aspect | Implementation |
|--------|----------------|
| **Audio storage** | Never stored by default; processed as stream |
| **Transcript storage** | Optional, explicit opt-in per session |
| **Processing location** | 100% on-device; no network calls for recognition |
| **Data deletion** | One-tap delete all; individual session deletion |
| **Data export** | Full export in standard format (JSON/CSV) |
| **Third-party SDKs** | None for analytics by default |

### 10.3 App Store Privacy Labels

- **Data collected:** Microphone audio (not stored), usage data (optional analytics)
- **Data linked to user:** None
- **Data used for tracking:** None

---

## 11. App Success Metrics

### 11.1 Activation & Engagement

| Metric | Definition | Target |
|--------|------------|--------|
| **Activation rate** | % of installs completing first session | > 60% |
| **Session completion** | % of started sessions that complete (not abandoned) | > 80% |
| **Weekly active sessions** | Avg sessions per active user per week | > 3 |
| **D7 retention** | % of users with session in day 1-7 | > 40% |
| **D30 retention** | % of users with session in day 1-30 | > 25% |

### 11.2 Outcome Metrics

| Metric | Definition | Target |
|--------|------------|--------|
| **FPM improvement** | Avg % reduction in FPM over 30 days | > 20% |
| **Streak engagement** | % of users maintaining 7+ day streaks | > 30% |
| **Share rate** | % of sessions shared | > 10% |

### 11.3 Quality Metrics

| Metric | Definition | Target |
|--------|------------|--------|
| **False positive rate** | User-reported incorrect detections | < 5% |
| **App Store rating** | Average rating | > 4.5 |
| **Crash-free sessions** | % of sessions without crashes | > 99.9% |

---

## 12. Risks and Mitigations

| Risk | Impact | Likelihood | Mitigation |
|------|--------|------------|------------|
| **Speech recognition accuracy** | Poor detection frustrates users | Medium | Allow custom fillers, per-word toggles, confidence thresholds, user corrections |
| **Ambiguous word false positives** | "Like" detected when used legitimately | High | Per-word enable/disable, context notes, transparency about limitations |
| **Background noise interference** | Inaccurate counts in noisy environments | Medium | Surface confidence indicators, suggest quiet environment, allow post-session manual edits |
| **Battery drain** | Users abandon app | Medium | Optimize audio sampling, batch UI updates, test extensively on older devices |
| **iOS background audio limits** | Session interrupted when backgrounded | Low | Proper audio session configuration, test thoroughly, communicate any limits |
| **Privacy concerns** | Users won't grant permissions | Medium | Clear explanation of on-device processing, no-audio-storage guarantee, transparent privacy policy |
| **Limited language support** | Non-English users excluded | Medium | Start with English, document language roadmap, allow custom word lists |
| **User doesn't improve** | Discouragement, churn | Low | Coaching tips, celebrate small wins, frame as journey not judgment |

---

## 13. Development Roadmap

### Phase 0: Research & Validation (Pre-Development)
- [ ] Validate on-device speech recognition accuracy for filler detection
- [ ] Test recognition latency on target device range (iPhone 12+)
- [ ] Benchmark battery consumption during 30-60 min sessions
- [ ] Validate `requiresOnDeviceRecognition` availability and behavior
- [ ] User interviews: validate problem, understand use cases

### Phase 1: Prototype
- [ ] Basic audio capture + Speech framework integration
- [ ] Console logging of transcribed text
- [ ] Simple filler word matching proof-of-concept
- [ ] Measure real-world accuracy on sample recordings

### Phase 2: MVP Build
- [ ] Session lifecycle (start, pause, resume, stop)
- [ ] Real-time filler counting with live UI
- [ ] Post-session summary screen
- [ ] Local persistence of sessions
- [ ] Basic session history list
- [ ] Share session summary as image

### Phase 3: Analytics & Progress
- [ ] FPM calculation and display
- [ ] Trend charts (weekly, monthly)
- [ ] Session comparison (vs. last, vs. average)
- [ ] Streak tracking
- [ ] Calendar view of sessions

### Phase 4: Personalization
- [ ] Custom filler word management
- [ ] Per-word enable/disable toggles
- [ ] Detection sensitivity adjustment
- [ ] Session tagging and naming
- [ ] Goal setting

### Phase 5: Polish & Platform
- [ ] Haptic feedback mode (optional)
- [ ] Onboarding flow refinement
- [ ] Widgets (streak, last session, weekly trend)
- [ ] Live Activities for ongoing sessions
- [ ] Accessibility audit and fixes
- [ ] Performance optimization

### Phase 6: Beta Testing
- [ ] TestFlight beta with target users (professionals, job seekers)
- [ ] Collect feedback on accuracy, UX, value
- [ ] Iterate based on feedback
- [ ] Measure activation, retention, NPS

### Phase 7: Launch
- [ ] App Store assets (screenshots, description, keywords)
- [ ] Privacy policy and terms
- [ ] Launch marketing (if applicable)
- [ ] Monitor reviews, crash reports, analytics
- [ ] Rapid iteration on user feedback

### Phase 8: Post-Launch Expansion
- [ ] Apple Watch companion
- [ ] Siri Shortcuts
- [ ] CloudKit sync
- [ ] Transcript with highlights (opt-in)
- [ ] Multi-language support
- [ ] Timeline view of filler distribution

---

## 14. Monetization Strategy

### 14.1 Recommended: Freemium Model

**Free Tier:**
- Unlimited sessions
- Real-time counting
- Post-session summary
- 7-day history
- Default filler words only

**Pro Tier ($4.99/month or $29.99/year):**
- Unlimited history
- Full analytics and trends
- Custom filler words
- Goal setting and tracking
- Export and sharing
- Widgets and Live Activities
- Priority support

### 14.2 Alternative Models

| Model | Pros | Cons |
|-------|------|------|
| **One-time purchase ($9.99)** | Simple, user-friendly | Limited recurring revenue |
| **Subscription only** | Predictable revenue | Higher friction for casual users |
| **Ads-supported free** | No paywall | Degrades experience, privacy concerns |

### 14.3 Future Considerations

- **Coaching/Enterprise tier:** Team dashboards, coach access, bulk licensing
- **API access:** For speech coaches and training platforms

---

## 15. App Store Optimization

### 15.1 Metadata

- **App Name:** Filler Word Counter - Speech Coach
- **Subtitle:** Track um, like, you know & improve
- **Category:** Primary: Productivity | Secondary: Health & Fitness
- **Keywords:** filler words, public speaking, presentation, speech coach, um counter, like counter, interview prep, meeting, communication skills

### 15.2 Screenshots (6 required)

1. Active session with live counter
2. Post-session summary with grade
3. Progress trend chart showing improvement
4. Filler breakdown pie/bar chart
5. Session history calendar view
6. Share card example

### 15.3 App Preview Video

- 15-30 second demo: Start session → speak → see count → view summary → show improvement

---

## 16. Open Questions for Future Consideration

1. **Audio playback:** Should users be able to replay sessions? (privacy vs. learning value)
2. **Meeting app integration:** Is Zoom/Teams/Meet integration technically feasible and valuable?
3. **Gamification depth:** Badges, levels, achievements - how much is motivating vs. gimmicky?
4. **AI coaching:** Should the app offer personalized tips based on patterns?
5. **Language expansion:** Which non-English languages have highest demand?
6. **Multi-speaker meetings:** Can we isolate the user's voice from others?
7. **Enterprise/Team features:** Is there a B2B market for teams/coaches?
8. **Wearable-first mode:** Could Apple Watch be the primary interface for some users?
9. **Live coaching intensity:** How aggressive should haptic/visual feedback be during sessions?
10. **Offline-first cloud sync:** How to handle conflicts if CloudKit sync is added?

---

## Appendix A: Competitive Landscape

| Competitor | Strengths | Weaknesses | Our Differentiation |
|------------|-----------|------------|---------------------|
| Ummo | Established, analytics | Subscription-heavy, dated UI | Modern SwiftUI, privacy-first |
| Orai | AI coaching, courses | Complex, enterprise-focused | Focused simplicity, instant value |
| LikeSo | Word tracking | Limited updates | Active development, modern design |
| Voice recording apps | General purpose | No filler-specific analysis | Purpose-built for filler tracking |

---

## Appendix B: Technical Spike Topics

Before full development, validate these technical unknowns:

1. **On-device recognition accuracy:** Test with various accents, speaking speeds, background noise levels
2. **Battery consumption:** Profile 30/60/90 min sessions on iPhone 12, 13, 14, 15
3. **Background audio behavior:** Verify continuous recognition when app backgrounded, screen locked
4. **Multi-word phrase detection:** Validate "you know", "I mean" detection accuracy
5. **Real-time UI update performance:** Ensure smooth counter updates without lag
6. **SwiftData migration path:** Plan for schema evolution as features expand
