# Android Emulator Setup - Projektplaner SEA2

## 🎯 Übersicht
Diese Anleitung zeigt, wie Sie das Flutter-Frontend im Android Emulator starten und mit dem Spring Boot Backend kommunizieren lassen.

## ✅ Voraussetzungen

### 1. Android Studio & Emulator
- Android Studio installiert
- Android Emulator eingerichtet (API Level 30+ empfohlen)
- Flutter SDK installiert und konfiguriert

### 2. Backend läuft
```bash
# Im Backend-Verzeichnis
cd projektplaner_sea2/backend
./gradlew bootRun
```
Das Backend muss auf `localhost:8080` laufen.

## 🚀 App im Emulator starten

### Schritt 1: Emulator starten
1. Android Studio öffnen
2. AVD Manager öffnen (Tools → AVD Manager)
3. Emulator starten (Play-Button)

### Schritt 2: Flutter App starten
```bash
# Im Frontend-Verzeichnis
cd projektplaner_sea2/frontend

# Dependencies installieren (falls noch nicht geschehen)
flutter pub get

# App im Emulator starten
flutter run
```

### Schritt 3: Plattform auswählen
Wenn mehrere Geräte verfügbar sind, wählen Sie den Android Emulator:
```
Multiple devices found:
[1]: Chrome (web-javascript)
[2]: Android SDK built for x86 (mobile)
Please choose one (or "q" to quit): 2
```

## 🔧 Automatische Konfiguration

### API-URLs
Die App verwendet automatisch die richtigen URLs:
- **Web (Chrome)**: `http://localhost:8080`
- **Android Emulator**: `http://10.0.2.2:8080`

### Responsive Design
Das Layout passt sich automatisch an:
- **Mobile**: Optimiert für kleine Bildschirme
- **Tablet**: Mittlere Bildschirmgrößen
- **Desktop**: Große Bildschirme

## 📱 Testen der App

### 1. Login testen
- App öffnet sich auf dem Login-Screen
- Verwenden Sie bestehende Testdaten oder registrieren Sie sich

### 2. API-Kommunikation prüfen
- Schauen Sie in die Debug-Konsole für API-Aufrufe
- Erwartete Ausgabe:
```
=== API Configuration ===
Platform: Mobile
Base URL: http://10.0.2.2:8080
Auth URL: http://10.0.2.2:8080/api/auth
...
```

### 3. Responsive Design testen
- Emulator-Größe ändern
- Rotation testen (Portrait/Landscape)
- Verschiedene Bildschirmgrößen simulieren

## 🐛 Troubleshooting

### Problem: "Connection refused"
**Lösung**: Backend läuft nicht
```bash
# Backend starten
cd projektplaner_sea2/backend
./gradlew bootRun
```

### Problem: "Network error"
**Lösung**: Emulator-Netzwerk prüfen
- Emulator neu starten
- Internet-Verbindung prüfen
- Firewall-Einstellungen kontrollieren

### Problem: "Cleartext traffic not permitted"
**Lösung**: Berechtigungen prüfen
- `android:usesCleartextTraffic="true"` in AndroidManifest.xml
- Network Security Config korrekt eingerichtet

### Problem: App startet nicht
**Lösung**: Flutter-Cache leeren
```bash
flutter clean
flutter pub get
flutter run
```

## 📊 Debug-Informationen

### API-Konfiguration anzeigen
Die App gibt beim Start automatisch Debug-Informationen aus:
```
=== API Configuration ===
Platform: Mobile
Base URL: http://10.0.2.2:8080
Auth URL: http://10.0.2.2:8080/api/auth
Habit URL: http://10.0.2.2:8080/api/habits
Project URL: http://10.0.2.2:8080/api/projects
Task URL: http://10.0.2.2:8080/api/tasks
Member URL: http://10.0.2.2:8080/api/members
========================

=== Responsive Configuration ===
Screen Size: mobile
Screen Width: 411.42857142857144
Screen Height: 683.4285714285714
Padding: 16.0
Grid Columns: 1
Container Width: 390.8571428571429
===============================
```

## 🎉 Erfolg!
Wenn alles funktioniert:
- ✅ App startet im Emulator
- ✅ Login/Register funktioniert
- ✅ API-Aufrufe gehen an `10.0.2.2:8080`
- ✅ Layout passt sich an Bildschirmgröße an
- ✅ Keine Code-Änderungen nötig

## 📝 Hinweise
- Das Backend bleibt unverändert auf `localhost:8080`
- Alle API-Aufrufe verwenden automatisch die richtige URL
- Responsive Design funktioniert automatisch
- Keine manuellen URL-Anpassungen nötig 