# Friend of the Earth

A cross-platform Flutter app for recycling awareness and waste reporting.

## Features
- **AI Chatbot**: Simulate waste classification.
- **Heatmap**: View and report waste locations.
- **Dashboard**: Track user stats and points.
- **Profile**: Manage user profile and settings.
- **Offline First**: Uses local dummy data and in-memory storage.

## Getting Started

1.  **Prerequisites**: Ensure you have Flutter installed (SDK >=3.0.0 <4.0.0).
2.  **Install Dependencies**:
    ```bash
    flutter pub get
    ```
3.  **Run the App**:
    ```bash
    flutter run
    ```

## Project Structure
- `lib/config`: App configuration, colors, themes.
- `lib/l10n`: Localization files (English, Arabic).
- `lib/models`: Data models.
- `lib/screens`: UI screens organized by feature.
- `lib/services`: Dummy local repository service.
- `lib/utils`: Helper functions and validators.
- `lib/widgets`: Reusable UI components.

## Notes
- This app uses `setState` for state management.
- No external services or network calls are made.
- Data is reset when the app is restarted.
