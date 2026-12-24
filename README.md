# Public Transit App

A Flutter prototype for a public transport card. Hold the card to your phone to read it over NFC, see its profile and history, and load a new pass.

This is a prototype: the server is simulated in `lib/services/mock_api_service.dart`, and nothing is paid or written to the card.

## Run

You need Flutter with Dart 3.8 or newer, and a phone with NFC.

```bash
flutter pub get
flutter run
```

## Structure

| Path | Role |
|---|---|
| `lib/screens` | Home, NFC scan, profile and passes |
| `lib/models` | The passes you can buy |
| `lib/services` | Simulated server |
| `lib/theme` | Colours and text styles |
