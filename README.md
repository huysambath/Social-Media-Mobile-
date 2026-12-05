# KaiFin Mobile

This is a Flutter app with a simple production-style structure. The folders are
organized by feature, but the code stays beginner-friendly and readable.

## Where to start

Read the files in this order:

1. `lib/main.dart` starts the app and provides shared app state.
2. `lib/app/app.dart` creates `MaterialApp`.
3. `lib/app/routes/app_router.dart` chooses which screen to open.
4. `lib/features/auth/screens/login_screen.dart` shows the login UI.
5. `lib/features/auth/provider/auth_provider.dart` holds login state.
6. `lib/features/auth/services/auth_service.dart` calls the auth API.
7. `lib/features/home/services/post_service.dart` calls the post API.
8. `lib/features/home/services/story_service.dart` calls the story API.

The main pattern is:

```text
Screen -> Provider -> Service -> API
```

- A **screen** displays widgets and reads user input.
- A **provider** stores loading, error, and user state.
- A **service** sends requests to the backend.
- A **model** converts Dart objects to and from JSON.

## Folder guide

- `lib/app/` contains app setup and routes.
- `lib/core/` contains shared helpers used by many features.
- `lib/features/auth/` contains login, register, auth state, auth API, and auth widgets.
- `lib/features/home/` contains the home feed, post screens, post API, and home widgets.
- `lib/features/splash/` contains the splash screen.

Inside a feature folder:

- `screens/` contains full pages.
- `widgets/` contains smaller UI pieces used by screens.
- `provider/` contains state that screens can watch.
- `services/` contains backend API calls.
- `models/` contains simple data classes.

Story widgets are grouped in `lib/features/home/widgets/story/`:

- `story_strip.dart` shows story avatars on the home screen.
- `story_reaction_controls.dart` shows counts and reaction choices.
- `story_reaction_burst.dart` animates the selected reaction.
- `story_viewer_widgets.dart` contains the story header, image, and progress bars.

## Useful commands

```bash
flutter pub get
flutter run
flutter analyze
flutter test
```
