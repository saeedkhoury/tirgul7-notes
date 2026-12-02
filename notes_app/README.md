# Notes app · Tutorial 7

Flutter app matching the exercise: Hebrew, right-to-left notes list, loading and connection-error screens, refresh, add a note, and delete a note.

## Run

Keep the Python server running in the other VS Code window on port 8000. In this project:

```sh
flutter pub get
flutter run -d chrome
```

Or press F5 in VS Code using **Notes app (Chrome)**.

The app uses `http://127.0.0.1:8000` for Chrome and the iOS simulator, and `http://10.0.2.2:8000` for the Android emulator.

## API

- `GET /notes`: 200 with a list of `{id, text}` notes.
- `POST /notes`: JSON `{text}`, returning 201 with the created note.
- `DELETE /notes/{id}`: 200 with `{deleted: id}`; 404 for a missing note.

The trash button removes a row only after the server confirms deletion. A failed request keeps the note and shows `המחיקה נכשלה. השרת רץ?`. Refresh reloads the server's notes. Data lives in server memory and resets when that server restarts.

## Check

```sh
flutter analyze
flutter test
flutter build web
```

Widget tests cover loading, adding, blank-input handling, deletion followed by refresh, failed deletion, and retrying a failed load.
