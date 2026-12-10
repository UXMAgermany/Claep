# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

CLÄP basiert auf jup-app 2.8.0, Stand `83a11bcb` (main). Die Änderungshistorie von jup wird hier nicht fortgeführt; für CLÄP beginnt sie neu.

## [Unreleased]

## [0.2.2] - 2026-12-01

### Changed

- App Store: Neuer Build für überarbeitete Store-Texte und -Bilder, keine Änderungen in der App.

## [0.2.1] - 2026-11-10

### Added

- iOS: App-Icon für den Dark Mode (Lime-Wortmarke ohne Hintergrund, ab iOS 18).
- Demo-Modus: Beschreibungstext für das Event „Brettspielnachmittag“.

## [0.2.0] - 2026-10-22

### Added

- Feature-Flag `USE_FIREBASE` (per `--dart-define` oder `.env`, Standard: an). Ausgeschaltet startet die App ohne Firebase-Initialisierung; Push-Benachrichtigungen sind dann inaktiv.
- `scripts/start_devices.sh` startet iOS-Simulator und Android-Emulator und bringt die App auf einem der beiden hoch.
- Gemeindeauswahl: Beim ersten Start wählst du deine Gemeinde, danach spricht die App nur mit deren CMS. Die Liste kommt vom zentralen CMS (`TENANT_REGISTRY_URL`). „Andere Gemeinde auswählen“ in den Einstellungen und „Nicht deine Gemeinde?“ auf der Login-Seite öffnen die Auswahl; erst nach Wahl einer anderen Gemeinde und Bestätigung meldet die App ab und entfernt die lokalen Daten. Farbmodus und Hintergrund bleiben.
- Bereiche pro Gemeinde: Nicht genutzte Bereiche (News, Events, Umfragen, Shorts, Gruppen, Achievements) werden ausgeblendet und nicht geladen. Der Willkommens-Header nennt die Gemeinde beim Namen.
- Farben pro Gemeinde: Die App zeigt das Farbschema der gewählten Gemeinde, inklusive Hintergrundmuster. Die Auswahl der Gemeinde erscheint immer in den CLÄP-Farben, das CLÄP-Logo in App-Bar und Profil-Tab bleibt in jeder Gemeinde CLÄP-Blau.
- Links pro Gemeinde: Geteilte Links und QR-Codes nennen die Gemeinde. Links einer anderen Gemeinde öffnen sich nicht, die App zeigt einen Hinweis. Ohne gewählte Gemeinde bietet die App die Gemeinde aus dem Link an.
- Push pro Gemeinde: Die App abonniert nur die Mitteilungen der eigenen Gemeinde und ihrer aktiven Bereiche. Noch nicht Ende-zu-Ende getestet, weil Firebase noch eingerichtet wird.
- Demo-Modus: In der Demo-Gemeinde sieht man die App ohne Account wie ein Mitglied, aber schreibgeschützt. Eingaben zeigen „Nur in echten Gemeinden verfügbar“, ein „Demo“-Badge in der Kopfzeile kennzeichnet den Modus, die Startseite begrüßt mit „Willkommen im Demo-Modus“, Abzeichen zeigen Beispiel-Fortschritt, Umfragen Beispiel-Stimmen, unter „Alt“ eine Beispiel-Auswahl und unter „Fertig“ zwei Beispiel-Umfragen, Events Beispiel-Events unter „Gemerkt“ und „Zugesagt“, Registrieren ist ausgeblendet. Für Vorführungen öffnet 7-mal Tippen aufs Logo im Profil-Tab den Login. In den Einstellungen lädt eine Karte Verwaltung, Jugendpflege und Politik zum Kontaktformular ein.
- Neue Gemeindeauswahl mit Suche, Buchstaben-Abschnitten und Demo-Modus. Über „Gemeinde nicht dabei?“ kann man eine Gemeinde vorschlagen oder Kontakt aufnehmen; Impressum und Datenschutz sind schon vor der Auswahl erreichbar.

### Changed

