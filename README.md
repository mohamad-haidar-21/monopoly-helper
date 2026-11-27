# Monopoly Helper

A Flutter companion app for playing the **Arabic / Lebanese edition of Monopoly**. It replaces the physical dice and the Chance and Community Chest card piles with one simple, dark-themed screen.

## Features

- **Dice roller:** two animated dice with a rolling sound effect and a running total. Tap the **Roll Dice** button *or anywhere in the dice area* to roll.
- **Chance deck (النصيب):** tap to draw a random card, shown in a pop-up with a card-flip sound.
- **Community Chest deck (الصندوق):** works the same way as the Chance deck.
- **No repeats until the deck is empty:** each drawn card is marked as used. When a deck runs out, you are offered a button to reshuffle it (**إعادة البطاقات**).
- **Fully offline:** everything is stored on the device with SQLite. No server, account, or internet connection is needed.
- **Arabic card text:** all cards are written in Arabic and use Lebanese place names and currency (ليرة).

## Tech stack

| Purpose | Package |
|---|---|
| Framework | [Flutter](https://flutter.dev) (Dart 3, Material 3, dark theme) |
| Local database | [`sqflite`](https://pub.dev/packages/sqflite) |
| File paths | [`path`](https://pub.dev/packages/path) |
| Sound effects | [`audioplayers`](https://pub.dev/packages/audioplayers) |

## Getting started

### Prerequisites

- Flutter SDK (Dart `>=3.0.0 <4.0.0`)
- Android Studio or VS Code with the Flutter plugin
- An Android emulator or a physical device

### Run the app

```bash
git clone https://github.com/mohamad-haidar-21/monopoly-helper.git
cd monopoly-helper/flutter_app
flutter pub get
flutter run
```

> Run all Flutter commands from the `flutter_app` folder, since that is where `pubspec.yaml` lives.

### Build an APK

```bash
flutter build apk --release
```

The APK is written to `build/app/outputs/flutter-apk/app-release.apk`.

## How it works

1. On first launch, `main()` calls `DatabaseHelper.instance.initializeCards()`, which creates the SQLite database (`monopoly_helper.db`) and seeds the Chance and Community Chest cards.
2. Each deck is a table (`chance_cards`, `chest_cards`) with the columns `id`, `text`, and `is_used`.
3. Drawing a card selects a random row where `is_used = 0` and then marks it as used.
4. When no unused cards are left, the app shows a dialog to reset the deck (all `is_used` values go back to `0`).

## Project structure

```
monopoly-helper/
└── flutter_app/
    ├── pubspec.yaml
    ├── assets/
    │   ├── rolldice.mp3              # Dice sound
    │   └── opencard.mp3              # Card-draw sound
    └── lib/
        ├── main.dart                 # App entry point, theme, database init
        ├── home_page.dart            # Chance (top) / Dice (middle) / Chest (bottom)
        ├── database/
        │   └── database_helper.dart  # SQLite setup, seed cards, draw/reset logic
        ├── services/
        │   └── audio_service.dart    # Dice and card sound effects
        ├── models/
        │   └── game_card.dart        # Card model
        └── widgets/
            ├── dice_widget.dart      # Animated dice + tap-anywhere rolling
            └── card_deck_widget.dart
```

## Customizing the cards

The default cards are defined in `insertInitialCards()` in `lib/database/database_helper.dart`. To change them:

1. Edit the `chanceCards` and `chestCards` lists.
2. Clear the app's data, or uninstall and reinstall it, because cards are only seeded when the database is empty.

## Roadmap

- [ ] Player list with money and net-worth tracking
- [ ] Property ownership and rent calculator
- [ ] Track who holds a "Get Out of Jail Free" card
- [ ] Dice roll history
- [ ] Language toggle (Arabic / English)

## License

No license has been added yet. Add a `LICENSE` file if you want others to be able to reuse the code.