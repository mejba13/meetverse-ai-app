<div align="center">

# MeetVerse AI — Mobile App

### AI-Powered Video Conferencing | Flutter Mobile Client

<img src="https://img.shields.io/badge/Flutter-3.38.7-02569B?style=for-the-badge&logo=flutter&logoColor=white" alt="Flutter" />
<img src="https://img.shields.io/badge/Dart-3.10.7-0175C2?style=for-the-badge&logo=dart&logoColor=white" alt="Dart" />
<img src="https://img.shields.io/badge/LiveKit-Video-FF6B35?style=for-the-badge&logo=webrtc&logoColor=white" alt="LiveKit" />
<img src="https://img.shields.io/badge/Riverpod-State-7C4DFF?style=for-the-badge" alt="Riverpod" />
<img src="https://img.shields.io/badge/Platform-Android%20%7C%20iOS-green?style=for-the-badge&logo=android&logoColor=white" alt="Platform" />

<br />

The Flutter mobile client for **MeetVerse AI** — a next-generation AI-powered video conferencing platform with intelligent meeting co-pilot, real-time transcription, smart action items, and a vibrant Neon Noir design system.

<br />

| Repository | Description | Stack |
|:----------:|:-----------:|:-----:|
| [**meetverse-ai**](https://github.com/mejba13/meetverse-ai) | Web Server & Frontend | Next.js 15, WebRTC, Prisma |
| **meetverse-ai-app** *(this repo)* | Mobile App (Android & iOS) | Flutter 3.38, LiveKit, Riverpod |

</div>

---

## Features

- **HD Video Conferencing** — Real-time video/audio powered by LiveKit with adaptive quality
- **AI Meeting Co-Pilot** — Live transcription, smart summaries, and action item extraction
- **Smart Dashboard** — Meeting analytics, upcoming schedule, and quick-join functionality
- **In-Meeting Chat** — Real-time messaging with file sharing and emoji reactions
- **Action Items** — AI-generated tasks with assignment and tracking
- **Organization Management** — Team workspaces, roles, and member management
- **Push Notifications** — Firebase-powered alerts for meetings, invites, and reminders
- **Biometric Auth** — Fingerprint/Face ID login with secure token storage
- **Global Search** — Search across meetings, participants, transcripts, and action items
- **Neon Noir Theme** — Dark-first design with Lime (#CAFF4B) and Purple (#9B5DE5) accents

---

## Screenshots

> *Coming soon*

---

## Architecture

```
lib/
├── core/                    # Shared infrastructure
│   ├── network/             # Dio client, interceptors, API config
│   ├── router/              # GoRouter setup with auth guards
│   ├── storage/             # Secure storage & shared preferences
│   ├── theme/               # Neon Noir design system
│   ├── widgets/             # Reusable UI components
│   ├── utils/               # Helpers & extensions
│   └── providers/           # Core Riverpod providers
│
├── features/
│   ├── auth/                # Login, registration, biometric auth
│   ├── dashboard/           # Home screen, meeting stats
│   ├── meeting_room/        # LiveKit video room, controls, participants
│   ├── ai_features/         # Transcription, summaries, AI assistant
│   ├── chat/                # In-meeting & persistent chat
│   ├── action_items/        # Task management & tracking
│   ├── notifications/       # Push notifications & in-app alerts
│   ├── profile/             # User profile & settings
│   ├── organization/        # Team & workspace management
│   └── search/              # Global search functionality
│
└── main.dart                # App entry point
```

Each feature follows **Clean Architecture** with `data/`, `domain/`, and `presentation/` layers.

---

## Tech Stack

| Category | Technology |
|----------|-----------|
| **Framework** | Flutter 3.38.7 / Dart 3.10.7 |
| **State Management** | Riverpod 2.6 |
| **Navigation** | GoRouter 14.8 |
| **Video/Audio** | LiveKit Client 2.3.3 |
| **Networking** | Dio 5.7 with JWT auto-refresh |
| **Storage** | Flutter Secure Storage, Hive, SharedPreferences |
| **Push Notifications** | Firebase Messaging + Local Notifications |
| **Authentication** | Google Sign-In, Biometric (local_auth) |
| **UI/Animation** | flutter_animate, Shimmer, Google Fonts (Plus Jakarta Sans) |
| **Charts** | FL Chart |

---

## Related Repository

| | Web Server |
|---|---|
| **Repo** | [mejba13/meetverse-ai](https://github.com/mejba13/meetverse-ai) |
| **Stack** | Next.js 15, WebRTC, Prisma, AI Services |
| **Description** | Full-stack web platform — server API, real-time transcription, smart action items, and vibrant modern UI |

The mobile app connects to the MeetVerse AI web server for authentication, meeting management, AI features, and real-time communication.

---

## Getting Started

### Prerequisites

- Flutter SDK 3.38.7+
- Dart SDK 3.10.7+
- Android Studio / VS Code
- Android minSdk 24+ / iOS 14+
- [MeetVerse AI Web Server](https://github.com/mejba13/meetverse-ai) running (for backend API)

### Installation

```bash
# Clone the repository
git clone https://github.com/mejba13/meetverse-ai-app.git
cd meetverse-ai-app

# Install dependencies
flutter pub get

# Run the app
flutter run
```

### Build

```bash
# Android APK
flutter build apk --release

# Android App Bundle
flutter build appbundle --release

# iOS
flutter build ios --release
```

---

## Design System

The app uses a **Neon Noir** design language with kinetic energy:

| Token | Value | Usage |
|-------|-------|-------|
| **Ink** | `#0A0A0A` | Background |
| **Lime** | `#CAFF4B` | Primary accent |
| **Purple** | `#9B5DE5` | Secondary accent |
| **Text Primary** | `#FFFFFF` | Headings & body |
| **Text Secondary** | `#C0C0C0` | Subtitles |
| **Text Tertiary** | `#808080` | Hints & captions |

Font: **Plus Jakarta Sans** — crisp rendering on dark backgrounds.

All animations respect `MediaQuery.disableAnimations` for accessibility.

---

## Developed By

<div align="center">

<img width="380" height="420" alt="engr-mejba-ahmed" src="https://github.com/user-attachments/assets/83e72c39-5eaa-428a-884b-cb4714332487" />


### **Engr Mejba Ahmed**

**AI Developer | Software Engineer | Entrepreneur**

[![Portfolio](https://img.shields.io/badge/Portfolio-mejba.me-10B981?style=for-the-badge&logo=google-chrome&logoColor=white)](https://www.mejba.me)
[![LinkedIn](https://img.shields.io/badge/LinkedIn-Connect-0A66C2?style=for-the-badge&logo=linkedin&logoColor=white)](https://linkedin.com/in/mejba)
[![GitHub](https://img.shields.io/badge/GitHub-Follow-181717?style=for-the-badge&logo=github&logoColor=white)](https://github.com/mejba13)

</div>

---

## Hire / Work With Me

I build AI-powered applications, mobile apps, and enterprise solutions. Let's bring your ideas to life!

| Platform | Description | Link |
|----------|-------------|------|
| **Fiverr** | Custom builds, integrations, performance optimization | [fiverr.com/s/EgxYmWD](https://www.fiverr.com/s/EgxYmWD) |
| **Mejba Personal Portfolio** | Full portfolio & contact | [mejba.me](https://www.mejba.me) |
| **Ramlit Limited** | Software development company | [ramlit.com](https://www.ramlit.com) |
| **ColorPark Creative Agency** | UI/UX & creative solutions | [colorpark.io](https://www.colorpark.io) |
| **xCyberSecurity** | Global cybersecurity services | [xcybersecurity.io](https://www.xcybersecurity.io) |

---

<div align="center">
  <sub>Built with Flutter & AI</sub>
</div>
