# Filler Word Counter — iOS 26+ Product + Build Plan

> **Deployment target:** iOS 26.0+ (iPhone)  
> **Stack:** Swift 6+, SwiftUI, SwiftData, Swift Charts, AVFoundation, Speech (SpeechAnalyzer/SpeechTranscriber), CoreTransferable  
> **Positioning:** privacy-first, fast-first-value speaking coach that makes filler habits visible and improvable.

---

## 0) North Star + Non‑negotiables

### North Star
Help people become more confident speakers by making filler-word habits **visible, measurable, and improvable** — without being distracting, creepy, or data-hungry.

### Non‑negotiables
- **On-device by default:** speech processing happens on the device; no audio stored unless the user explicitly opts in.
- **Fast first value:** a user gets a useful result within **30 seconds** of install (guided first session).
- **Low cognitive load:** live UI is glanceable; summary is scannable; no shame framing.
- **Reliability over novelty:** avoid double-counting, handle interruptions, and stay stable for long sessions.
- **No dark patterns:** transparent pricing, respectful nudges, easy cancellation, easy delete-all.

### Primary “scoreboard” metric
- **Fillers per minute (FPM)** is the main normalized measure for trends and comparisons.

### Problem statement (plain language)
- People consistently underestimate how often they use fillers.
- Existing feedback is delayed, manual, or awkward (e.g., watching recordings).
- A lightweight, private, on-device tool creates faster improvement loops with less friction.

### Anti-goals (explicitly not building)
- Not a full meeting transcription or recording app.
- Not a social network; sharing is always opt-in and manual.
- Not an intrusive live coach that interrupts speech flow.

---

## 1) Goals, Constraints, and Definition of Done

### Product goals
- Accurately count configurable filler words/phrases in real time.
- Provide a motivating, non-judgmental feedback loop (trends, deltas, goals).
- Make sharing progress effortless (coach report / social share card).

### Business goals
- Build trust via privacy posture and quality.
- Reach sustainable revenue with a fair free tier and a compelling Pro tier.
- Keep support load low via robust UX, clear onboarding, and strong defaults.

### Constraints (explicit)
- iOS 26+ only (no backwards-compat work).
- No server required for MVP; offline-first.
- No third-party analytics SDKs in MVP; use Apple-native measurement where possible.

### Out of scope (MVP)
- Cloud sync and multi-device consistency.
- Apple Watch or Siri integrations.
- Multi-speaker isolation or meeting app integrations.
- Long-form transcript storage and playback by default.
- Enterprise/team dashboards.

### Definition of Done (MVP)
- A user can: **Start → Speak → Stop → Summary → See trend/history → Share**
- Sessions work reliably for typical meeting lengths (up to 60 minutes) with minimal UI jank.
- Accurate counts for the “default filler set” in quiet environments; transparent limitations elsewhere.
- Privacy flow + App Store privacy labels match behavior.

### MVP success checklist (ship gate)
- Onboarding-to-first-session flow works with zero dead ends.
- Live counts are stable (no double-counting when partial results revise).
- Summary shows FPM, total fillers, top fillers, and a clear delta vs prior.
- History list and trend chart are accurate and performant.
- Share card and PDF export work across Mail, Messages, Notes.
- App Review requirements are satisfied (permissions, privacy copy, no surprise data capture).

---

## 2) Target Users and Core Use Cases

### Primary users
- Professionals in meetings and client calls.
- Job seekers practicing interviews.
- Students practicing presentations.
- Public speakers/podcasters.
- Coaches/trainers providing objective feedback.

### Core use case (“Start → Speak → Summary → Trend”)
1. User taps **Start Session**.
2. Speaks naturally in the foreground (screen can dim; locking pauses the session).
3. Sees a minimal live counter (optional distraction lock).
4. Stops session and reviews a clear summary.
5. Tracks improvement over time and shares a report when desired.

### Secondary scenarios (important but not required for MVP)
- Practice mode: short self-guided drills for interviews or talks.
- Coaching mode: generate a shareable report for a coach or mentor.
- Routine check-ins: 2-5 minute daily practice sessions with streak reinforcement.
- High-stakes events: quick pre-meeting calibration to reduce anxiety.

---

## 3) Experience Principles (UX “laws”)

1. **Glanceable during speech:** show only what helps in the moment.
2. **Scannable after speech:** key insight in <2 seconds (FPM + delta + top offenders).
3. **Encouraging tone:** improvements celebrated; setbacks framed as practice signals.
4. **Privacy-forward language:** explain what is processed, where, and what’s retained.
5. **Accessible by default:** Dynamic Type, VoiceOver, high contrast, motion reduction.

### Tone and copy guidelines
- Use practice language: "progress", "trend", "next session", not "failure".
- Offer neutral feedback: "You used 'um' 12 times" instead of judgmental labels.
- Treat uncertain data as such: "May overcount in noisy rooms."
- Keep microcopy short; avoid multi-sentence prompts during live sessions.

---

## 4) MVP Scope (polished, launchable)

### 4.1 Onboarding (first launch)
- 2–3 screens max:
  - “What it does” (count fillers + track trends)
  - “Privacy pledge” (on-device; no audio stored by default)
  - “Try it now” (one-tap 60-second guided first session)
  - Suggested copy (example):
    - “Speak with fewer fillers.” / “Track um/like/you-know in real time.”
    - “On-device and private.” / “Audio is processed on your device and never stored.”
    - “Ready to start?” / CTA: Enable Microphone -> Enable Speech
- Request permissions **at the moment of need**:
  - user taps Start -> pre-permission explainer -> system prompts (Microphone then Speech)
- Keep onboarding focused on first value; no upsell before the first summary.
- If denied: short rationale (“on-device only, no audio stored”), a Settings deep-link, and a “Try demo session” (sample data). Example: “We need mic + speech to count fillers.”

### 4.2 Home (dashboard)
- Primary CTA: **Start Session**
- Secondary:
  - Last session FPM + delta vs last / rolling average (only after first session)
  - This week average FPM
  - Streak + personal best (optional but motivating; keep subtle)
- “Recent sessions” list (3 items) + “See all”.

**Home states**
- Empty state: no sessions yet, highlight Start Session + short "Try a 60-second test". Example: “Ready for your first session?”
- Permission denied: show guidance + Settings deep-link + “Try demo session” (sample data). Example: “We need access to listen.”
- Recovery state: if last session failed, show "Resume analysis" or "Discard".

#### Navigation structure (bd-fwc.5.4)
- Primary sections: Home, History, Settings (Tab API).
- Each tab uses `NavigationStack`.
- Routes: SessionDetail from History, Settings sub-screens from Settings, Summary from completed Session.
- Use `navigationDestination(for:)` for typed routes; keep navigation shallow.
- Validate navigation with empty data (no sessions, denied permissions).

### 4.3 Live session
**Default live view (minimal):**
- Timer
- Big total filler count
- Top 3 offenders (phrase + count)
- Subtle “listening” indicator (thin waveform or pulsing dot)
- Controls: Start / Pause / Stop

