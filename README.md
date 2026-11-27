# Monopoly Helper

A mobile companion app for Monopoly:
- **2 dice** in the center you can roll with animation.
- **Chance deck** shown face-down above the dice — tap to draw a card, which flips to reveal it.
- **Community Chest deck** shown face-down below the dice — same behavior.
- Card text and dice-roll history are served from a **MySQL** database through a small **Node.js/Express API**.

## Why a backend instead of Flutter talking to MySQL directly?

Mobile apps shouldn't hold database credentials or open a raw connection to MySQL —
anyone could extract the credentials from the app and hit your database directly.
The standard, secure pattern (used here) is:

```
Flutter app  --HTTP-->  Node.js/Express API  --SQL-->  MySQL
```

If you truly want the Flutter app to speak MySQL directly (e.g. for a local/offline
prototype only, never for production), the `mysql1` or `mysql_client` Dart packages
exist, but this is not recommended and isn't included here.

## 1. Set up MySQL

```bash
mysql -u root -p < backend/schema.sql
```

This creates the `monopoly_helper` database with `cards` (seeded with the full
classic Chance & Community Chest decks) and `rolls` tables.

## 2. Run the backend API

```bash
cd backend
cp .env.example .env   # then edit .env with your MySQL credentials
npm install
npm start
```

The API will run on `http://localhost:3000` with:
- `GET  /api/cards?type=chance` / `?type=community`
- `POST /api/rolls` `{ "die1": 3, "die2": 5 }`
- `GET  /api/rolls`

## 3. Run the Flutter app

```bash
cd flutter_app
flutter pub get
flutter run
```

In `lib/services/api_service.dart`, set `baseUrl` to point at your backend:
- Android emulator: `http://10.0.2.2:3000` (already the default)
- iOS simulator / desktop: `http://localhost:3000`
- Physical device: `http://<your-computer's-LAN-IP>:3000`

If the API is unreachable, the app automatically falls back to a built-in local
copy of both decks so it's still usable offline — dice rolls just won't be logged.

## Project structure

```
monopoly_helper/
├── flutter_app/
│   ├── pubspec.yaml
│   └── lib/
│       ├── main.dart                  # Home page: Chance (top) / Dice (middle) / Community Chest (bottom)
│       ├── models/game_card.dart
│       ├── services/api_service.dart  # Calls the backend, falls back to local data
│       ├── services/local_decks.dart  # Offline fallback deck data
│       └── widgets/
│           ├── dice_widget.dart       # Animated rolling dice
│           └── card_deck_widget.dart  # Face-down deck + flip-reveal dialog
└── backend/
    ├── server.js
    ├── db.js
    ├── schema.sql                     # MySQL schema + seed data
    └── routes/
        ├── cards.js
        └── rolls.js
```

## Ideas to extend this

- Add a "players" table and a running balance / net worth tracker.
- Add a property board with rent calculator.
- Track who currently holds a "Get Out of Jail Free" card.
- Add authentication so multiple game groups can have separate roll histories.
