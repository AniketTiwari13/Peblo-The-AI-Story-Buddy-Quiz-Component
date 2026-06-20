# 🚀 Peblo AI Story Buddy

**Peblo AI Story Buddy** is a next-generation interactive storytelling mobile application built with Flutter. Designed for children, it bridges the gap between passive listening and active reading comprehension by combining emotive AI voices, synchronized real-time text highlighting, and interactive, context-aware quizzes.

This app is engineered to feel premium, responsive, and highly intelligent, setting it far apart from generic text-to-speech reading apps.

---

## ✨ What Makes Peblo AI Story Buddy Unique?

Unlike standard reading apps that rely on monotonous device voices and static text, Peblo AI offers a fully integrated, state-of-the-art interactive experience:

*   **🎙️ Studio-Quality AI Voices (ElevenLabs Integration)**  
    The app integrates with the ElevenLabs API (`eleven_multilingual_v2` model) to provide deeply emotive, premium character voices (like George the Storyteller, Bella, and Jessica). This turns a simple text into a captivating audio performance.

*   **🎯 Real-Time, Millisecond-Precise Word Highlighting**  
    Using custom alignment data fetched directly from the ElevenLabs `/with-timestamps` API, the app tracks and highlights the exact word being spoken in real-time. This visually anchors the child's attention to the text, aiding in reading comprehension and focus.

*   **🧠 Intelligent Hybrid TTS Architecture**  
    The app is built with extreme resilience. If the user is offline, the API key is missing, or ElevenLabs is temporarily unavailable, the app instantly and silently falls back to the native Flutter device TTS engine. **The UI adapts instantly** without breaking the flow or crashing the app.

*   **💾 Smart Local Audio & Alignment Caching**  
    To drastically reduce API costs and eliminate loading times, the app employs an advanced SHA-256 local caching strategy. Every generated story-voice combination (both the `.mp3` audio and the `alignment.json` timestamps) is cached locally on the device. Replaying a story with a previously used voice happens instantly, entirely offline, and consumes zero additional API credits.

*   **💬 Context-Aware Dynamic Quiz Feedback**  
    Instead of generic, repetitive "Good job!" messages, the AI Buddy provides dynamic, story-aware praise. The custom feedback engine actively analyzes the quiz question and the correct answer. If the story was about a "blue gear," the Buddy will say, *"Yes! You remembered the color blue!"* or *"Yes! You found the missing gear!"* This keeps the interaction feeling natural, intelligent, and deeply connected to the story context.

*   **🎛️ Fluid Playback & State Controls**  
    The app features an uninterrupted UX. Users can pause, resume from the exact stopped position, or restart the story. Even switching the narrator mid-story is handled gracefully, maintaining the clean UI state.

*   **📳 Immersive Haptics & Visual Celebrations**  
    Every interaction feels alive. Tapping quiz answers provides distinct haptic feedback for success or error, coupled with subtle, animated UI state changes from the AI Buddy character to reward the child's effort.

---

## 🛠️ Setup & Configuration

### Prerequisites
*   Flutter SDK (v3.12.0 or higher)
*   Dart SDK
*   Android Studio / Xcode for emulators

### 1. Install Dependencies
Run the following command in the root directory to fetch all required packages:
```bash
flutter pub get
```

### 2. Configure ElevenLabs API Key (Required for Premium Voices)
For security and best practices, **the ElevenLabs API key is never hardcoded into the source files.** 
To use the premium AI voices, you must pass your API key securely as an environment variable when running or building the app.

When running from the terminal, use the `--dart-define` flag:
```bash
flutter run --dart-define=ELEVENLABS_API_KEY=your_elevenlabs_api_key_here
```
*Note: If you omit this flag, the app's Hybrid TTS architecture will automatically fall back to using the standard device/system voice for all characters. It remains completely fully functional!*

### 3. Building for Production
If you wish to build an APK with the premium voices enabled:
```bash
flutter build apk --dart-define=ELEVENLABS_API_KEY=your_elevenlabs_api_key_here
```

---

## 🏗️ Technical Architecture & How It Works

*   **State Management (Riverpod):** The app utilizes `flutter_riverpod` to strictly separate the UI layer from business logic. State is isolated into providers (like `ttsNotifierProvider`, `quizProvider`, and `voiceProvider`), ensuring clean widget rebuilds and a highly responsive interface.
*   **Audio Generation:** When a premium voice is requested, the app makes an HTTP POST call to the ElevenLabs API. It parses the Base64 audio string into a playable format and maps the character-level start/end timestamps to word indices.
*   **Background Timer Synchronization:** A high-frequency background timer syncs the `audioplayers` current duration stream with the exact millisecond offsets provided by the alignment data, applying a dynamic text-style highlight to the active word in the UI.
*   **JSON-Driven Quizzes:** The quiz engine is entirely data-driven. It parses a JSON model, automatically randomizes option ordering, handles any number of potential answers (3, 4, 5+ options), and manages its own internal state machine (`Answering` -> `Correct/Wrong` -> `Reveal` -> `Completed`).
*   **Dynamic Feedback Engine:** A custom `QuizFeedbackService` inspects the active `QuizModel` upon a correct answer, utilizing simple substring matching against colors, character names, and key story objects to construct a relevant, varying string of praise on the fly.

---

## 🚧 Current Limitations
*   **Cache Eviction:** Cached audio `.mp3` and `.json` files remain in the application directory indefinitely. There is currently no LRU (Least Recently Used) automatic garbage collection implemented, meaning local storage will grow over time as more stories are read.
*   **System TTS Highlighting Precision:** When falling back to the local device TTS, exact timestamp-based highlighting is less precise since the native engines (`flutter_tts`) do not natively return granular, word-level alignment arrays ahead of time.