- Umfragen unter „Neu“, auf der Startseite und ausgeloggt zeigen nur noch die Gesamtzahl der Stimmen, nicht mehr die Stimmen pro Antwort. Die gibt es unter „Fertig“ (nach der eigenen Stimme) und „Alt“; Wahlen weiterhin erst nach dem Ende.
- Ausgeloggte Profilseite im neuen Design: größeres Logo ohne Slogan, Deko-Formen in Lime und Blau, „Andere Gemeinde auswählen“ fest unten (im Demo-Modus gefüllt, sonst als Outline-Button). Im Demo-Modus steht „Registrieren“ ausgegraut unter dem Hinweis.
- CLÄP-Farben an die Figma-Farbpalette (M3) angeglichen: Akzentfarbe (Secondary) ist jetzt Pink statt Graublau, z. B. beim aktiven Menüeintrag, in den Filtern und beim „Neu“-Badge; Flächen, Konturen und Texte leicht angepasst.
- Outline-Buttons haben Rand und Schrift jetzt in der Primärfarbe der Gemeinde statt in Grau und keine eigene Fläche mehr (z. B. „Zurück“ in den Erstellungs-Wizards, „Antwort einreichen“ bei Umfragen, „Gruppe beitreten“).
- Erstellung (Events, News, Umfragen, Gruppen) fragt beim Abbrechen nach, wenn schon etwas eingegeben wurde, damit keine Eingaben versehentlich verloren gehen.
- Build-Konfiguration: `TENANT_REGISTRY_URL` ersetzt `STRAPI_BASE_URL`, `STRAPI_BASE_URL_MACHINE` und `STRAPI_API_TOKEN`. Lokal läuft alles über `localhost`; `scripts/start_devices.sh` leitet die CMS-Ports für den Android-Emulator weiter.
- Ortsbezug im UI gelockert: „Die Jugendapp für deine Gemeinde" statt „… für Süderbrarup", Gruppen-Hinweis ohne Ortsnamen. Unter „Adressen“ steht UXMA statt der Anlaufstellen in Süderbrarup. Die Hinweise zur Freischaltung (Registrierung, Login, Verifizierung) nennen keinen festen Ort mehr, sondern die Jugendarbeit der eigenen Gemeinde; Adresse, Telefon und Öffnungszeiten des JUZ Süderbrarup sind entfernt.
- Vote-Buttons der Umfragen tragen die CLÄP-Glyphen „JÄP" und „NÖ" (aus der Figma-Vorlage exportiert). Der gewählte Button steht jetzt im Marken-Blau `primaryFixed` statt in `primary`, seine Glyphe fest in Weiß, da `primaryFixed` in beiden Farbmodi gleich ist.
- Visuelles Branding der Assets: Platzhalter-Illustrationen (18 SVGs) hell auf `#6F94EB` / `#9EB9F2`, dunkel auf `#00174A` / `#002A77`, Icon `#E3EF78`; die Deko-Formen des Willkommens-Headers auf die Markenfarben — `star_left` Petrol `#205662`, `ring_left` Pink `#E87FF2`, `star_right` Lime `#E3EF78`. Farbwerte aus der Figma-Vorlage übernommen.
- Splash-Screen auf CLÄP umgestellt: weiße Wortmarke auf `#3C6AFF` mit dem CLÄP-Formenmuster (aus Figma), ab Android 12 nur das Logo mittig. Der wirkungslose zweite Splash-Block in `pubspec.yaml` ist entfernt; maßgeblich ist `flutter_native_splash.yaml`.
- App-Icon auf CLÄP umgestellt: Wortmarke in Lime `#E3EF78` auf `#4B6EE3`, für Android zusätzlich als Adaptive Icon. Die Notification-Akzentfarbe ist jetzt ebenfalls `#4B6EE3` (`claep_blue` statt `jup_purple`), das Benachrichtigungs-Icon zeigt die CLÄP-Wortmarke statt JUP!.
- Wortmarke ausgetauscht: `assets/banners/logo_claep.svg` ersetzt `logo_jup.svg` an allen vier Aufrufstellen. Die beiden Stellen mit fester Breite geben jetzt nur noch die Höhe vor, da die CLÄP-Marke ein anderes Seitenverhältnis hat. Die Wortmarke stammt aus der finalen Logo-Datei des Designs.
- Farbpalette auf das CLÄP-Blau umgestellt: M3-Rollen (hell und dunkel) aus dem Seed `#4B6EE3` abgeleitet, Marken-Blau als `primaryFixed`, Lime `#E3EF78` als `tertiaryContainer` („Neu!"-Badge, in beiden Modi). Weiß auf `primaryFixed` erreicht jetzt 4,53:1 statt 3,16:1.
- Hintergrundmuster als Vektor: Eine SVG (98 KB) ersetzt die 30 JPGs (14 MB). Die Farben kommen aus dem Theme (`PatternColors`), Varianten Blau, Rosa, Lime, Petrol, Grau, mit eigenen Dark-Farbpaaren. Drei Größenstufen (extra klein, klein, groß). Gespeicherte Auswahl jetzt als Schlüssel (`large_primary`) statt Asset-Pfad.
- Schriften auf das CLÄP-Branding umgestellt: Boldonse (SIL OFL, lokal gebündelt) für Display und hervorgehobene Headlines, Work Sans für alles andere. Text-Styles nach der Figma-Typoskala, jeweils mit hervorgehobener Variante. Rubik entfernt.
- Umbenennung JUP! → CLÄP: Anzeigename, Dart-Package `claep`, Bundle-/Application-ID `com.uxma.claep`, Deep-Link-Schema `claep://`, User-Feld `isCLAEPAdmin` (wie im CMS), Support-E-Mail `info-claep@uxma.com`. Noch offen: Fastlane/Signing, Firebase-Projekt.
- Avatare in den CLÄP-Farben: die 16 Motive (hell und dunkel) und der Ersatz-Avatar ohne Auswahl (`avatar_empty.svg` statt `simple_avatar.svg`) aus der neuen Design-Vorlage.

### Fixed

- iOS: Videos aufnehmen beendet die App nicht mehr; der Mikrofon-Hinweis fehlte. Der Kamera-Hinweis nennt jetzt auch Videos und das Scannen von QR-Codes.
- „Profil löschen“ funktioniert: Nach Eingabe des Passworts wird das Konto endgültig gelöscht, samt Stimmen, Zusagen und Abzeichen; Kommentare bleiben ohne Namen stehen. Vorher lehnte das CMS das Löschen ab.
- Snackbars mit Aktion (z. B. „Rückgängig“ nach einer Beitrittsanfrage) schließen wieder nach 5 Sekunden; nur bei aktivem Screenreader bleiben sie offen.
- „Event merken“ ohne Login zeigt den Login-Dialog statt eines unbehandelten Fehlers.
- Merken eines Events lädt die Listen nicht mehr neu; die Eventliste springt nicht mehr an den Anfang. Schlägt das Merken fehl, erscheint ein Hinweis.
- Shorts ohne Login erhöhen die Aufrufzahl nicht mehr nur lokal; der Zähler zählt wie bei News und Events nur eingeloggt.
- Beim Öffnen und Schließen von Event- und News-Details und Shorts scheint die vorherige Seite nicht mehr durch.
- Wischen vom linken Rand führt auf Unterseiten zurück, statt die Seitennavigation zu öffnen.
- Im Dialog „Passwort vergessen“ verdeckt die Tastatur das Eingabefeld nicht mehr.
- Fehlermeldungen beim Merken, Zusagen und bei Event-Kommentaren sind jetzt verständlich und auf Deutsch statt technisch und teils englisch. Schlägt das Merken auf der Event-Detailseite fehl, erscheint ein Hinweis.
- „Gemerkt“ zeigt alle gemerkten Events, auch noch nicht nachgeladene und vergangene; dort wirkt nur noch der Kategorie-Filter.
- „Zugesagt“ zeigt alle Events, denen du zugesagt hast, auch noch nicht nachgeladene und vergangene; dort wirkt nur der Kategorie-Filter.
- Auf der Event-Detailseite steht der Beschreibungstext jetzt auf einer Fläche wie die übrigen Infos, statt direkt auf dem Hintergrundmuster.
- Die Event-Detailseite lädt die Kommentare beim Öffnen; vorher erschienen sie erst nach Zusagen oder Kommentieren, im Demo-Modus gar nicht.

### Security

- Firebase-Konfiguration des JUP-Projekts entfernt (`values.xml`, `GoogleService-Info.plist`, `firebase_options.dart`, `firebase.json`). Android startete Firebase vorher beim App-Start mit den JUP-Daten, auch mit `USE_FIREBASE=false`, und konnte sich dort ein Push-Token holen. Firebase Messaging holt jetzt kein Token mehr von selbst. Push bleibt bis zum eigenen CLÄP-Firebase-Projekt aus.
