# Pickup architecture

## Flow

```
 +-----------------+      +------------------+      +-------------------+
 |  TRIGGERS       | ---> |  CAPTURE         | ---> |  ON-DEVICE AI     |
 | tap / voice     |      | mic (voice note) |      | speech-to-text    |
 | incoming call   |      | camera (photo)   |      | OCR               |
 | motion: left    |      | context (time,   |      | LLM summarizer    |
 |   desk          |      |   place, app)    |      | (rules fallback)  |
 +-----------------+      +------------------+      +---------+---------+
                                                              |
                                                              v
 +-----------------+      +------------------+      +-------------------+
 |  DELIVERY       | <--- |  RETURN DETECTOR | <--- |  RESUME CARD      |
 | lock-screen     |      | call ended       |      | where I was       |
 | notification    |      | back at desk     |      | what I'd figured  |
 | home widget     |      | (geofence/Wi-Fi) |      | next step         |
 +-----------------+      +------------------+      +-------------------+
                                  (stored locally in SQLite)
```

## Components

| Component | Responsibility | Mobile capability |
|---|---|---|
| `capture/interruption_detector.dart` | Decide when to offer "Park this?" | Accelerometer, activity recognition, call state |
| `ai/summarizer.dart` | Turn transcript + OCR text into a Resume Card | On-device LLM |
| `models/resume_card.dart` | Card data model and serialization | Local storage |
| Return detector (stretch) | Decide when to show the card | Geofence, Wi-Fi/Bluetooth |

## Privacy model

- All speech, images and summaries stay on the device.
- No account required, no cloud calls by default.
- Optional cloud summarizer fallback is opt-in only and sends text, never images or audio.

## Failure handling

- No on-device LLM available: fall back to a rules-based summarizer (first sentence = where I was, sentence containing "next" = next step).
- OCR fails: the card is built from the voice note alone.
- Missed trigger: the user can always park manually with one tap.
