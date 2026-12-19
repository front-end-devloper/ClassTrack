# ClassTrack

ClassTrack is a Flutter mobile application for classroom management and attendance tracking. It supports both teacher and student workflows, including authentication, class creation, secure student enrollment, GPS-based attendance verification, quiz tracking, and role-based dashboard access.

## Features

- Teacher and student authentication with Firebase Auth
- MVVM architecture using Provider
- Teacher dashboard for class management and attendance monitoring
- Student dashboard for joined classes, sessions, and attendance history
- Class creation with automatic join codes
- Secure student enrollment via join code
- GPS attendance validation with location radius checks
- Attendance timer for short session tracking
- Quiz system with automatically scored multiple-choice questions
- Role-based Firestore access control
- Material 3 UI design

## Tech Stack

- Flutter + Dart
- Firebase Authentication
- Cloud Firestore
- Firebase Storage
- Cloud Functions for backend logic
- Provider for state management
- Geolocator for location access
- Material 3 design system

## Project Structure

```text
classtrack/
├── android/                 # Android project files
├── ios/                     # iOS project files
├── lib/
│   ├── core/                # shared utilities and constants
│   ├── models/              # data models
│   ├── services/            # Firebase and business logic services
│   ├── viewmodels/          # MVVM providers and state logic
│   ├── views/               # Screens and UI pages
│   ├── firebase_options.dart # Firebase configuration for platforms
│   └── main.dart            # app entry point
├── functions/               # Firebase Cloud Functions
├── assets/                  # images and UI assets
├── firebase.json            # Firebase project config
├── firestore.rules          # Firestore rules
├── pubspec.yaml             # Flutter dependencies and app metadata
├── analysis_options.yaml    # linting rules
├── README.md                # project documentation
└── test/                    # tests
```

## Prerequisites

Before running this project, install:

- Flutter SDK (this project targets Dart SDK ^3.13.7)
- Android Studio or VS Code with Flutter extension
- Xcode for iOS development (macOS only)
- Firebase CLI
- Node.js 18+ for Cloud Functions
- A Firebase project with Firestore, Authentication, and Cloud Functions enabled

## Installation

1. Clone the repository:

```bash
git clone <repository-url>
cd classtrack
```

2. Install Flutter dependencies:

```bash
flutter pub get
```

3. Install Firebase Functions dependencies:

```bash
cd functions
npm install
cd ..
```

4. Sign in to Firebase:

```bash
firebase login
```

5. Connect the project to your Firebase app if needed:

```bash
flutterfire configure --project=classtrack-bc5db
```

This project already includes generated Firebase options in `lib/firebase_options.dart`, but if you are using a different Firebase project, regenerate them with the command above.

## Firebase Setup

### 1. Create the Firebase project

In the Firebase Console:

- Create a new project or use the existing `classtrack-bc5db` project
- Enable:
  - Authentication
  - Firestore Database
  - Cloud Functions
  - Firebase Storage

### 2. Enable Authentication providers

For this app, enable the following sign-in methods in Firebase Authentication:

- Email/Password

### 3. Enable Firestore

Create a Firestore database in production or test mode, then deploy the rules shown below.

### 4. Deploy Cloud Functions

From the project root:

```bash
firebase deploy --only functions
```

This app uses the callable Cloud Function `joinClass`, which is implemented in `functions/index.js`.

## Android Configuration

The project already contains `android/app/google-services.json`.

For GPS attendance, add these permissions to `android/app/src/main/AndroidManifest.xml`:

```xml
<uses-permission android:name="android.permission.INTERNET" />
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION" />
<uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION" />
```

If you want background location access for some advanced attendance logic, also add the relevant Android manifest entries and request runtime permission handling in the app.

## iOS Configuration

For location-based attendance, add these keys to `ios/Runner/Info.plist`:

```xml
<key>NSLocationWhenInUseUsageDescription</key>
<string>This app needs your location to verify attendance in class.</string>
```

If using a more advanced flow, also add the relevant location usage descriptions for Always/Background access where required by Apple guidelines.

## Firestore Security Rules

A basic role-based rule set for the app is included in `firestore.rules`.

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    function isSignedIn() {
      return request.auth != null;
    }

    function hasRole(role) {
      return isSignedIn() &&
        get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role == role;
    }

    match /users/{userId} {
      allow read: if isSignedIn() && (request.auth.uid == userId || hasRole('teacher'));
      allow create: if isSignedIn() && request.auth.uid == userId;
      allow update, delete: if isSignedIn() && request.auth.uid == userId;
    }

    match /classes/{classId} {
      allow read: if isSignedIn();
      allow create: if hasRole('teacher');
      allow update, delete: if hasRole('teacher') && resource.data.teacherID == request.auth.uid;
    }

    match /enrollments/{enrollmentId} {
      allow read: if isSignedIn();
      allow create: if isSignedIn() && request.resource.data.studentID == request.auth.uid;
      allow update, delete: if isSignedIn() && resource.data.studentID == request.auth.uid;
    }

    match /attendance/{attendanceId} {
      allow read: if isSignedIn();
      allow create, update: if hasRole('teacher') || resource.data.studentID == request.auth.uid;
    }

    match /quizzes/{quizId} {
      allow read: if isSignedIn();
      allow create, update, delete: if hasRole('teacher');
    }

    match /results/{resultId} {
      allow read: if isSignedIn() && (resource.data.studentID == request.auth.uid || hasRole('teacher'));
      allow create: if isSignedIn() && request.resource.data.studentID == request.auth.uid;
    }
  }
}
```

Deploy the rules with:

```bash
firebase deploy --only firestore:rules
```

## Running the App

Launch the app in debug mode:

```bash
flutter run
```

For a specific device:

```bash
flutter devices
flutter run -d <device-id>
```

## Production Build

Android:

```bash
flutter build apk
```

Or:

```bash
flutter build appbundle
```

iOS:

```bash
flutter build ios
```

## Common Troubleshooting

- Firebase initialization error: ensure `lib/firebase_options.dart` matches your Firebase project.
- Cloud Function not found: deploy functions again after modifying `functions/index.js`.
- Android location permission not working: confirm the runtime permission request is added in the app and the manifest includes the required permissions.
- App not connecting to Firestore: validate your Firebase project ID and Firestore rules.

## Notes

This project follows a practical classroom management workflow where:

- teachers create classes and generate join codes
- students enroll using a class code
- attendance is validated using location awareness
- quizzes and scoring are stored under Firestore collections for teacher reporting

It is structured to be extended with real student analytics, export features, and deeper reporting dashboards.

## License

This project is for academic/mobile programming use and can be adapted for educational or personal development purposes.
