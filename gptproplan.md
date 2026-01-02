# GPT Pro Plan — Filler Word Counter (iPhone) vNext

*This document upgrades and consolidates the two provided plans into a build-ready, reliability-first spec (with modern Apple APIs and strong fallback paths).*

---

## 0) North Star + Non‑negotiables

### North Star
Help people become more confident speakers by making filler-word habits **visible, measurable, and improvable** — without being distracting or creepy.

### Non‑negotiables
- **Privacy-first by default:** on-device processing; no audio stored unless explicitly opted in.
- **Fast first value:** first useful result within **30 seconds** of install.
- **Low cognitive load:** during a session, the app should be glanceable; after, it should be scannable.

### Key normalized metric
- **Fillers per minute (FPM)** is the primary scoreboard (stable across different session lengths).

---

## 1) Product scope (polished MVP)

### MVP: “Start → Speak → Summary → Trend”
1. **Home**
   - Big **Start Session** CTA
   - Last session FPM + delta vs last/average
   - Quick access: recent sessions, streak/personal best (optional but motivating)

2. **Live session**
   - Timer + **total fillers**
   - Top 3 offenders (counts)
   - Subtle “listening” affordance (pulsing dot or thin waveform)
   - Controls: start / pause / stop
   - “Distraction lock” (optional): hide breakdown and show only total

3. **Summary**
   - Total fillers, **FPM**, change vs last session, rolling average
   - Breakdown by type (bar chart)
   - “Key moments” (optional in MVP): first filler time + worst minute
   - Share as image/PDF

4. **History & analytics**
   - List + filters (tag, date range)
   - Weekly/monthly trend charts
   - Personal best and streaks

5. **Settings**
   - Filler library toggles + sensitivity
   - Ambiguous-word controls (“like”, “right”, “so”)
   - Data retention + delete-all
   - Optional transcript storage (per-session default off)

---

## 2) Speech-to-text strategy (modern + fallback-friendly)

### Goals
- **On-device**, low latency, long-session capable
- Word timestamps and confidence where possible
- Graceful degradation across OS versions and device capabilities

### Recommended capability matrix

| OS / Device capability | Primary path | Why | Notes |
|---|---|---|
| **iOS 26+** (best) | **SpeechAnalyzer + SpeechTranscriber (+ SpeechDetector)** | Newer, fast, designed for long transcription; modular; time-indexed options | Prefer `SpeechTranscriber.Preset.timeIndexedProgressiveTranscription` when available |
| **iOS 17–25** | **SFSpeechRecognizer + SFSpeechAudioBufferRecognitionRequest** | Widely deployed, stable | Enforce on-device when supported; otherwise explain requirement |
| **Any iOS (optional “Pro engine”)** | **WhisperKit / SwiftWhisper** | High control; good accuracy; offline | Larger binary/model size; battery/thermal considerations; licensing/compliance review required |

#### iOS 26+ (SpeechAnalyzer path)
- Create a `SpeechAnalyzer` with:
  - `SpeechTranscriber` module (locale-aware)
  - Optional `SpeechDetector` (VAD) to reduce work during silence
- Prefer **time-indexed** results for easy timestamped filler occurrences.
- Use analyzer options to manage model retention and processing priority.

#### iOS 17–25 (SFSpeechRecognizer path)
- Enforce on-device recognition when possible:
  - `recognitionRequest.requiresOnDeviceRecognition = true`
  - gate this with `SFSpeechRecognizer.supportsOnDeviceRecognition`
- Use partial results for live display:
  - `recognitionRequest.shouldReportPartialResults = true`
- **Accuracy boost (iOS 17+): Custom Language Model**
  - Use `SFCustomLanguageModelData` to bias recognition toward:
    - filler variants (“uh”, “um”, “you know”, “i mean”, “kind of”, “sort of”)
    - user-added fillers/phrases
  - Compile/export the LM at build time (or prepare on first launch), then apply via `customizedLanguageModel`.

---

## 3) Filler detection engine (correct, fast, and debounced)

### Requirements
- Avoid double-counting with partial updates.
- Support single tokens and multi-word phrases.
- Produce **timestamped occurrences** for timeline views.
- Work with both pipelines:
  - word-level time attributes (iOS 26)
  - `SFTranscriptionSegment.timestamp` (SFSpeechRecognizer)

### Core approach (recommended)
**Token-stream matching with a “stability window.”**

1. Convert speech results into a stream of tokens:
   - `Token(text, startTime, endTime, confidence)`