**Distraction lock (optional):**
- Toggle to hide offender breakdown and show only timer + total count.

**Stability rules:**
- Live counts update smoothly (throttled) and do not wildly oscillate due to partial transcription revisions.

**Live session states**
- Idle: ready to start (permissions not requested until start).
- Listening: active capture and counting.
- Paused: timer stopped; STT suspended; banner indicates paused.
- Finalizing: short "wrapping up" state while last tokens are committed.
- Error: capture failure; show fallback guidance and a retry action.

### 4.4 Post-session summary
Must show (above the fold):
- **FPM** (primary)
- Total fillers
- Session duration
- Delta vs last session + delta vs rolling average
- “Grade” / encouragement label (A–F or 5-level encouragement scale)
- Top 3 fillers + counts

Also include:
- Breakdown chart by filler type (bar chart; pie is optional)
- “Key moments” (lightweight):
  - worst minute (highest fillers/min)
  - first filler time (e.g., “first filler at 0:47”)
- Share actions:
  - **Share card (image)**
  - **PDF report**
- Edit actions:
  - rename session
  - add tags (e.g., Interview, Meeting)
  - delete session
  - save transcript (optional; default off)

**Summary layout rules**
- FPM and delta must be visible without scrolling.
- If confidence is low (noisy session), show a subtle quality chip with a short explanation.
- "Key moments" should be skimmable and optional (collapse by default if crowded).

### 4.5 History & analytics
- Session list with:
  - date/time, duration, total fillers, FPM, grade
- Filters:
  - date range, tags, specific filler
- Trend charts:
  - weekly and monthly FPM
- Calendar heat map view (optional in MVP; excellent for stickiness)

**Session detail view**
- Full filler breakdown and timeline (if available).
- Notes and tags editing.
- Share actions from detail view as well.

**History states**
- Empty: show a friendly prompt to run a first session.
- Large history: keep scrolling smooth; lazy-load charts where needed.

### 4.6 Settings
- Filler library:
  - search + filter (default / ambiguous / custom)
  - enable/disable per filler
  - add custom fillers (single words + phrases), plus edit/delete
  - custom filler validation: trim/lowercase, collapse whitespace, max length ~32, 1–4 words
  - block duplicates across default/ambiguous/custom (normalized match)
  - edit uses the same validation; delete does not erase historical occurrences
  - mark ambiguous fillers (e.g., “like”, “so”, “you know”) with label “Ambiguous (may overcount)”
- Sensitivity:
  - global slider mapping to minimum confidence threshold (Conservative/Standard/Aggressive)
  - per-filler overrides (optional in MVP; include if cheap)
- Coaching:
  - haptic feedback mode (default off; likely post‑MVP)
- Data & privacy:
  - delete per session (Session Detail -> More -> Delete)
  - delete all data (sessions + transcripts) with explicit confirmation
  - transcript storage toggle (default off; per-session opt-in with save prompt after summary)
  - if transcripts are disabled, offer to purge existing transcripts
  - when transcripts are off, store counts/totals only (no text)
  - retention picker for transcripts: 7/30/90/never (default 30)
  - auto-delete transcripts only (no auto-delete for session summaries), run on app launch/background
- Export:
  - share card + PDF (MVP)
  - optional toggles: enable sharing (default on), include transcript in exports (only if saved)
  - copy note: exports are local; no audio upload
  - JSON/CSV export (post‑MVP)
- Help & feedback:
  - accuracy feedback (“report false positive”)
  - FAQ on limitations (noise, multi-speaker meetings), ambiguity/sensitivity, and accuracy tips
  - Permissions & Privacy link with Settings deep-link
  - “Send feedback” entry: in-app sheet or mailto with diagnostics opt-in only

### 4.7 Default filler library (launch)
Ship with a safe, useful default set plus clearly labeled “ambiguous” options.

**Default enabled (low ambiguity)**
- Hesitations: “um”, “uh”, “erm”, “ah”, “hmm”, “mm”, “uhm”

**Default available but disabled (user can opt in)**
- Common-but-ambiguous: “like”, “so”, “you know”, “I mean”, “kind of”, “sort of”, “actually”, “basically”

**First-run prompt (after first summary)**
- Title: “Track ambiguous fillers?”
- Body: “Words like ‘like’ and ‘so’ can overcount in some contexts. You can change this anytime in Settings.”
- Actions: “Keep off” (default), “Enable”, “Review list”

### 4.8 System states and edge cases
- No permission: show explicit fix steps with Settings deep-link.
- Offline: app still works fully; no banners unless a network-only action is attempted.
- Very short sessions (<15s): show a gentle "try a longer sample" note.
- High-noise sessions: show low-confidence indicator and tips.
- Multi-speaker environment: caution that counts are best-effort.
- Long sessions (>60 min): show battery/heat tips and smooth UI updates.
- App backgrounded or device locked: auto-pause capture and show a resume prompt on return.

---

## 5) Post‑MVP Expansion (phased)

### Phase A — Accuracy + insight
- Timeline view of fillers across the session (sparkline / histogram).
- Per-word trends (e.g., “um” down 30% this month).
- Better ambiguity handling (context hints; silence proximity; user corrections).

### Phase B — Personalization + motivation
- Goals:
  - target FPM
  - target reduction over time
  - target specific filler
- Streaks + milestones (kept gentle).
- Session templates (Interview, Client call) with filler presets.

### Phase C — Coaching experiences
- Optional haptic coaching during live session (configurable intensity).
- “Coach share” workflow (send report to a specific contact).
- Personalized tips generated from patterns (on-device; privacy-safe).

### Phase D — Platform + ecosystem
- Widgets (streak, last session, weekly average).
- Live Activities for active sessions (timer + total fillers).
- Apple Watch companion (start/stop, live count, haptics).
- Siri Shortcuts (“Start filler tracking”).
- Calendar integration for session naming (optional; user-controlled).

### Phase E — Sync + advanced engines (optional)
- iCloud/CloudKit sync for multi-device.
- Custom language model personalization to bias STT toward user fillers (if supported by iOS 26 Speech stack).
- Optional “Pro recognition engine” (offline model) if Apple STT quality is insufficient for key markets.
- Multi-speaker best-effort isolation (clearly labeled as experimental).

### Backlog grooming (bd-fwc.13)
- Impact/Effort tags (H/M/L) for key candidates:
  - Timeline view of fillers: H/M
  - Goals + streaks: M/M
  - Widgets / Live Activities: M/H
  - iCloud sync: H/H
  - Pro templates + PDF customization: M/M
- Proposed milestones:
  - Milestone A: Accuracy + insight (timeline view, ambiguity handling improvements)
  - Milestone B: Motivation (goals, streaks, personalized tips)
  - Milestone C: Distribution (widgets, Live Activities, Shortcuts)

