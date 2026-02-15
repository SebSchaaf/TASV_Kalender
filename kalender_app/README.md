# Kalender App - Flutter

Eine Cross-Platform Kalender-App für iOS und Android mit PDF- und Excel-Import.

## Features

✅ **Kalender-Anzeige** - Monatliche Kalenderansicht mit Terminen
✅ **Termine hinzufügen** - Manuelles Erstellen von Terminen
✅ **PDF-Import** - Termine aus PDF-Dateien importieren
✅ **Excel-Import** - Termine aus Excel-Dateien (.xlsx, .xls) importieren
✅ **Datenspeicherung** - Lokale Speicherung mit SQLite
✅ **Cross-Platform** - Funktioniert auf iOS und Android

## Installation & Setup

### Voraussetzungen

- [Flutter SDK](https://flutter.dev/docs/get-started/install) installiert
- Xcode (für iOS-Entwicklung)
- Android Studio (für Android-Entwicklung)

### Schritte

1. **Flutter SDK installieren:**
```bash
# Prüfen Sie, ob Flutter richtig installiert ist
flutter doctor
```

2. **Abhängigkeiten installieren:**
```bash
cd kalender_app
flutter pub get
```

3. **App ausführen:**
```bash
# iOS
flutter run -d iphone

# Android
flutter run -d android

# Web (experimentell)
flutter run -d chrome
```

## Projektstruktur

```
kalender_app/
├── lib/
│   ├── main.dart                 # App-Einstiegspunkt
│   ├── models/
│   │   └── event.dart           # Event-Modell
│   ├── providers/
│   │   └── event_provider.dart  # State Management
│   ├── screens/
│   │   ├── calendar_screen.dart     # Hauptkalender
│   │   ├── add_event_screen.dart    # Neuer Termin
│   │   └── event_detail_screen.dart # Termin Details
│   └── services/
│       ├── database_service.dart    # SQLite Datenbank
│       └── file_import_service.dart # PDF/Excel Import
├── test/                        # Tests
├── pubspec.yaml                 # Dependencies
└── README.md

```

## Verwendung

### Termin manuell hinzufügen

1. Tippen Sie auf das **+** Icon in der AppBar
2. Geben Sie Titel und Beschreibung ein
3. Wählen Sie Datum und Uhrzeit
4. Speichern Sie

### PDF/Excel importieren

1. Tippen Sie auf das **Datei-Upload** Icon
2. Wählen Sie eine PDF- oder Excel-Datei
3. Termine werden automatisch erkannt und hinzugefügt

#### Excel-Format (empfohlen):

| Datum | Uhrzeit | Titel | Beschreibung |
|-------|---------|-------|-------------|
| 25.12.2025 | 10:00 | Weihnachten | Feiertag |
| 01.01.2026 | 09:00 | Neujahrstag | Feiertag |

Supported Datumsformate:
- `DD.MM.YYYY` (z.B. 25.12.2025)
- `YYYY-MM-DD` (z.B. 2025-12-25)

## Dependencies

| Package | Zweck |
|---------|-------|
| `table_calendar` | Kalender-Widget |
| `provider` | State Management |
| `excel` | Excel-Datei-Lesefunktion |
| `pdfx` | PDF-Rendering |
| `file_picker` | Dateiauswahl |
| `sqflite` | Lokale Datenbank |
| `intl` | Internationalisierung |

## Entwicklung

### Weitere Features (Optional)

- [ ] Erinnerungen/Benachrichtigungen
- [ ] Suchfunktion
- [ ] Export zu Kalender-App
- [ ] Wiederkehrende Ereignisse
- [ ] Cloud-Synchronisation

### Fehlerbehandlung

Falls Sie Probleme beim Import haben:

1. **PDF-Import** - Prüfen Sie, ob die Datei OCR-Text enthält
2. **Excel-Import** - Verwenden Sie das emp fohlene Format
3. **Datenbankfehler** - Löschen Sie App-Cache und versuchen Sie erneut

## Lizenz

MIT
