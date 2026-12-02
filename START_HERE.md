# תרגול 7 · מה יש כאן ומה עושים

## מה יש כאן
- `server/` · הבאקאנד: שרת פייתון מוכן להפעלה (main.py, run.py, requirements.txt)
- `dart_files/` · שני קבצי Dart לאפליקציה: api.dart, main.dart

## מה עושים
1. מפעילים את השרת: פותחים את server ב-VS Code, טרמינל, ואז
   - Windows:  py run.py
   - Mac:      python3 run.py
   - WSL:      פעם אחת  sudo apt install -y python3-venv  ואז  python3 run.py
   בודקים:  http://127.0.0.1:8000/docs
2. יוצרים פרויקט Flutter בשם notes_app (בתוך התיקייה tirgul7), ומריצים בו:  flutter pub add http
3. מעתיקים את שני הקבצים מ-dart_files לתיקייה notes_app/lib (main.dart מחליף את הקיים)
4. בוחרים מכשיר (Chrome) ולוחצים F5. רואים את הפתקים מהשרת.
5. המשימה: מוסיפים מחיקת פתק בשרת ובאפליקציה, ומגישים ב-GitHub.

כל ההסברים נמצאים בדף התרגול.