### Priority shortlist (bd-fwc.13.1)
1. Timeline view of fillers (high user insight; depends on stable timestamps and windowed counts).
2. Goals + streaks (motivation lift; depends on reliable session summaries).
3. Widgets / Live Activities (distribution/retention; depends on summary caching + background refresh limits).
4. iCloud sync (multi-device retention; depends on stable SwiftData schema + conflict policy).
5. Coaching tips (value add; depends on reliable error/quality signals).

---

## 6) Speech-to-Text Strategy (iOS 26+)

### Goals
- On-device, low latency, long-session capable.
- Time-indexed tokens for accurate timestamps and “key moments”.
- Graceful degradation by **device capability + locale support** (not just OS).

### Locale and language strategy
- MVP supports English (United States) only (`en-US`).
- Require on-device recognition; if the device cannot do on-device `en-US`, show a clear notice and disable session start (offer demo mode).
- Keep a Settings "Language" selector hidden until more than one locale is supported.

### Latency and battery budgets
- Target end-to-end token latency under 1.5s for live counts.
- Keep UI update rate to 2-4 Hz to reduce redraw and battery drain.
- Prefer VAD or silence suppression to reduce STT workload in quiet gaps.

### Primary engine (iOS 26+): SpeechAnalyzer pipeline
- Use `SpeechAnalyzer` with modules:
  - `SpeechTranscriber` (locale-aware)
  - optional `SpeechDetector` (voice activity detection) to reduce work during silence
- Prefer time-indexed progressive transcription preset (or equivalent) to get token timestamps.
- Treat speech recognition output as **mutable near the present** (partial revisions) and design counting accordingly (see Section 7).

### Secondary engine (within iOS 26+): SFSpeechRecognizer fallback
Use if:
- SpeechAnalyzer is unavailable for a locale/device, or
- quality/regressions are detected in specific languages.

Fallback rules:
- Enforce on-device recognition when supported; otherwise gate with clear messaging.
- Use partial results to drive live UI but protect counts from revision churn.

### Optional “Pro engine” (offline model; post-MVP)
Use only if we can justify:
- accuracy gains for critical locales
- acceptable binary/model size
- battery/thermal behavior
- licensing/compliance clarity

---

## 7) Filler Detection Engine (correct, fast, stable)

### Requirements
- Support single tokens (“um”) and phrases (“you know”).
- Avoid double counting with partial transcription updates.
- Produce time-stamped occurrences for timeline and “key moments”.
- Remain bounded in CPU/memory for long sessions.

### FillerDetector matching + stability window (bd-fwc.3.4)
- Trie-based greedy longest-match phrase detection over normalized tokens.
- Split tokens into committed vs volatile windows; recompute volatile on each update, then commit older tokens.
- Bound work to the window size (O(n) over volatile tokens); keep updates under 300ms.

### Core approach: token stream + stability window
1. Convert transcription output into normalized tokens:
   - `Token(text, startTime, endTime, confidence)`
2. Maintain:
   - **Committed region** (older than stability window; immutable)
   - **Volatile region** (last N seconds; may change as STT revises)
3. On each new transcription update:
   - rebuild matches in the volatile region only (bounded work)
   - commit anything that becomes older than the stability window
4. Live UI totals = committed counts + volatile counts (smoothly updated).

Recommended defaults:
- Stability window: 10–15 seconds (tune empirically).
- UI update rate: 2–4 updates/second max.

### Phrase matching: trie + greedy longest match
- Build a trie over enabled filler phrases (normalized).
- Scan tokens left-to-right:
  - choose the longest matching phrase at each position
  - skip consumed tokens to prevent double counting nested phrases

