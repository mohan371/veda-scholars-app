📦 VEDA SCHOLARS – MASTER CONTEXT DOCUMENT
🏗 Project Overview

Project Name: Veda Scholars
Type: Multi-role SaaS Platform (Flutter + Node.js + MongoDB)
Purpose: Bridge students from Education to Employment

🧱 Architecture Overview
📱 Frontend

Framework: Flutter

Architecture: Clean Architecture

State Management: Provider

Networking: Custom ApiClient

Realtime: Socket.IO

Storage: SecureStorageService

🖥 Backend

Node.js + Express

MongoDB (Atlas)

Socket.IO

JWT Authentication

Role-based middleware

🌍 Deployment

Backend: Render

Database: MongoDB Atlas

Production URL:

https://veda-scholars-backend.onrender.com
👥 User Roles

Student

Industry Partner

University Partner

Admin (Veda Support)

🔐 Authentication System

JWT based

SecureStorage for token

Role-based route protection

Production CORS configured

🧠 Implemented Features
Phase 1–5 (Core)

Authentication

University listing

Applications

Role-based routing

Phase 6

Analytics dashboard

Phase 7

Notification system

Phase 8

AI Matching algorithm

Match percentage UI badge

Phase 9

Payment infrastructure (mock)

Phase 10

Security hardening

Helmet

Compression

Rate limit

MongoDB indexing

Phase 11

Play Store prep

Phase 14

Advanced weighted AI matching

Phase 15

Subscription model

Feature gating

Phase 16

Support Chat system (admin-user model)

Phase 17

Production readiness

💬 Support System Design (IMPORTANT)
Intended Behavior

User sends message

Message stored with:

senderId

receiverId (admin)

role

timestamp

Admin sees conversations grouped by user

Admin replies privately

Real-time sync via Socket.IO

🎨 Brand Identity
Colors

Primary Navy: #0B1F3A

Premium Gold: #C6A24F

Secondary Blue Gradient

Design Style

Premium

Corporate

Clean

Minimal glassmorphism

🛠 Key Core Files
Flutter
lib/core/config/app_config.dart
lib/core/network/api_client.dart
lib/core/services/socket_service.dart
lib/features/support/
lib/features/auth/
lib/features/university/
Backend
server.js
src/app.js
src/routes/
src/controllers/
src/models/
src/middleware/
⚙ Production Configuration

All localhost URLs removed

Using AppConfig for baseURL

20s timeout

Retry logic enabled

Socket autoConnect enabled

🚀 Current Status

Backend deployed

APK build working

Production connected

Support system partially rebuilt

Demo ready

🎯 Future Roadmap

Fully rebuild support system

Admin web dashboard

Notification improvements

AI matching refinement

Scalability improvements

Investor-ready demo