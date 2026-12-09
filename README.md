# Aspiron Mobile App - Kerala PSC Health Inspector Ed-Tech

**Aspiron** is an enterprise-grade mobile application built with Flutter, designed specifically for **Kerala PSC Health Inspector Gr.II** aspirants. The application adheres strictly to **Feature-First Clean Architecture**, utilizes **Riverpod 2.x** for reactive state management, **Dio** for resilient networking with automated 401 session ejection, and incorporates native anti-piracy protections.

---

## 🏛 Clean Architecture Directory Structure

```
lib/
├── core/
│   ├── constants/
│   │   ├── api_endpoints.dart       # API URLs & standard error codes
│   │   ├── app_colors.dart          # Emerald/Teal medical theme palette
│   │   └── psc_rules.dart           # PSC scoring (+1.0, -0.33) & proctoring rules
│   ├── network/
│   │   ├── api_response.dart        # Generic API wrapper
│   │   ├── auth_interceptor.dart    # Bearer token injection & 401 concurrent login ejection
│   │   ├── dio_client.dart          # Dio client with mock backend adapter
│   │   └── session_heartbeat_service.dart # 60s playback heartbeat monitor
│   ├── security/
│   │   ├── native_security_channel.dart # Android FLAG_SECURE & iOS UIScreen.captured bridge
│   │   └── watermark_widget.dart    # Dynamic 5s Cartesian animated forensic watermark
│   └── theme/
│       ├── app_theme.dart           # Material 3 Dark theme configuration
│       └── malayalam_typography.dart# Noto Sans Malayalam & Manjari typography
├── features/
│   ├── auth/
│   │   ├── data/ (auth_repository.dart, token_storage.dart)
│   │   ├── domain/ (user_session.dart)
│   │   └── presentation/ (auth_controller.dart, login_screen.dart, splash_screen.dart)
│   ├── batches/
│   │   ├── data/ (batch_repository.dart)
│   │   ├── domain/ (batch_model.dart, module_model.dart, lecture_model.dart)
│   │   └── presentation/ (batch_dashboard_screen.dart, batch_detail_screen.dart, widgets/)
│   ├── player/
│   │   ├── domain/ (video_source.dart)
│   │   └── presentation/ (secure_player_screen.dart, player_controller.dart, widgets/)
│   └── quiz/
│       ├── data/ (quiz_repository.dart)
│       ├── domain/ (question_model.dart, quiz_model.dart, quiz_result_model.dart)
│       └── presentation/ (quiz_controller.dart, quiz_screen.dart, result_screen.dart, widgets/)
└── main.dart
```

---

## 🛡 Security & Piracy Prevention Implementations

### 1. Android Anti-Screen Recording & Anti-Screenshot
- **File:** `android/app/src/main/kotlin/com/aspiron/app/MainActivity.kt`
- **Implementation:** Configures `window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)` in `onCreate` and `configureFlutterEngine`.
- **Result:** Screenshots are completely blocked by the OS; screen recordings and app switcher thumbnails show solid black surfaces.

### 2. iOS Anti-Screen Recording & AirPlay Detection
- **File:** `ios/Runner/AppDelegate.swift`
- **Implementation:** Observes `UIScreen.capturedDidChangeNotification` and exposes a real-time `FlutterEventChannel("com.aspiron.security/capture_events")`.
- **In-App Action:** The instant iOS screen recording or AirPlay begins, playback is paused and the entire video surface is obscured by `ScreenCaptureWarningOverlay` ("Screen recording/mirroring detected. Playback suspended.").

### 3. Dynamic Forensic Watermark Engine
- **File:** `lib/core/security/watermark_widget.dart` (`ForensicWatermarkOverlay`)
- **Format:** Displays `{Student Name} | {Masked Phone: 98****1234} | {Batch Code}`.
- **Opacity:** Calibrated to 18–22% (visible across both light and dark video frames without impeding study).
- **Movement:** Employs a periodic 5-second `Timer` generating randomized Cartesian coordinate alignments `(x, y)` with smooth cubic transitions to neutralize cam-ripping and crop attacks.

### 4. Single-Active-Session & 401 Interceptor
- **Files:** `lib/core/network/auth_interceptor.dart`, `lib/core/network/session_heartbeat_service.dart`
- **Mechanism:** On receiving HTTP 401 with `SESSION_TERMINATED_CONCURRENT_LOGIN`, local tokens are cleared from `flutter_secure_storage`, all routes are popped, and the user is redirected to `LoginScreen` with the alert: *"You have been logged out because this account was logged in from another device."*
- **Heartbeat:** `SessionHeartbeatService` sends background pings to `POST /api/v1/sessions/heartbeat` every 60 seconds during playback.

---

## 📝 Kerala PSC Content & Quiz Engine

- **Syllabus Units:**
  1. Unit 1: Public Health Laws & Acts (KPH Act, FSSAI 2006, RBD Act)
  2. Unit 2: Epidemiology & Communicable Disease Control (Dengue, KFD, Nipah, Leptospirosis)
  3. Unit 3: Food Hygiene, Milk Sanitation & Nutrition (HTST Pasteurization, Horrocks Test)
  4. Unit 4: Environmental Sanitation & Solid Waste Management (Biomedical Color Coding)
  5. Unit 5: Maternal & Child Health, UIP Immunization Schedule
- **Bilingual Typography:** Full support for Malayalam Unicode (`Noto Sans Malayalam`, `Manjari`) and English (`Inter`).
- **Scoring Formula:** Final Score = `(Correct * 1.0) - (Incorrect * 0.33)`.
- **Anti-Cheat Proctoring:** Detects app backgrounding and split-screen usage via `WidgetsBindingObserver`. Displays a warning dialog and auto-submits upon the 2nd violation.

---

## 🚀 Running the Project

```bash
# 1. Install dependencies
flutter pub get

# 2. Run unit tests
flutter test

# 3. Launch on connected Android device / Emulator
flutter run -d android

# 4. Launch on iOS Simulator / iPhone
flutter run -d ios
```
