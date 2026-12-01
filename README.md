# TAWSILA | توصيلة

**خريطة العراق أقرب إلك، والطريق أوضح.**

TAWSILA is a Flutter-based Iraqi navigation app starter. This first milestone delivers the Arabic-first app shell, an OpenStreetMap-powered interactive map, current-location support, map controls, and a road-reporting interface.

## Current milestone
- Arabic RTL interface and dark visual theme
- Interactive OpenStreetMap map
- GPS location button with runtime permission handling
- Map zoom controls and recentering
- Road report categories (traffic, accident, checkpoint, road closure, roadworks, hazard)
- Bottom navigation for map, nearby places, saved places, and profile

## Important
This is the initial app foundation, not a complete Waze replacement yet. Turn-by-turn routing, live traffic intelligence, user accounts, report synchronization, offline maps, and verified road alerts need subsequent implementation and suitable services/backend. Map tiles require an internet connection.

## Run locally
```bash
flutter pub get
flutter run
```

## Build Android APK
```bash
flutter build apk --release
```

## Map data
Map tiles are provided by OpenStreetMap contributors. Follow the tile provider's usage policy before production-scale deployment. See https://www.openstreetmap.org/copyright.

## Project
GitHub: https://github.com/hamoudy20iq/TAWSILA
