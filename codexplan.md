# Filler Word Counter iPhone App Plan

## 1) Product Vision and Outcomes
- Answer the core question: "How many times did I say 'um' or 'like'?"
- Provide real-time awareness during meetings and presentations.
- Deliver an immediate post-session breakdown by filler type.
- Show progress over time and make results easy to share.

## 2) Target Users and Use Cases
- Professionals presenting in meetings or client calls.
- Job seekers preparing for interviews.
- Students practicing talks and presentations.
- Coaches who want quick, lightweight feedback reports.

Primary use case: start a session, speak naturally, then review a clear summary and trend.

## 3) Experience Principles
- Minimal and distraction-free while recording.
- Privacy-first and on-device by default.
- Actionable insights, not just raw counts.
- Positive feedback for improvement without shaming.

## 4) MVP Scope
### Live session
- Start, pause, resume, and stop session controls.
- Timer and live counter for total fillers and top offenders.
- Works offline with on-device speech recognition.

### Post-session summary
- Total filler count and fillers per minute.
- Breakdown by filler type with a clear chart.
- Session duration and comparison to recent sessions.

### History and progress
- Session list with date, duration, total fillers.
- Weekly and monthly trend charts for fillers per minute.

### Sharing
- Export summary as image or PDF using the system share sheet.

### Settings
- Toggle filler words on/off, adjust sensitivity.
- Privacy controls and data deletion.

## 5) Post-MVP Expansion
- Custom filler word library with phrases and regional variants.
- Timeline view showing when fillers occurred.
- Transcript with highlighted fillers (optional, user-controlled).
- Goal setting, streaks, and personal bests.
- Subtle haptic coaching mode (optional).
- Calendar integration for session naming.
- Cloud sync with iCloud/CloudKit.
- Widgets and Live Activities.
- Apple Watch companion and Siri Shortcuts.
- Multi-speaker detection (best-effort).

## 6) UX Flow and Screens
1. Onboarding and permissions: explain microphone use and on-device processing.
2. Home dashboard: large "Start Session", recent stats, and last session summary.
3. Active session: timer, live count, per-word breakdown, pause/stop.
4. Summary: charts, fillers per minute, comparison to last session, share.
5. History and analytics: calendar or list view, filters, trends.
6. Settings: filler library, privacy, exports, notifications.

## 7) Filler Word Intelligence
### Default library (editable)
- "um", "uh"
- "like"
- "you know"
- "so"
- "basically"
- "actually"
- "literally"
- "right"
- "I mean"
- "kind of", "sort of"

### Detection approach
- Normalize transcript text: lowercase, trim punctuation.
- Match single words and multi-word phrases with word boundaries.
- Track timestamps for each occurrence to build a timeline.
- Use confidence thresholds from speech recognition to reduce false positives.
- Allow users to disable ambiguous words like "like" and "right".

### Metrics definitions
- Total fillers: count of all matched fillers in a session.
- Fillers per minute: total fillers divided by session duration.
- Top fillers: highest-count words or phrases.
- Improvement: percent change vs last session or rolling average.

## 8) Data Model (proposed)
```
Session {
  id: UUID
  name: String
  startTime: Date
  endTime: Date
  duration: TimeInterval
  totalFillers: Int
  fillersPerMinute: Double
  tags: [String]
  transcript: String? (optional)
}

FillerOccurrence {
  id: UUID
  sessionId: UUID
  word: String
  timestamp: TimeInterval (offset from session start)
  confidence: Double
}

FillerWord {
  id: UUID
  word: String
  isDefault: Bool
  isEnabled: Bool
}

UserGoal {
  id: UUID
  targetWord: String? (nil = all)
  targetReduction: Double (percentage)
  startDate: Date
  endDate: Date
}
```

## 9) Technical Architecture
- Swift + SwiftUI.
- Audio capture with AVFoundation and proper audio session handling.
- Speech recognition using Speech framework with on-device enforcement
  (`SFSpeechRecognizer` + `requiresOnDeviceRecognition = true`).
- Stream analysis layer for filler detection and timestamps.
- Persistence with SwiftData or Core Data.
- Charts with Swift Charts.
- Local export pipeline for PDF/image summaries.

## 10) Privacy, Security, and Permissions
- Clear microphone permission rationale.
- On-device processing by default; no audio stored unless opted in.
- Optional transcript storage with explicit consent.
- Easy delete-all option and data export.
- App Store privacy labels aligned with actual data use.

## 11) Analytics and Success Metrics
- Activation: % of users who complete a first session.
- Engagement: sessions per week, repeat usage within 7 days.
- Outcomes: average fillers per minute trend over time.
- Sharing: export/share rate of summaries.
- Retention: day 7 and day 30 retention.
- Quality: false positive rate from user feedback.

## 12) Roadmap and Milestones
1. Research: validate on-device recognition accuracy and latency.
2. Prototype: live transcript + filler counter.
3. MVP build: session flow, summary, history, export.
4. Analytics: trends, comparisons, goal setting.
5. Polish: haptics, widgets, Live Activities, accessibility.
6. Beta: collect feedback from presenters and interviewees.
7. Launch: App Store release and onboarding refinement.

## 13) Risks and Mitigations
- Speech accuracy: allow custom fillers, word toggles, and confidence thresholds.
- Ambiguous words: provide per-word enable/disable and context notes.
- Background noise: surface confidence indicators and allow manual edits.
- Battery impact: optimize sampling rates and avoid unnecessary processing.
- iOS background limits: design for foreground sessions, communicate limits.
- Privacy concerns: default to on-device processing and no audio storage.

## 14) Monetization and Distribution (optional)
- Freemium: limited sessions and basic stats, with Pro for analytics and goals.
- One-time purchase option for full access.
- Subscription for advanced features and cloud sync.

## 15) Open Questions
- Should we support optional cloud transcription for higher accuracy?
- Do users want audio playback or is a transcript sufficient?
- Which non-English languages are highest priority?
- How aggressive should live coaching feedback be?
- Should enterprise or coaching accounts be supported?