2. Keep a rolling buffer of the last **N seconds** (e.g., 10–15s) as “volatile”.
3. Only **commit** occurrences older than the stability window.
4. For the volatile buffer:
   - recompute matches on each update (small bounded work)
   - update live UI totals using **committed + volatile** counts

This yields:
- near-live feedback
- high reliability when partial transcriptions revise recent words
- bounded CPU/memory use even for long sessions

### Phrase matching strategy
Build a **trie** (prefix tree) over enabled filler phrases, then scan tokens:
- Greedy longest-match to avoid double counting:
  - if “you know” matches, don’t separately count “you” / “know”
- Normalize:
  - lowercasing
  - punctuation stripping
  - collapse whitespace
- Ambiguous words:
  - treat as “low confidence” class
  - default OFF for highly ambiguous tokens
  - optionally require supporting signals (pause nearby, low semantic role) later

### Sensitivity and confidence
- Provide a global slider:
  - maps to minimum token confidence or minimum segment confidence
- Provide per-word overrides:
  - “Always count ‘um/uh’”
  - “Count ‘like’ only if confidence ≥ X”
- In summary UI, show a subtle “confidence quality” indicator for the session (not per token).

---

## 4) Audio + session lifecycle (robustness first)

### Audio session configuration
- Use `AVAudioSession` with a category/mode appropriate for speech capture.
- Consider voice processing where it improves recognition in noisy environments.

### Interruptions & recovery
Handle:
- phone calls / alarms / Siri interruptions (pause + resume where allowed)
- route changes (AirPods connect/disconnect)
- recognizer availability changes

Design sessions as **segments**:
- A “Session” may contain multiple “Runs” (continuous recording chunks).
- If the engine must restart, you don’t lose the earlier part.

### Foreground/background expectations
- MVP assumes **foreground or screen-locked** operation.
- If you support background recording, declare background modes and clearly communicate it in onboarding.

---

## 5) Data model (SwiftData-first, CloudKit-ready)

### Design goals
- Efficient queries for:
  - recent sessions
  - trend charts
  - per-session breakdown by filler type
- Minimal storage by default (no audio; no transcript)

### Proposed entities (CloudKit-friendly)
**Session**
- id (UUID as String if CloudKit constraints bite)
- start/end timestamps, duration
- totalFillers, fillersPerMinute
- grade / encouragement label
- tags (consider normalized join table vs array depending on sync constraints)
- optional transcript (opt-in)
- derived stats cache (optional)

**Occurrence**
- sessionId
- fillerId (or normalized string)
- startTimeOffset, endTimeOffset
- confidence

**Filler**
- id
- phrase (normalized)
- category
- isEnabled
- isAmbiguous
- per-filler threshold override (optional)

**Goal**
- target (all vs specific filler)
- targetFPM or targetReduction
- date range

### SwiftData + CloudKit notes
- SwiftData supports CloudKit syncing, but design around known limitations (e.g., some constraint/relationship features) and keep schemas simple.
- Prefer additive schema evolution; test schema deployment early.

---

## 6) Export & sharing (delightful and low-friction)

### Share outputs
1. **Share card (image)** — ideal for social / coaching
2. **PDF report** — ideal for email / saving

### Recommended implementation
- Render SwiftUI summary view with **ImageRenderer**.
- Provide Share UI via **ShareLink** + `Transferable`:
  - use `FileRepresentation` to ensure broad share-sheet compatibility (Mail/Notes/etc.)

### Bonus (later)
- Export raw data as JSON/CSV
- One-tap “Send to coach” template

---

## 7) Quality: testing, benchmarking, and evaluation

### Accuracy evaluation (must-have)
Create a small “golden set”:
- 30–50 short recordings (or transcripts) across:
  - accents
  - speaking speeds
  - quiet/noisy environments
  - ambiguous word scenarios (“I like pizza”)
Manually label filler occurrences and compare:
- precision/recall per filler type
- session-level FPM error

### Automated tests
- Unit tests:
  - token normalization
  - trie phrase matching
  - stability window commit logic
  - metric calculations (FPM, deltas, streaks)
- Integration tests:
  - feed prerecorded audio through the pipeline (where feasible)
- UI tests:
  - permission denied flow
  - interrupted session recovery
  - export/share flow

### Performance benchmarks
- 30/60/90 minute sessions
- older device targets
- battery drain + thermals
- UI update throttling (e.g., refresh totals 2–4x/sec max)

---

## 8) Roadmap (phased for low risk)

### Phase 0 — Technical spikes (1–2 weeks)
- iOS 26 SpeechAnalyzer prototype + time-indexed tokens
- iOS 17–25 SFSpeechRecognizer prototype + stable counting
- Battery/thermal profiling
- Data model + migrations smoke test

