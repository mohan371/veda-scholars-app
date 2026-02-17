# Veda Scholars - Continuation Context

## Project Summary
**Project Name:** Veda Scholars
**Type:** EdTech SaaS Platform (Flutter App + Node.js Backend)
**State:** Production-Ready (Demo Phase)

## Technical Context

### Frontend (Flutter)
- **Path:** `c:\dev\flutter_projects\veda_scholars`
- **Architecture:** MVVM / Feature-based Clean Architecture.
- **Key Services:**
  - `ApiClient` (Singleton, production-configured, 40s timeout).
  - `SocketService` (Singleton, WebSocket only, Auto-connect).
  - `AppConfig` (Centralized environment config).
- **Status:** Release build generated.

### Backend (Node.js)
- **Path:** `c:\dev\flutter_projects\veda_scholars_backend`
- **Architecture:** MVC (Express + Mongoose).
- **Status:** Deployed on Render (`https://veda-scholars-backend.onrender.com`).
- **Recent Fixes:** Added root route `/`, configured CORS for production.

## Credentials & Config
- **Backend URL:** `https://veda-scholars-backend.onrender.com`
- **Admin Setup:** See `ADMIN_CREDENTIALS.md`.

## Active Tasks
1.  **Demo Verification:** Testing the Release APK on real devices.
2.  **Monitoring:** Checking Render logs for any "waking up" delays.

## Critical Files
- `lib/core/config/app_config.dart`: **DO NOT MODIFY** without understanding production impact.
- `lib/core/services/api_client.dart`: **DO NOT MODIFY**, contains critical retry logic.
- `lib/core/services/socket_service.dart`: **DO NOT MODIFY**, tuned for Render connectivity.

## How to Resume
1.  Ask: "What is the status of the Veda Scholars production build?"
2.  Check: `walkthrough.md` for the latest verification steps.
3.  Command: `flutter run --release` to test locally if needed.
