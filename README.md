# Pickup

> **To-do apps remember your tasks. Pickup remembers your train of thought.**

On-device AI that captures your mental context the moment you're interrupted and restores it the moment you return.

---

## The problem

Every interruption (a call, a colleague, a notification, a meeting) wipes out your mental context. Research by Gloria Mark at UC Irvine found it takes about **23 minutes** to fully return to a task after being interrupted.

To-do apps, notes and calendars track *what* you need to do. Nothing captures *where your head was*: what you'd figured out, what you were about to try, what was open in front of you.

## Who has it

- Developers, designers, students and freelancers who work in fragmented time
- Parents, caregivers, nurses and support staff whose day is interrupt-driven
- People with ADHD, for whom losing the thread is the hardest part of the day

## What Pickup does

1. **Park it in 5 seconds.** Tap (or say "Pickup") and talk: *"Fixing the login bug, the problem is in token refresh, next I'll check the expiry."*
2. **Resume Card.** On-device AI combines your voice note, an optional photo of your screen / notebook / whiteboard, and context (time, place) into a one-glance card:
   **Where I was → What I'd figured out → My exact next step.**
3. **Auto-detect interruptions.** Phone calls, standing up and walking away, or leaving your workspace trigger a one-tap "Park this?" prompt.
4. **Restore at the right moment.** When the call ends or you're back at your desk, the Resume Card shows on your lock screen.
5. **Weekly insight.** How many interruptions, estimated time lost, and your best focus windows.

## What the phone does

| Phone capability | How Pickup uses it |
|---|---|
| **Voice** | On-device speech-to-text captures a thought hands-free in seconds |
| **Camera** | One photo of a screen, whiteboard, notebook or desk; on-device OCR + vision extracts the context |
| **Sensors** | Accelerometer + activity recognition + call state detect "you stood up / took a call"; Wi-Fi / Bluetooth / geofence detect "you're back" |
| **On-device AI** | A small on-device LLM (Gemini Nano on Android, Apple on-device models on iOS) writes the Resume Card locally, offline |
| **Lock screen** | Widgets and notifications deliver the card exactly when you return |

**Privacy by design:** work context can be sensitive. Voice, photos and summaries are processed and stored on the device. Nothing is uploaded by default.

## MVP scope (hackathon build)

- [x] Voice capture → transcript
- [x] Resume Card generation (on-device LLM, with rules-based fallback)
- [x] Camera snapshot + OCR attached to the card
- [x] Call-state / motion interruption trigger
- [x] "Welcome back" notification with the card
- [ ] Stretch: geofence / Wi-Fi return detection
- [ ] Stretch: weekly focus insights
- [ ] Stretch: wearable "tap to park" shortcut

## Architecture

See [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md).

```
Trigger (tap / voice / sensor)
        -> Capture (mic, camera, context)
        -> On-device AI (STT, OCR, summarizer)
        -> Resume Card (local DB)
        -> Return detector (call ended / back at desk)
        -> Lock-screen notification + widget
```

## Tech stack

- **App:** Flutter (single codebase, Android + iOS)
- **Speech:** `speech_to_text`
- **OCR:** Google ML Kit text recognition
- **Sensors:** `sensors_plus`, activity recognition, call state
- **On-device LLM:** Gemini Nano (AICore) on Android; rules-based summarizer fallback elsewhere
- **Storage:** local SQLite (`sqflite`)
- **Notifications:** `flutter_local_notifications`

## Getting started

```bash
cd app
flutter pub get
flutter run
```

## Repo layout

```
pickup-context-restore/
  README.md
  docs/
    ARCHITECTURE.md
  app/
    pubspec.yaml
    lib/
      main.dart
      models/resume_card.dart
      ai/summarizer.dart
      capture/interruption_detector.dart
```

## Why it matters

Lost focus is a universal, measurable cost. Pickup turns it into a 5-second habit and a 5-second recovery, and it does so privately, on the device you already carry.

## License

MIT
