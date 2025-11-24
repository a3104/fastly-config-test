# Setup Instructions

This project was created in an environment without the Flutter CLI toolchain. Therefore, the platform-specific build files (iOS/Android/Web) were not generated.

To build and run this application, please follow these steps:

## 1. Generate Platform Files

Run the following command in the root of the project (`fast_gmail_reader/`) to generate the `ios`, `android`, `web`, etc. directories:

```bash
flutter create . --org com.example
```

## 2. Configure Google Sign-In (iOS)

1.  **Get `GoogleService-Info.plist`**:
    *   Go to the Firebase Console.
    *   Add an iOS app to your project.
    *   Download `GoogleService-Info.plist`.
    *   Place it in `ios/Runner/GoogleService-Info.plist` (you will need to add it to the Xcode project manually or via Runner in Xcode).

2.  **Update `Info.plist`**:
    *   Open `ios/Runner/Info.plist`.
    *   Add the `CFBundleURLTypes` for Google Sign-In. You can copy the structure from `ios_config_stubs/Info.plist` provided in this repo.
    *   Replace `REPLACE_WITH_YOUR_REVERSED_CLIENT_ID` with the value from your `GoogleService-Info.plist`.

## 3. Configure Google Sign-In (Android)

1.  **Get `google-services.json`**:
    *   Download it from Firebase Console.
    *   Place it in `android/app/google-services.json`.

2.  **Verify `build.gradle`**:
    *   Ensure the google services classpath is added to project-level `build.gradle` and the plugin is applied in app-level `build.gradle`. (Standard FlutterFire setup).

## 4. Run the App

```bash
flutter run
```