### Normalization rules
- Locale-aware lowercase using the transcription locale (MVP default: en-US).
- Trim leading/trailing punctuation characters (",.!?;:()[]{}), including repeated punctuation (e.g., "um..." -> "um").
- Normalize smart quotes and apostrophes to ASCII equivalents.
- Collapse internal whitespace; drop empty or punctuation-only tokens.
- Preserve internal apostrophes and hyphens (e.g., "you're", "uh-huh").
- Token boundaries come from the speech engine; match only full tokens (no substring matches).

### Normalization edge cases (documented)
- Quote-wrapped tokens: `"um"` -> `um`.
- Repeated punctuation tokens: `uh,` -> `uh`; `um...` -> `um`.
- Hyphenated fillers: `uh-huh` remains a single token.
- Non-whitespace locales: rely on engine tokenization; no whitespace splitting in MVP (note for future locale-aware tokenizers).

### Normalization unit-test plan (examples)
- `"Um..."` -> `["um"]`
- `"uh,"` -> `["uh"]`
- `'"um"'` -> `["um"]`
- `"you know"` -> `["you", "know"]`
- `"kind of"` -> `["kind", "of"]`
- `"uh-huh"` -> `["uh-huh"]`
- `"um   uh"` -> `["um", "uh"]`
- `"..."` -> `[]`

### Counting edge cases
- Overlapping phrases: longest-match wins to prevent double counts.
- Repeated filler clusters: count each occurrence, but debounce if STT repeats tokens.
- Partial-word corrections: ignore tokens that are shorter than a minimum length.

### Ambiguous fillers (“like”, “right”, “so”)
Default policy:
- ambiguous fillers are **off by default** or clearly labeled with “may overcount”.
Mitigations:
- per-filler toggles
- per-filler confidence threshold override
- optional context hints (post-MVP):
  - pause proximity
  - filler cluster patterns
  - position in utterance

### Sensitivity (user control)
- Global slider maps to:
  - minimum token confidence (or segment confidence)
  - and/or minimum duration heuristics for certain fillers
- Per-filler overrides for high-value cases:
  - always count “um/uh”
  - stricter threshold for “like”

### Metrics computed per session
- Total fillers
- FPM
- Top fillers
- Worst minute / worst 30s window
- Improvement vs:
  - last session
  - rolling 7-session average
- Streak definition (suggested):
  - consecutive sessions with FPM below rolling average (or below goal)

### Metrics and insights (bd-fwc.3.5)
- FPM = total fillers / active minutes (exclude paused time).
- Delta vs previous = (prevFPM - currentFPM) / prevFPM (guard against divide-by-zero).
- Key moments:
  - worst minute (max fillers in any 60s window)
  - first filler time (offset)
  - longest clean streak (gap between fillers)
- Persist derived metrics on finalize for fast summary rendering; recompute only when needed.

---

## 8) Audio + Session Lifecycle (robustness first)

### Audio session configuration
- Configure `AVAudioSession` for speech capture with appropriate mode.
- Consider voice processing when it improves recognition in noisy environments.

**Recommended defaults (validate in spike)**
- Category: `record` (least permissive); use `playAndRecord` only if monitoring is needed.
- Mode: `measurement` first; try a speech-optimized mode (e.g., `spokenAudio`) only if it improves recognition.
- Options: allow Bluetooth headsets when needed; avoid `.mixWithOthers`/`.duckOthers` by default.
- Activate only while listening; deactivate on pause/stop with `setActive(false, options: .notifyOthersOnDeactivation)`.

### Interruptions and recovery
Handle:
- phone calls / alarms / Siri interruptions
- route changes (AirPods connect/disconnect)
- recognizer availability changes

Design sessions as **segments (“Runs”)**:
- A Session may have multiple Runs (continuous capture chunks).
- If the engine restarts, earlier Runs remain valid; totals aggregate across Runs.

### Foreground/background stance (MVP)
- MVP is **foreground-only**; sessions auto-pause when the app backgrounds or the device locks.
- No background audio mode in v1; revisit after App Review and battery validation.

### Session state machine (bd-fwc.3.2)
- States: idle, requestingPermissions, ready, listening, paused, finalizing, error.
- Transitions:
  - idle -> requestingPermissions -> ready (granted) | error (denied)
  - ready -> listening (Start)
  - listening -> paused (Pause/interruption/route change)
  - paused -> listening (Resume)
  - listening/paused -> finalizing (Stop)
  - finalizing -> ready | error
- Outputs: UI state + banner copy, current Run ID, session totals, error codes for diagnostics.

---

## 9) Data Model (SwiftData-first, CloudKit-ready)

### Design goals
- Fast queries for:
  - recent sessions
  - trends by week/month
  - per-filler breakdown
- Minimal storage by default:
  - no audio
  - transcript off by default

### Data retention and privacy
- Store only what is needed to compute metrics and show history.
- Session summaries and counts are retained on device until the user deletes them (no auto‑delete in MVP).
- MVP supports text-only transcripts as an optional per-session save (default off).
- If transcript storage is enabled, auto‑delete after 30 days by default (options: 7/30/90/never).
- Offer "delete all data" and per‑session deletion from Settings and session detail.

### Migration approach
- Keep schema additive; avoid destructive changes.
- Add cached derived fields only when they provide measurable UI performance wins.

### Proposed entities
**Session**
- id, createdAt, start/end, duration
- name (optional), locale
- totals cache: totalFillers, fpm, grade, topFillers snapshot
- quality snapshot: average confidence, “noisy environment” flag (heuristic)
- optional transcript text (opt-in; retained per transcript policy)
- relationships (optional if CloudKit): runs, occurrences, tags

**Run**
- sessionId (relationship)
- start/end offsets
- engine metadata (engine type, locale, configuration version)

**Occurrence**
- sessionId, runId (relationships)
- fillerId (relationship)
- startTimeOffset, endTimeOffset
- confidence

**Filler**
- phrase (normalized)
- category
- isEnabled
- isAmbiguous
- thresholdOverride (optional)
- isCustom (optional)

**Tag**
- name
- relationship: sessions (optional)

**Goal**
- target: all vs specific filler
- targetFPM and/or targetReduction
- start/end dates; active flag
- optional relationship to Filler when scoped to a specific filler

**UserStats (cached)**
- current streak, longest streak
- personal best FPM
- rolling averages

### Relationships and indexing (planned)
- Session 1→many Runs (optional relationship for CloudKit safety).
- Session 1→many Occurrences (optional).
- Session many↔many Tags (optional).
- Goal optional→Filler relationship when scoped.
- Occurrence → Filler relationship for quick breakdowns.

Indexes to add (as needed for queries):
- `Session.createdAt` and/or `Session.start` for history sorting.
- `Occurrence.sessionId` + `Occurrence.startTimeOffset` for timeline views.
- `Occurrence.fillerId` for per‑filler aggregation.

### CloudKit-safe constraints
- All relationships optional.
- No `@Attribute(.unique)`.
- Non-optional properties must have defaults.

### Schema evolution
- Prefer additive changes; test migrations early.
- Keep relationships simple if CloudKit sync is planned.

### Persistence repositories and caching (bd-fwc.3.6)

#### Repository layer (SwiftData)
- SessionRepository: create/finalize sessions; fetch recent and date-range; fetch detail with runs/occurrences; update name/tags; delete.
- OccurrenceRepository: add batch occurrences; fetch by session or filler; delete by session.
- FillerRepository: seed defaults; fetch all; upsert custom fillers; enable/disable; mark ambiguous.
- SettingsRepository: load/update sensitivity; update privacy/transcript policy; toggle ambiguous library.
- TagRepository (optional): fetch all tags; assign/remove tags on sessions.

#### Caching strategy
- Persist derived session metrics on finalize (totalFillers, FPM, grade, topFillers snapshot, worst window).
- History/trend views read cached session totals and aggregate in memory for date ranges.
- Add a lightweight persisted trend cache only if profiling shows history queries are slow.

#### Data consistency rules
- Occurrences are the source of truth for per-session breakdowns.
- Update cached fields after occurrence writes; prefer a single transaction when finalizing.
- Settings or filler-list changes affect future sessions only (no retroactive recompute in MVP).
- Deleting a session removes its occurrences and updates aggregates for affected ranges.

---

## 10) Technical Architecture (iOS 26+ implementation)

### High-level component map
- **AudioCapture**: AVFoundation capture + interruption handling
- **SpeechEngine**:
  - SpeechAnalyzer primary
  - SFSpeechRecognizer fallback
- **TokenStream**: converts engine output into normalized tokens
- **FillerDetector**: trie matching + stability window commit
- **SessionEngine (actor)**: orchestrates lifecycle, aggregates metrics, emits UI state
- **Persistence**: SwiftData repositories + migrations
- **ExportService**: share card + PDF + optional JSON/CSV
- **Insights**: computes deltas, grades, “key moments”

### Core service boundaries (bd-fwc.3)
- **AudioCaptureService**: owns `AVAudioSession` config, start/stop capture, interruptions and route-change handling.
- **SpeechTranscriptionService**: wraps SpeechAnalyzer/SFSpeechRecognizer and emits time-indexed tokens.
- **TokenNormalizer**: pure, locale-aware normalization for matching (lowercase, punctuation trim).
- **FillerMatcher**: trie-based, longest-match phrase detection with ambiguous toggles.
- **CountingEngine**: stability window (volatile/committed) and metric aggregation inputs.
- **SessionCoordinator**: session state machine + Run segmentation; bridges engine output to persistence.
- **SettingsStore**: filler library, sensitivity, and privacy toggles (single source of truth).

### Data flow (end-to-end)
1. AudioCapture streams buffers.
2. SpeechEngine emits token updates with timestamps.
3. TokenStream normalizes and buffers tokens.
4. FillerDetector matches and emits occurrences.
5. SessionEngine aggregates metrics and updates UI state.
6. Persistence writes session summaries + occurrences.
7. ExportService renders shareable artifacts from stored data.

### Speech and audio pipeline (bd-fwc.4)
- Permissions: request mic + speech at session start; denied state shows guidance + Settings deep-link + demo mode.
- Configure `AVAudioSession` (measurement/voice-optimized), then start capture (foreground-only).
- Primary path: SpeechAnalyzer + time-indexed progressive transcription -> TokenStream -> FillerDetector -> SessionEngine.
- Fallbacks:
  - On-device unavailable or SpeechAnalyzer error: switch to SFSpeechRecognizer when possible; otherwise block with a clear unsupported notice.
  - Transcriber errors: auto-pause, persist the current Run, allow retry/resume.
  - Interruptions/route changes: auto-pause and start a new Run on resume; aggregate totals across Runs.

#### AVAudioSession configuration (bd-fwc.4.1)
- Category: prefer `.record` (least-permissive); use `.playAndRecord` only if needed for monitoring.
- Mode: `.measurement` or a speech-optimized mode when available (validate in spike).
- Options: `.allowBluetooth` when needed; avoid background modes and mixing/ducking by default.
- Activate only during listening; deactivate on pause/stop with `setActive(false, options: .notifyOthersOnDeactivation)`.

#### AudioCaptureService behavior (bd-fwc.4.1)
- Exposes capture state (`idle`, `listening`, `paused`, `error`) for UI + SessionCoordinator decisions.
- Requests microphone permission at session start; if denied, surfaces the blocked state with Settings guidance.
- Starts/stops capture on SessionCoordinator commands; streams buffers to SpeechTranscriptionService; never persists raw audio.
- Observes interruption/route-change notifications; auto-pauses and resumes with a new Run when capture restarts.
- Deactivates the session on pause/stop; no background capture in MVP.

#### SpeechAnalyzer integration (bd-fwc.4.2)
- Configure SpeechAnalyzer with SpeechTranscriber using time-indexed progressive transcription.
- Feed audio buffers from AudioCaptureService; emit timestamped tokens into TokenStream.
- Target time-to-first-token <1.5s and update cadence 2–4 Hz (throttle UI updates).
- Keep processing on-device; no network calls and no audio persistence.
- On engine error, pause and allow retry/resume per the fallback behavior below.

#### SFSpeechRecognizer fallback (bd-fwc.4.3)
- Use only when SpeechAnalyzer is unavailable for the locale/device.
- Require on-device recognition; if unsupported, block session start with a clear notice (no network fallback).
- Emit tokens with best-available timestamps (segment time ranges) into TokenStream.
- Keep SessionCoordinator behavior consistent (pause on errors, new Run on resume).
- Record the active engine for diagnostics/QA.

#### SpeechDetector / VAD integration (bd-fwc.4.4)
- Optional optimization; only enable if battery/thermal spike shows clear benefit.
- Gate transcription after silence > X ms; resume on speech detection (tune threshold per spike).
- Use a short pre-roll buffer (e.g., 0.5s) to avoid clipping initial words.
- Treat gating as internal (no user-visible "paused" state).
- If accuracy regresses or VAD errors occur, fall back to continuous transcription.

#### Interruptions and route changes (bd-fwc.4.5)
- Observe AVAudioSession interruption + route change notifications and recognizer availability changes.
- Auto-pause on interruption; persist current Run and show a banner with Resume CTA.
- On resume: start a new Run and aggregate totals across Runs.
- If recognizer becomes unavailable, stop listening, keep data, and allow retry.

#### Error/fallback behavior (bd-fwc.4)
- Permission denied: show fix steps + Settings deep-link; offer demo mode if available.
- On-device unavailable: show “not supported” notice and disable session start.
- SpeechAnalyzer stream errors: pause, surface a banner, allow resume with a new Run.
- Route change/interruption: auto-pause, preserve prior Run, resume with new Run and re-sync UI.

### Project structure (feature-first)
- Sessions: live flow, session engine, summary view models.
- History: list, filters, detail view models.
- Settings: filler library, sensitivity, privacy controls.
- Insights: metrics computation, grades, streaks.
- Export: share card rendering and PDF pipeline.
- Core: shared utilities (tokenization, normalization, date/time formatting).

### Module-to-feature mapping (bd-fwc.3)
- **Live session**: AudioCaptureService → SpeechTranscriptionService → TokenNormalizer/FillerMatcher/CountingEngine → SessionEngine.
- **Summary + insights**: SessionEngine + Insights + Persistence (read models).
- **History/detail**: Persistence queries + Insights recompute if needed.
- **Settings**: SettingsStore drives FillerMatcher inputs and privacy toggles.
- **Export/share**: ExportService uses persisted Session/Occurrence data and summary snapshots.

### Testability posture
- Keep detection logic and metrics in pure Swift modules for unit testing.
- Keep UI as thin as possible; favor view models for state and logic.

### Architecture guardrails (bd-fwc.3)
- SessionEngine is the single source of truth for session state; views never mutate counters directly.
- TokenNormalizer/FillerMatcher/CountingEngine/Insights remain pure and deterministic.
- SwiftData access stays on the main actor via repositories; avoid implicit relationship faulting by explicit fetches.

### Concurrency and UI performance
- SessionEngine as an `actor` to serialize state changes and avoid race conditions.
- UI updates throttled (2–4 Hz) to prevent redraw storms.
- Memory bounded by:
  - volatile window buffer
  - periodic compaction of token history
  - persisting occurrences incrementally

### Error and edge-case UX
- Permissions denied: actionable instructions + Settings deep-link + demo mode.
- Engine unavailable: explain why (locale/device) and suggest alternatives.
- Noisy session: show a gentle “confidence quality” indicator + tips.
- Multi-speaker: transparent limitation; do not pretend to isolate perfectly.

---

## 11) Export & Sharing (delightful, low friction)

### Share outputs (MVP)
1. **Share card (image)** — social/coach friendly
2. **PDF report** — email/Notes friendly

### Recommended implementation
- Render SwiftUI summary view via `ImageRenderer` to produce an image.
- Use `ShareLink` + `Transferable` with `FileRepresentation` for broad compatibility.
- PDF generation:
  - either render a SwiftUI view into PDF or use `UIGraphicsPDFRenderer` where appropriate.

### ExportService interface (bd-fwc.3.7)
**Inputs**
- SessionSummary (date, duration, totals, FPM, top fillers, locale)
- Optional transcript (if saved)
- Optional theme or template identifier (for share card styling)

**Outputs**
- Share card image file URL (PNG or JPEG)
- PDF report file URL
- Optional JSON/CSV data (post‑MVP)

**API sketch**
- `makeShareCard(summary:) async throws -> URL`
- `makePDFReport(summary:transcript:) async throws -> URL`
- `makeExportData(summary:transcript:format:) async throws -> Data` (post‑MVP)
- No UI dependencies; views pass plain summary data and consume file URLs or Data.

**Integration points**
- Summary screen: Share card + PDF actions
- History detail screen: re-export from stored session data
- Settings: “Export data” entry (optional for MVP)

### Share card content rules
- Always include: session date, duration, FPM, total fillers.
- Show top 3 fillers with counts.
- Include a short encouragement line ("Down 12% vs last session").
- Avoid any personally identifying content by default (no names unless user adds).

### Later exports
- JSON/CSV export for trust and portability.

---

## 12) Measurement, Analytics, and Feedback Loops

### Product metrics (privacy-safe)
- Activation: % installs completing first session (target: >60%)
- Completion: % started sessions completed (target: >80%)
- Engagement: sessions/week per active user (target: >3)
- D7 retention (target: >40%), D30 retention (target: >25%)
- Outcome: average FPM change over 30 days (target: >20% improvement)
- Sharing: share rate (target: >10%)
- Quality: user-reported false positives (target: <5%), crash-free sessions (>99.9%)

### Feedback capture (in-app)
- “This was counted incorrectly” flow on summary screen:
  - choose filler type
  - optional note
  - optional “disable this filler” quick action
- Optional “send diagnostics”:
  - config version
  - locale
  - anonymized counts/quality stats
  - never audio by default

### Analytics event catalog (privacy-safe)
- `onboarding_started`, `onboarding_completed`
- `permission_microphone_granted/denied`, `permission_speech_granted/denied`
- `session_started`, `session_paused`, `session_resumed`, `session_completed`, `session_failed`
- `summary_viewed`, `share_card_created`, `pdf_export_created`
- `filler_toggled`, `sensitivity_changed`, `transcript_enabled/disabled`
- `feedback_submitted` (no free text unless user explicitly opts in)

### Pro feature success metrics (bd-fwc.13.2)
- Advanced analytics: weekly viewers %, retention lift vs baseline.
- Multi-speaker: drop in incorrect-count feedback, NPS uplift.
- Coaching plans/tips: completion rate, weekly retention lift.
- Export bundles/customization: share/export rate, paid conversion.
- Decision gate: ship only if metrics show meaningful lift without accuracy or battery regressions.

---

## 13) Quality Plan (tests, evaluation, benchmarking)

### Accuracy evaluation (must-have)
Create a “golden set” dataset:
- 30–50 short samples (or transcripts) covering:
  - accents, speeds, quiet/noisy
  - ambiguous word contexts (“I like pizza”)
  - multi-word phrase usage
Manually label occurrences, then compute:
- precision/recall per filler
- session-level FPM error (absolute and %)

**Golden set protocol**
- Store raw audio locally only on the test device; do not commit to repo.
- Keep a text transcript and labeled occurrences in a private test folder.
- Re-run the same set after algorithm changes to measure regressions.

**Golden set labeling guide**
- Metadata per sample: locale, device model, audio route, noise level, speaker count, session length.
- Label format: transcript + CSV/JSON occurrences with filler phrase, start/end time, and confidence (if available).
- Include ambiguous cases ("I like pizza") and overlapping phrases ("sort of like").

**Golden set checklist (bd-fwc.11.1)**
- Collect 30–50 samples across accents, speeds, and noise conditions.
- For each sample, produce a transcript and label all filler occurrences with timestamps.
- Keep labels in a separate private folder (no audio in repo).
- Spot-check 10–20% for consistency and fix discrepancies.

**Evaluation metrics**
- Precision/recall per filler (and overall).
- Session-level FPM error vs ground truth.
- Ambiguous fillers precision (tracked separately).
- Define FPM error as `abs(fpm_predicted - fpm_truth) / max(1, fpm_truth)`.
- Time-to-first-filler detection (optional quality signal).

### Automated testing
- Unit tests:
  - normalization
  - trie matching (including greedy longest match)
  - stability window commit logic
  - metric calculations (FPM, deltas, streaks)
  - session state machine (pause/resume/stop, interruption recovery)
  - filler toggle and ambiguity handling
- Integration tests:
  - feed prerecorded audio where feasible
  - deterministic token-stream replay (insert/replace/rollback revisions)
  - ensure consistent results across app launches (persistence)
  - export artifact generation (share card + PDF) from a fixed fixture
- UI tests:
  - permission denied path
  - interruption recovery path
  - share/export flows
  - only for flows that unit/integration tests cannot cover

### Performance benchmarks
- 30/60/90 minute sessions on representative devices
- CPU, memory, battery drain, thermals
- UI smoothness (frame drops) and update throttling effectiveness
- Latency targets: token update <1.5s, UI refresh <300ms
- Instruments: Energy Log, Time Profiler, Memory Graph
- Record screen-on vs screen-dim (foreground) battery deltas

### Regression tracking (bd-fwc.11.6)
- Baselines: precision/recall per filler + overall, FPM error mean/median, latency, CPU/memory footprint.
- Regression thresholds: >5% drop in precision/recall or >10% FPM error increase; >20% CPU/memory increase.
- Rerun protocol: re-evaluate golden set, record date + build hash, and store results with the dataset version.

---

## 14) Risk Register (expanded)

| Risk | Failure mode | Mitigation |
|---|---|---|
| Partial transcription revisions | double counting / flicker | stability window + bounded recompute |
| Ambiguous fillers | false positives | default-off/labeling + per-word toggles + confidence thresholds |
| Long sessions | memory growth / lag | run segmentation + bounded buffers + compaction |
| Interruptions | session loss | interruption handlers + multi-run sessions |
| Locale/device variability | on-device unavailable | capability checks + clear messaging + optional engine |
| Battery/thermal | user churn | profiling + throttling + VAD + efficient buffers |
| Trust/privacy | permission refusal | clear pledge + no-audio default + easy delete/export |
| Monetization backlash | bad reviews | generous free tier + transparent Pro value |

### App Review and privacy considerations
- Permission strings must clearly explain on-device processing and audio handling.
- Avoid claims of "100% accuracy" or medical/therapeutic outcomes.
- If offering trials/subscriptions, follow App Store subscription rules and disclosures.

---

## 15) Monetization Strategy (user-trust aligned)

### Recommended: Freemium
**Free tier**
- Unlimited sessions
- Live counting + basic summary
- Limited history window (e.g., 7 days)
- Default filler library + basic toggles

**Pro tier** (subscription or annual; pricing to validate)
- Unlimited history + advanced analytics
- Custom fillers + per-filler thresholds
- Goals + streaks + deeper trends
- Share card templates + PDF report customization
- Widgets / Live Activities
- iCloud sync (if shipped)

### Alternative option
- One-time purchase for “analytics pack” if subscription resistance is high.

### Paywall behavior (if used)
- Do not block the first meaningful value (first session + summary).
- Show Pro upsell only after a user sees their first improvement trend.
- Make it easy to dismiss; never gate core privacy controls.

---

## 16) App Store Optimization + Launch Plan

### Positioning and messaging
- “Track um/like and improve your speaking.”
- Lead with privacy pledge and immediate value.

### Metadata (initial draft)
- Name: “Filler Word Counter”
- Subtitle: “Track um, like, you know — improve”
- Keywords: filler words, public speaking, interview, speech coach, presentation, meeting

### Screenshot storyboard
1. Live session counter (glanceable)
2. Summary with FPM + grade
3. Trend chart showing improvement
4. Breakdown by filler
5. Calendar heat map / history
6. Share card

### App preview video (optional but valuable)
- 15–30s: Start → Speak → Summary → Trend → Share

### Launch checklist
- Privacy policy + terms
- App Store privacy labels validated against implementation
- TestFlight beta with target users (professionals + job seekers)
- Review funnel: in-app prompt after a “win” (improvement milestone)

### Support and FAQ topics
- Why counts may be off in noisy rooms or multi-speaker meetings.
- How to enable/disable ambiguous fillers.
- How to delete data or export reports.
- What "on-device" means and what is stored.

### Competitive landscape (quick)

| Competitor type | Typical strengths | Typical weaknesses | Our differentiation |
|---|---|---|---|
| Filler-word counters | simple counting | dated UX, weak privacy posture | modern SwiftUI + privacy-first defaults |
| AI speech coaches | rich coaching content | heavy onboarding, cloud dependence | fast first value, offline-first, focused scope |
| Voice recorders | reliable recording | no filler-specific insights | purpose-built metrics + shareable reports |

---

## 17) Roadmap and Milestones (phased for low risk)

### Phase 0 — Technical spikes (1–2 weeks)
- SpeechAnalyzer prototype (time-indexed tokens)
- Stability window counting prototype
- Battery/thermal profiling
- SwiftData schema + migration smoke test

### Phase 1 — MVP build
- Session flow (home → live → summary)
- Persistence + history list
- Filler library toggles + sensitivity
- Charts (basic trends)
- Share card + PDF

### Phase 2 — Beta hardening
- Golden set evaluation + tuning
- Interruption and route-change hardening
- UI polish + accessibility audit
- Add feedback/reporting loop

### Phase 3 — Launch
- ASO assets + screenshots
- Pricing/paywall A/B (if possible without creepy tracking)
- Monitor crash reports + reviews; iterate quickly

### Phase 4 — Growth + Pro features
- Goals/streaks + deeper trends
- Timeline view + key moments
- Widgets / Live Activities
- Optional watch + sync (validate demand)

### Phase exit criteria (how we know to move on)
- Phase 0: STT pipeline stable; counting algorithm validated on golden set.
- Phase 1: MVP path complete with stable counts and working exports.
- Phase 2: Beta feedback incorporated; crash-free sessions >99.5%.
- Phase 3: App Review pass; ASO assets complete; pricing validated.
- Phase 4: Pro features show measurable retention or revenue lift.

---

## 18) Decisions Locked (MVP)

### Locale + on-device policy (bd-fwc.1.1)
- Launch locale: English (United States) only (`en-US`) for MVP.
- On-device required: sessions start only when on-device recognition is available for the active locale; otherwise show a clear “not supported” notice and offer demo mode.
- Language picker stays hidden until we support more than one locale.

### Ambiguous filler defaults + messaging (bd-fwc.1.2)
- Default ambiguous fillers are **off** for MVP.
- First-run prompt uses the finalized copy in Section 4.7, with “Keep off” as the default action.
- Settings label for ambiguous fillers is “Ambiguous (may overcount)”.

### Background recording stance (bd-fwc.1.3)
- MVP is foreground-only; sessions auto-pause when the app is backgrounded or the screen locks.
- No background audio mode in v1 to reduce App Review and battery risk.
- UX: show a clear paused state + resume prompt on return to foreground.

### Transcript storage policy (bd-fwc.1.4)
- MVP supports text-only transcript storage as an **optional per-session save** (default off).
- Save prompt appears after the session summary; Settings can enable/disable the prompt.
- Transcripts never include audio and follow the auto-delete policy (default 30 days; options 7/30/90/never).

### Data retention + export policy (bd-fwc.1.6)
- Session summaries and counts are retained until the user deletes them (no auto‑delete in MVP).
- MVP exports are share card + PDF; JSON/CSV export is post‑MVP.
- Delete all clears sessions, runs, transcripts, tags, and cached metrics.

### Permission copy + privacy labels (bd-fwc.1.7)
- Permission strings are finalized in Appendix A.
- In-app privacy pledge text is finalized in Appendix A.
- App Store privacy label mapping for MVP: Data Not Collected (no tracking; on-device only; user-initiated sharing does not count as collection).

### Free vs Pro boundaries + pricing hypothesis (bd-fwc.1.5)
- Free tier (MVP): unlimited sessions, live counting + basic summary, limited history window (7 days), default filler library + basic toggles, share card + basic PDF export.
- Pro tier (hypothesis): unlimited history + trends, custom fillers + per-filler thresholds, advanced analytics, PDF customization + extra share templates, widgets/Live Activities (if shipped), optional iCloud sync (post‑MVP).
- Pricing hypothesis: $4.99/month or $39.99/year (test $49.99/year if retention is strong).
- Upsell timing: after the first improvement trend (never before the first session/summary).

---

## 19) Open Questions (decisions to make early)

1. Do we support optional audio playback (learning value) without creating privacy creepiness?
2. Is meeting-app integration (Zoom/Teams/etc.) worth exploring, or should we stay mic-only?
3. Do we want an enterprise/coaching tier (team dashboards, bulk licensing) or stay B2C-first?
4. Do we add a quick 60-second "practice drill" mode in v1, or keep it as a template later?
5. What is the acceptable false positive rate for ambiguous fillers in the first-time experience?

---

## Appendix A — Permission Copy (final)

- `NSMicrophoneUsageDescription`: "Microphone access lets you run a speaking session. Audio is processed on your device and is never stored; transcripts are saved only if you choose."
- `NSSpeechRecognitionUsageDescription`: "Speech recognition helps count filler words during sessions. Processing happens on your device; no audio leaves your phone."

### In-app privacy pledge (final)
"Your speech stays on your device. We do not store audio. Transcripts are optional per session and can be auto-deleted. You can delete all data anytime."

### App Store privacy labels (MVP)
- Data collection: none (on-device only; no accounts; no analytics in MVP).
- Data tracking: none.
- If optional diagnostics are added later, update labels to reflect the specific data types and purposes.

---

## Appendix B — Implementation Checklists

### Live session checklist
- Smooth UI updates (throttled)
- Stable counts (no double-counting)
- Pause/resume correctness
- Interruption handling
- Clear “listening” indicator
- Permission flow tested (mic + speech prompts, denied state)

### Data deletion checklist
- Per-session delete
- Delete all data (sessions + transcripts)
- Transcript auto-delete (default 30 days; options 7/30/90/never)
- Export data (share card + PDF; JSON/CSV post‑MVP)

---

## Appendix C — Technical Spike Topics (pre-MVP validation)

1. On-device recognition accuracy across accents/speeds/noise.
2. Battery/thermal behavior for 30/60/90 minute sessions.
3. Route-change and interruption recovery (AirPods, calls, Siri).
4. Phrase detection reliability (“you know”, “I mean”) with time-indexing.
5. UI smoothness with throttled updates (no redraw storms).
6. SwiftData schema evolution/migration strategy.

### Spike notes template (use for each spike)
- Setup: device/OS, locale, audio route, presets, build/branch.
- Procedure: duration, script/inputs, environment.
- Metrics: spike-specific measures.
- Findings: key observations + anomalies.
- Go/No-Go: explicit decision + rationale.
- Next actions: mitigation or follow-up work.

### Go/No-Go gates (roll-up)
- STT pipeline: token timestamp drift <=300ms after ~2s and time-to-first-token <=1.5s on target devices.
- Counting stability: oscillation <2/min and final count error <=1% vs final transcript after stop.
- Battery/thermal: thermal state stays <= `.fair` and battery drain <=12–15% per 30 minutes on an older device (measure screen-on vs screen-dim (foreground)).

---

## Appendix D — Spike Notes (in progress)

**Spike Notes Template**
- Setup: device/OS, locale, audio route, presets, build/branch.
- Procedure: duration, script/inputs, environment.
- Metrics: spike-specific measures.
- Findings: key observations + anomalies.
- Go/No-Go: explicit decision + rationale.
- Next actions: mitigation or follow-up.

**Go/No-Go gates (roll-up)**
- STT pipeline: token timestamp drift <=300ms after ~2s and time-to-first-token <=1.5s on target devices.
- Counting stability: oscillation <2/min and final count error <=1% vs final transcript after stop.
- Battery/thermal: thermal state stays <= `.fair` and battery drain <=12–15% per 30 minutes on an older device (measure screen-on vs screen-dim (foreground)).

### bd-fwc.2.1 SpeechAnalyzer time-indexed prototype

**Goal**
- Verify time-indexed tokens are available and stable enough for filler detection.

**Prototype plan**
- Build a minimal iOS 26 sample inside the app target to avoid throwaway code.
- Feed microphone audio into `SpeechAnalyzer` with time-indexed progressive transcription enabled.
- Emit tokens with start/end timestamps and confidence to a rolling log for analysis.
- Run a 5–10 minute on-device session and record:
  - token latency (avg/p95)
  - timestamp monotonicity in committed tokens
  - revision behavior inside the 10–15s stability window
  - qualitative CPU/battery/thermal notes

**Success criteria**
- Token timestamps are present and consistent enough for per-word counting.
- Latency stays within the 1.5s target most of the time.
- No evidence that timestamps in the committed window move backward.

**Open risks**
- Partial results omit timestamps on some devices/locales.
- On-device availability gaps require fallback gating earlier in onboarding.

### bd-fwc.2.2 Stability window counting prototype

**Goal**
- Prevent double counting when partial transcription revisions occur.

**Prototype plan**
- Implement a `TokenBuffer` with committed + volatile windows keyed by token end time.
- Recompute matches only inside the volatile window on each update, then commit older tokens.
- Build a deterministic replay harness that feeds a scripted stream of token revisions.
- Add a "stop" event that forces a final commit and verify totals converge quickly.
- Compare window sizes (5s, 10s, 15s, 20s) and record stability vs latency tradeoffs.

**Success criteria**
- No double counting in the replay harness cases (insert/replace/rollback revisions).
- Live totals stabilize within ~3–5 seconds after stop for typical revisions.
- Recommended window size recorded with rationale and any caveats.

**Open risks**
- Timestamp jitter at the window boundary causes counts to oscillate.
- Engine revisions exceed the chosen window, requiring a larger window or special handling.

### bd-fwc.2.3 Battery and thermal profiling spike

**Goal**
- Quantify battery drain and thermal behavior for 30/60/90 minute sessions to guide UI update throttling and VAD defaults.

**Prototype plan**
- Add a simple in-app profiling mode that runs a timed session and emits structured logs (start/stop, elapsed minutes, UI update rate, VAD on/off).
- Use Xcode Instruments (Energy Log) during each run and capture:
  - average CPU utilization
  - thermal state transitions (`ProcessInfo.processInfo.thermalState`)
  - battery percentage drop per 30 minutes
- Run on at least two device classes:
  - recent flagship (e.g., Pro-class)
  - older/non-Pro device
- Test matrix (on battery, similar ambient conditions):
  - UI update rate 2 Hz vs 4 Hz
  - VAD on vs off
  - screen on vs screen dim (foreground)

**Success criteria**
- Battery drain (percent/hour) recorded for each matrix cell.
- Thermal state stays at `.nominal` or `.fair` for the recommended configuration.
- Clear recommendation for default UI update rate and whether VAD should be enabled.

**Open risks**
- Results vary with ambient temperature and device condition; may need multiple runs.
- Extended runs could surface audio route interruptions that skew measurements.

### bd-fwc.2.4 Interruption and route-change behavior spike

**Goal**
- Validate how interruptions and route changes affect audio capture + SpeechAnalyzer, and define a reliable recovery strategy.

**Prototype plan**
- Instrument session state transitions (idle/listening/paused/finalizing/error) and log:
  - `AVAudioSession` interruption begin/end notifications
  - route-change reasons (AirPods connect/disconnect, Bluetooth, wired)
  - SpeechAnalyzer errors or stream restarts
- Scenarios to exercise on-device:
  - incoming call (decline vs accept)
  - Siri invocation mid-session
  - alarm/timer interruption
  - AirPods connect/disconnect during active session
  - switch input route from built‑in mic to Bluetooth and back
- Record for each scenario:
  - whether tokens pause/resume automatically
  - whether a restart is required
  - user-visible UI state and recovery messaging

**Success criteria**
- Clear state transition map per interruption/route-change case.
- Recommended recovery strategy (auto‑resume vs require user action) documented.
- Guidance on when to create a new Run vs continue the existing Run.

**Open risks**
- SpeechAnalyzer fails to resume after route change without full teardown.
- Repeated interruptions cause session drift or loss of final tokens.

### bd-fwc.2.5 SwiftData migration smoke test

**Goal**
- Validate additive SwiftData schema changes migrate cleanly (no data loss/crash) and confirm CloudKit-safe constraints (optional relationships, defaults).

**Prototype plan**
- Baseline model with sample data (5–10 sessions with Runs/Occurrences and Fillers).
- Change A (additive field): add an optional property (e.g., `summaryNote: String?`) and a defaulted scalar (e.g., `isPinned = false`).
- Change B (new entity + relationship): add `Tag` entity and optional `Session.tags` relationship (CloudKit-safe).
- If needed, add a minimal `VersionedSchema` + `MigrationPlan` for the additive changes.
- Relaunch after each change and verify:
  - existing sessions load
  - totals/occurrences intact
  - new fields present with defaults/optional values
  - relationships remain optional and no `@Attribute(.unique)` is used
- Record migration time and any warnings/errors; repeat on simulator and one physical device if possible.

**Success criteria**
- No migration errors on launch; data integrity preserved across both changes.
- New optional fields initialize with defaults and do not break queries.
- Migration time acceptable (<1–2s for small dataset).
- Limitations (if any) documented with mitigation notes.

**Open risks**
- Non-additive schema changes may require explicit migration handling.
- CloudKit constraints or older OS builds could force model adjustments.
