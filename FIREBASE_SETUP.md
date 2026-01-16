# Firebase Setup Instructions

This guide will help you set up Firebase for the Bizz Tracker app.

## Prerequisites

1. A Google account
2. Flutter installed on your computer
3. Android Studio or VS Code with Flutter extensions

## Step 1: Create a Firebase Project

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Click **"Add project"** or **"Create a project"**
3. Enter project name: **"Bizz Tracker"** (or any name you prefer)
4. Click **"Continue"**
5. Disable Google Analytics (optional, not required for this project)
6. Click **"Create project"**
7. Wait for the project to be created, then click **"Continue"**

## Step 2: Add Android App to Firebase

1. In Firebase Console, click the **Android icon** (or **"Add app"** → **Android**)
2. Enter Android package name: **`com.example.bizz_tracker`**
   - You can find this in `android/app/build.gradle` under `applicationId`
3. Enter App nickname (optional): **"Bizz Tracker Android"**
4. Click **"Register app"**
5. Download the `google-services.json` file
6. Place the file in: `android/app/google-services.json`
7. Click **"Next"** → **"Next"** → **"Continue to console"**

## Step 3: Add iOS App to Firebase (Optional - for iOS development)

1. In Firebase Console, click **"Add app"** → **iOS**
2. Enter iOS bundle ID: **`com.example.bizzTracker`**
   - You can find this in `ios/Runner.xcodeproj` or `ios/Runner/Info.plist`
3. Enter App nickname (optional): **"Bizz Tracker iOS"**
4. Click **"Register app"**
5. Download the `GoogleService-Info.plist` file
6. Place the file in: `ios/Runner/GoogleService-Info.plist`
7. Click **"Next"** → **"Next"** → **"Continue to console"**

## Step 4: Enable Firebase Authentication

1. In Firebase Console, go to **"Authentication"** in the left sidebar
2. Click **"Get started"**
3. Go to **"Sign-in method"** tab
4. Enable **"Email/Password"**:
   - Click on **"Email/Password"**
   - Toggle **"Enable"** to ON
   - Click **"Save"**
5. Enable **"Google"** Sign-In:
   - Click on **"Google"**
   - Toggle **"Enable"** to ON
   - Enter your project support email
   - Click **"Save"**

## Step 5: Enable Cloud Firestore

1. In Firebase Console, go to **"Firestore Database"** in the left sidebar
2. Click **"Create database"**
3. Select **"Start in test mode"** (for development)
   - **Note:** For production, you'll need to set up security rules
4. Choose a location (select the closest to you)
5. Click **"Enable"**

## Step 6: Configure Android Build Files

1. Open `android/build.gradle` (project-level)
2. Add the following in the `dependencies` section:
   ```gradle
   dependencies {
       classpath 'com.google.gms:google-services:4.4.0'
   }
   ```

3. Open `android/app/build.gradle` (app-level)
4. Add at the **top** of the file (after other plugins):
   ```gradle
   apply plugin: 'com.google.gms.google-services'
   ```

## Step 7: Install FlutterFire CLI (Recommended)

1. Open terminal/command prompt
2. Install FlutterFire CLI:
   ```bash
   dart pub global activate flutterfire_cli
   ```

3. Configure Firebase for your Flutter project:
   ```bash
   flutterfire configure
   ```
   - Select your Firebase project
   - Select platforms (Android, iOS, etc.)

**Note:** If you don't use FlutterFire CLI, you'll need to manually create `lib/firebase_options.dart`. The app will work without it if you initialize Firebase manually.

## Step 8: Install Dependencies

Run the following command in your project directory:

```bash
flutter pub get
```

## Step 9: Run the App

```bash
flutter run
```

## Troubleshooting

### Error: "Default FirebaseApp is not initialized"
- Make sure `google-services.json` is in `android/app/` folder
- Make sure you've added the Google Services plugin in `build.gradle` files
- Run `flutter clean` and `flutter pub get`

### Error: "Google Sign-In not working"
- Make sure Google Sign-In is enabled in Firebase Console
- Make sure you've added SHA-1 fingerprint for Android (for release builds)

### Error: "Firestore permission denied"
- Check Firestore security rules in Firebase Console
- For development, you can use test mode rules temporarily

## Security Rules (For Production)

When you're ready to deploy, update Firestore security rules:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Users can only access their own data
    match /users/{userId}/{document=**} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
  }
}
```

## Need Help?

- [Firebase Documentation](https://firebase.google.com/docs)
- [FlutterFire Documentation](https://firebase.flutter.dev/)
- [Flutter Documentation](https://docs.flutter.dev/)

