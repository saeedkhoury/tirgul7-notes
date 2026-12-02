# Tutorial 7 — Notes

FastAPI notes server and Flutter starter source files for Tutorial 7.

## Run the server

```sh
cd server
python3 run.py
```

On Windows, use `py run.py`. The launcher installs the required packages.
Open http://127.0.0.1:8000/docs to try the endpoints.

## R1: Delete a note

`DELETE /notes/{note_id}` deletes an existing note and returns HTTP 200 with
`{"deleted": note_id}`. A missing note returns HTTP 404.

In Swagger, execute DELETE with ID `1`, then GET `/notes` to confirm removal.
Deleting the same ID again returns 404. Notes are held in memory and reset
when the server restarts.

## Flutter app

The `dart_files/` directory contains the starter `api.dart` and `main.dart`.
Create a Flutter project, add the `http` dependency, and copy these files into
its `lib/` directory. See [START_HERE.md](START_HERE.md) for the original setup
instructions. This repository does not currently include a complete Flutter
project or the app-side delete button.
