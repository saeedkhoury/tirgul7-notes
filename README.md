# Tutorial 7 — Notes

Saeed Khoury

A Hebrew Flutter app for viewing, adding, and deleting notes on a FastAPI server.

## Run the project

From the repository root, start the server in one terminal.

```sh
cd server
python3 run.py
```

On Windows, use `py run.py`. The launcher installs the required packages. Open [Swagger](http://127.0.0.1:8000/docs) to try the API.

From the repository root in a second terminal, start the Flutter app.

```sh
cd notes_app
flutter pub get
flutter run -d chrome
```

## Delete a note

The trash button calls `deleteNote` in [api.dart](notes_app/lib/api.dart). The [server](server/main.py) handles `DELETE /notes/{note_id}` and returns HTTP 200 with `{"deleted": 1}` when note 1 is deleted. A missing ID returns HTTP 404.

The [notes screen](notes_app/lib/main.dart) removes the row after the server confirms deletion. Refresh reloads the remaining notes. If deletion fails, the note stays visible and the app shows an error. The server stores notes in memory and resets when restarted.

## Screenshots

**Notes before deletion**

![Two notes with a trash button on each row](screenshots/app.png)

**After deleting the first note and refreshing**

![The second note remains in the refreshed list](screenshots/after_delete.png)

**DELETE in Swagger**

![Swagger showing a successful DELETE request and response](screenshots/docs_delete.png)
