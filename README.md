# DevInterview AI

A Flutter mobile app that helps software engineers prepare for technical interviews by analyzing their CV and job descriptions, then generating personalized mock interview questions with AI-powered feedback.

## Features

- **Authentication** — Email/password and Google Sign-In with Firestore user profiles
- **Dashboard** — Stats, quick actions, dark/light mode
- **CV Upload** — PDF/DOCX upload to Firebase Storage with Gemini AI extraction
- **Job Description** — Paste text or upload PDF with AI skill extraction
- **Match Analysis** — CV vs JD comparison with match score and recommendations
- **Mock Interview** — 10 AI-generated questions with per-answer evaluation
- **Interview Report** — Overall score, strong/weak areas, detailed breakdown
- **History** — Past sessions with reopenable reports
- **AdMob** — Banner ads (Dashboard, Reports) and rewarded ads (extra sessions, detailed feedback)

## Tech Stack

| Layer | Technology |
|-------|------------|
| UI | Flutter, Material 3, Glassmorphism |
| State | Riverpod |
| Navigation | Go Router |
| Backend | Firebase Auth, Firestore, Storage |
| AI | Google Gemini API |
| Ads | Google AdMob |

## Project Structure

```
lib/
├── core/           # Theme, router, constants, widgets, utils
├── features/       # Feature screens (auth, dashboard, interview, etc.)
├── models/         # Data models
├── providers/      # Riverpod providers
├── repositories/   # Data layer abstraction
├── services/       # Firebase & AI services
├── app.dart
├── main.dart
└── firebase_options.dart
```

## Setup

### 1. Prerequisites

- Flutter SDK (stable channel)
- Firebase project
- Gemini API key
- AdMob account (optional for testing — test IDs included)

### 2. Firebase

```bash
dart pub global activate flutterfire_cli
flutterfire configure
```

Enable in Firebase Console:
- Authentication (Email/Password, Google)
- Cloud Firestore
- Firebase Storage

### 3. Firestore Security Rules

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
    match /resumes/{docId} {
      allow read, write: if request.auth != null && request.auth.uid == resource.data.uid;
      allow create: if request.auth != null && request.auth.uid == request.resource.data.uid;
    }
    match /job_descriptions/{docId} {
      allow read, write: if request.auth != null && request.auth.uid == resource.data.uid;
      allow create: if request.auth != null && request.auth.uid == request.resource.data.uid;
    }
    match /interviews/{docId} {
      allow read, write: if request.auth != null && request.auth.uid == resource.data.uid;
      allow create: if request.auth != null && request.auth.uid == request.resource.data.uid;
    }
  }
}
```

### 4. Gemini API Key

Copy the example config and add your key:

```bash
copy dart_defines.example.json dart_defines.json
# Edit dart_defines.json and paste your Gemini API key
```

Run with:

```bash
flutter run --dart-define-from-file=dart_defines.json
```

Or press **F5** in Cursor/VS Code (uses `.vscode/launch.json`).

### 5. Run

```bash
flutter pub get
flutter run
```

## Firestore Collections

| Collection | Fields |
|------------|--------|
| `users` | uid, name, email, createdAt |
| `resumes` | uid, fileUrl, skills, experience, createdAt |
| `job_descriptions` | uid, content, requiredSkills, createdAt |
| `interviews` | uid, score, questions, feedback, createdAt |

## Premium Ready

The `UserModel` includes an `isPremium` flag. Gate ads and session limits behind this field for future subscription features.

## License

Private — All rights reserved.
