# Kampus

A campus events app for CSCI311. Students find events, register and get a QR ticket. Club representatives create events, scan tickets at the door and see attendance.

- `frontend/` is the Flutter app
- `backend/` is the Flask API
- `database/` has the MySQL schema and sample data
- `Docs/API.md` is the API contract: every endpoint, who owns it, and whether it is done

## What you need

- MySQL 8 (MySQL Workbench is fine)
- Python 3 (tested with 3.14)
- Flutter (tested with 3.50)

## 1. Create the database

From the project folder, run the two files in this order:

```
mysql -u root -p < database/schema.sql
mysql -u root -p < database/seed.sql
```

In MySQL Workbench, open each file and run it (the lightning icon) instead.

To start again from scratch, run `DROP DATABASE kampus;` first. The schema file stops with an error if the tables already exist.

## 2. Start the backend

```
cd backend
python -m venv venv
venv\Scripts\activate          (on Mac or Linux: source venv/bin/activate)
pip install -r requirements.txt
copy .env.example .env         (on Mac or Linux: cp .env.example .env)
```

Open `backend/.env` and set `MYSQL_PASSWORD` to your MySQL password, and `SECRET_KEY` to any long random text. Then:

```
python run.py
```

Open http://127.0.0.1:5000/api/health in a browser. It should say the database is connected. If it doesn't, run `python check_database.py` to see the MySQL error.

## 3. Run the app

Keep the backend running, and in a second terminal:

```
cd frontend
flutter pub get
flutter run
```

The app finds the backend by itself on Windows, the web and the Android emulator. On a real phone, put the phone and the PC on the same Wi-Fi and pass the PC's IP address:

```
flutter run --dart-define=API_URL=http://192.168.1.20:5000/api
```

## Demo accounts

Every account in the sample data uses the password `Kampus123`.

| Email | Role |
|---|---|
| student@example.com | Student |
| ahmed@example.com | Representative of Student Union Club |
| mariam@example.com | Representative of RPM Club |
| omar@example.com | Representative of Eagles Club |
| nour@example.com | Representative of IEEE Club |

A club that signs up in the app starts as `pending`. To approve it for a demo, set its `approval_status` to `approved` in the `clubs` table.

## Forgot password

No email is sent yet. After "Send reset link", the link appears in the terminal where `python run.py` is running. Copy it into the app's "I already have a reset link" screen.

## Tests

```
cd frontend
flutter test
```
