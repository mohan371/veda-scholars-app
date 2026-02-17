# Veda Scholars - Technical Documentation

## 1. Project Overview
Veda Scholars is a comprehensive EdTech SaaS platform designed to bridge the gap between students, partners, and universities. It features a cross-platform mobile application (Flutter) for users and a robust backend (Node.js) for data management and real-time communication.

## 2. Technology Stack

### Frontend (Mobile App)
- **Framework:** Flutter (Dart)
- **State Management:** Provider
- **Networking:** `http` with custom `ApiClient` wrapper
- **Real-time:** `socket_io_client`
- **Local Storage:** `flutter_secure_storage` (Tokens), `shared_preferences` (Settings)
- **UI Components:** Material Design, `fl_chart`, `lottie`, `shimmer`
- **Architecture:** Feature-based Clean Architecture (MVVM-like)

### Backend (API)
- **Runtime:** Node.js
- **Framework:** Express.js
- **Database:** MongoDB (Mongoose ODM)
- **Authentication:** JWT (JSON Web Tokens)
- **Real-time:** `socket.io`
- **Security:** `helmet`, `cors`, `express-rate-limit`, `bcryptjs`
- **File Uploads:** `multer` (Local/Cloud)

## 3. High-Level Architecture
The system follows a client-server architecture with a RESTful API and WebSocket connection for real-time events.

**Client (Flutter):**
- **Presentation Layer:** Screens, Widgets, Providers
- **Domain/Data Layer:** Repositories, Models, Data Sources (ApiClient)
- **Core Layer:** Config, Services, Utils

**Server (Node.js):**
- **API Layer:** Routes, Controllers
- **Service Layer:** Business Logic (Socket Service)
- **Data Layer:** Mongoose Models, Database Connection
- **Middleware:** Auth, Validation, Error Handling, Tenant Resolution

## 4. Key Features
- **Authentication:** Secure Login/Register with JWT.
- **University Management:** Browsing, searching, and applying to universities.
- **Application Tracking:** Real-time status updates on applications.
- **Real-time Support:** Chat system between Users (Student/Partner) and Admins.
- **Notifications:** Push-like notifications via Socket.IO.
- **Admin Panel:** User management, analytics, and support dashboard.
- **Multi-Tenancy:** Tenant-aware middleware for localized data handling (if applicable).

## 5. Deployment Setup
- **Backend:** Deployed on Render (`https://veda-scholars-backend.onrender.com`)
- **Frontend:** Distributed via APK for Android.
- **Database:** MongoDB Atlas (Cloud)

## 6. Configuration
- **Client:** `lib/core/config/app_config.dart` manages environment constants.
- **Server:** `.env` file manages secrets (PORT, MONGODB_URI, JWT_SECRET).
flutter build apk --release