### Phase 1 — MVP build
- Session flow + summary + history
- Filler library toggles + sensitivity
- Image/PDF export + ShareLink

### Phase 2 — “Delight & stickiness”
- Streaks, personal bests, gentle nudges
- Timeline view (“where fillers spike”)
- Coach mode (share to a specific contact)

### Phase 3 — Pro features
- Custom language model personalization (iOS 17+)
- Widgets / Live Activities
- Watch companion
- Cloud sync + multi-device consistency

---

## 9) Risk register (expanded)

| Risk | What goes wrong | Mitigation |
|---|---|---|
| Partial transcription revisions | double counts or flickering totals | stability window + bounded recompute |
| Ambiguous words | false positives (“I like pizza”) | default-off + per-word toggles + confidence gating |
| Long sessions | memory growth | segmenting + rolling buffers + periodic compaction |
| Interruptions | session drops | interruptions handler + segment runs |
| Device support variability | on-device not available for locale | capability checks + clear messaging + optional engine |
| Cloud sync edge cases | schema mismatch / sync stalls | early schema deployment testing; simple schema; monitoring |

---

## 10) Web research: recommended libraries / APIs (shortlist)

### Best “Apple-native” stack (recommended)
- **SpeechAnalyzer / SpeechTranscriber / SpeechDetector** (iOS 26+)  
  Apple’s new modular speech-to-text APIs.
- **Speech framework SFSpeechRecognizer** (iOS 17–25 fallback)  
  With `requiresOnDeviceRecognition`, `supportsOnDeviceRecognition`, and optional custom language model on iOS 17+.
- **SwiftData (+ CloudKit optional)**  
  For persistence and optional sync.
- **Swift Charts**  
  For trends and breakdowns.
- **ImageRenderer + ShareLink + Transferable**  
  For simple, native export + share.

### “More control” alternatives (optional)
- **WhisperKit** (Core ML optimized Whisper)  
  Strong offline accuracy/control; bigger footprint.
- **SwiftWhisper** (whisper.cpp wrapper)  
  Simplifies Whisper integration in Swift.
- **Vosk**  
  Lightweight offline option; accuracy tradeoffs.

---

## Appendix A — Implementation checklists

### Permissions
- Add `NSMicrophoneUsageDescription`
- Add `NSSpeechRecognitionUsageDescription`
- Explain on-device processing plainly; include an example use in the string.

### Live session UI
- Timer
- Total count
- Top offenders
- Pause/Stop
- Clear “listening” indicator

### Data deletion
- Per-session delete
- Delete all
- Optional “auto-delete transcripts after X days”

---

## Appendix B — Links (docs, samples, tutorials)

> Apple docs
- requiresOnDeviceRecognition: https://developer.apple.com/documentation/speech/sfspeechrecognitionrequest/requiresondevicerecognition
- supportsOnDeviceRecognition: https://developer.apple.com/documentation/speech/sfspeechrecognizer/supportsondevicerecognition
- SFSpeechAudioBufferRecognitionRequest: https://developer.apple.com/documentation/speech/sfspeechaudiobufferrecognitionrequest
- SFSpeechLanguageModel / SFCustomLanguageModelData:  
  https://developer.apple.com/documentation/speech/sfspeechlanguagemodel  
  https://developer.apple.com/documentation/speech/sfcustomlanguagemodeldata
- SpeechAnalyzer / SpeechTranscriber / SpeechDetector (iOS 26+):  
  https://developer.apple.com/documentation/speech/speechanalyzer  
  https://developer.apple.com/documentation/speech/speechtranscriber  
  https://developer.apple.com/documentation/speech/speechdetector
- SwiftData + CloudKit sync notes: https://developer.apple.com/documentation/swiftdata/syncing-model-data-across-a-persons-devices
- ImageRenderer: https://developer.apple.com/documentation/swiftui/imagerenderer
- ShareLink / Transferable:  
  https://developer.apple.com/documentation/swiftui/sharelink  
  https://developer.apple.com/documentation/coretransferable/transferable
- UIGraphicsPDFRenderer: https://developer.apple.com/documentation/uikit/uigraphicspdfrenderer
- Using voice processing: https://developer.apple.com/documentation/avfaudio/using-voice-processing
- Handling audio interruptions: https://developer.apple.com/documentation/avfaudio/handling-audio-interruptions

> Community / open source (optional engines)
- WhisperKit: https://github.com/argmaxinc/WhisperKit
- SwiftWhisper: https://github.com/exPHAT/SwiftWhisper
- Vosk: https://alphacephei.com/vosk/

---

*End.*
