# Roadmap
- [x] Direktimport in Bewerbungen: Kontoanlage, Duplikate und Zugangsnachrichten mit Tests geprüft
- [ ] Direktimport auf eigenem Server testen (wartet auf Deploy und Twilio-Zugang)
- [ ] Landing Pages „nicht erreichbar“: Diagnose-Ausgabe vom Landing-Server abwarten, dann Ursache beheben
- [ ] Landing-Liste: Status „live“ prüft echten Seiteninhalt (nach Diagnose)
- [ ] Twilio live testen (SMS senden/empfangen)
- [ ] Neue Server komplett frisch aufsetzen (nach Reparatur des Altsystems)

## Portal-Umbau
- [x] Menü, Einstellungen und alte Seiten vereinfachen
- [x] Postfach: Ordner, Papierkorb, gelesen, Suche und Mehrfachaktionen
- [x] Firmen, Termine, Aufträge, Bewerber und Mitarbeiter bereinigen
- [x] WhatsApp-Verwaltung und WebID-Weiterleitung vorbereiten
- [x] Tests, Zugriffsschutz in Vorschau und Deploy-Anleitung
- [ ] Echte Admin-Sicht, Mail-/SMS-Zustellung und öffentliche WebID-Weiterleitung (wartet auf Server-Deploy und Abnahme laut docs/PORTAL-UMBAU-DEPLOY.md)
- [ ] Individuelle Firmen-Websites (gesonderte spätere Abstimmung)

## V2
- [x] KI-Antworten: Spitzenmodell, Stand der Person, Firmen-FAQ, Floskel-Verbot
- [x] Reminder-Zentrale auf /admin/bewerbungen (vier Filter, Platzhalter, Vorab-Zahlen, Versand in Paketen)
- [x] Landing-Schnittstelle: vier Felder, Direkt-Login, docs/CLAUDE-LANDING-INTEGRATION.md
- [ ] V2 auf eigenem Server abnehmen: echte KI-Antwort, Reminder-Versand (Resend/Twilio) und Direkt-Login nach Bewerbung (wartet auf Deploy und hinterlegte Schlüssel)
- [x] KI-Feinschliff: nur OpenAI (ein Modell, kein Rückfall), Ton aus den eigenen Nachrichten, Gedächtnis pro Person, Schlüssel unter Einstellungen → KI
- [x] SMS-Nummern (Anosim): /admin/sms, Zuweisung, Code sofort im Mitarbeiter-Chat
- [x] Design-Relaunch: Nr. 3 „Fintech Dashboard“ zum Testen portalweit eingestellt (Nr. 2 „Clean Minimal“ war kurz aktiv, Werte liegen in src/lib/design-directions.ts)
- [ ] Design Nr. 3 in den angemeldeten Admin- und Mitarbeiter-Seiten ansehen, endgültig entscheiden (2 oder 3) und Seite für Seite nachschärfen (wartet auf Server mit Anmeldung und Jennis Urteil)
- [x] Anleitung/Skripte für vier Server (portalmitarbeiter.com): docs/NEUINSTANZ.md, ROLE=backend/frontend, WebID auf dem Landing-Server, Backup-Vorlage
- [ ] Neues Portal auf den vier Servern tatsächlich einrichten und durchtesten (wartet auf Jenni: DNS-Einträge setzen, Skripte auf den Servern starten)
- [ ] Unbekannten Ist-Zustand aller vier Server zuerst nur auslesen und danach die fehlenden Einrichtungsschritte bestimmen (wartet auf Jennis Diagnose-Ausgaben; Projektordner auf „zweiteinstanz“ vorhanden, Server-IP und Git-Stand noch offen)
- [ ] Auf dem Server prüfen: OpenAI-Schlüssel + Modell, Anosim-Abruf alle 30 s (Cron /api/public/sms-poll-cron), Code im Chat

## Automation – lokaler Implementierungsauftrag
- [x] Vorhandenen Runner, Recording und Tabellen gegen den Gesamtauftrag abgleichen (docs/AUTOMATION-STATUS.md)
- [x] Sandbox-Datenmodell, unveränderliche Versionen, Admin-Berechtigungen und gefencete Queue vorbereiten
- [x] Integrierte Bank-/Umgebungs-/Ablaufverwaltung und dynamische Testaufträge
- [x] Sicherer Worker, gleiche Sitzung bei manueller Übernahme, Livebild, Diagnose und Abbruch
- [x] Lokale Funktions-/Sicherheitstests (src/test/automation-*)
- [ ] Testmail gegen echten Mailpit-Server prüfen (wartet auf Mailpit-Adresse)
- [ ] Aufzeichnung in den Ablaufeditor übernehmen, KI-Vorschläge, automatisches Löschen abgelaufener Bilder (wartet auf Jennis Priorisierung nach erster Abnahme)
- [ ] Produktivschema prüfen und Migration/Deployment gesondert freigeben (wartet auf Serverzugang/Freigabe)
- [ ] Offizielle Bank-Sandbox anbinden und abnehmen (wartet auf freigegebene Zieladressen und Sandbox-Dokumentation)

## it 4 tax Firmenwebsite
- [x] Website als site-26 mit zehn Seiten, kurzer Bewerbung und Kontaktanbindung übernehmen und prüfen
- [ ] Auf eigenem Server aktivieren und echte Bewerbung/Kontaktmail prüfen (wartet auf Deploy, Firma, endgültige Domain und bestätigte Absender-E-Mail/Resend-Konfiguration)

## Website-Bereinigung
- [x] Nur site-26 behalten, ungenutzte alte Theme-Bilder entfernen
- [x] Firmen-Dialog ohne Fallback-Domain-Feld/alte Aliase bestätigen und alte BCU-Beispiele ersetzen
- [x] Theme-Tests (14 Tests) und Fehlerprüfung der Bereinigung abschließen

## Neues Theme und Deploy-Quelle
- [x] premium-digital-experience als site-27 übernehmen und Theme-/Portalformular-Tests sowie Desktop-/Handyprüfung bestehen
- [x] Dauerhafte Deploy-Quelle in Skripten und Anleitungen auf github-project-integration umstellen und prüfen

- [x] Neue Deploy-Quelle auf dem Portal-Server „zweiteinstanz“ aktiviert (Stand 487024b läuft seit 17.12.)
- [x] Datenbankstand auf „zweiteinstanz“ geprüft (8 Stichproben vorhanden), alle 172 manual-migrations als eingespielt vermerkt; Vorschau-Schlüssel an api.portalmitarbeiter.com angepasst
- [ ] Anmeldung, Bewerbung und Chat auf dem Server nach Deploy im Browser abnehmen (wartet auf Jenni)
- [x] Ausstehende Datenbank-Änderungen (manual-migrations) für den neuen Stand prüfen und gesondert freigeben (wartet auf Jennis Prüf-Ausgabe)
- [ ] Lovable-Git-Verbindung zur neuen Quelle bestätigen (wartet auf Prüfung in Project settings → Git; aus dem Chat nicht umstellbar)

## Generator-Bereinigung
- [x] Veraltete Generator-Felder und WebID-Schalter entfernen, Bestandsdaten unverändert lassen
- [x] Feste Bewerbungsadresse und automatische Portal-Adresse testen und Formular prüfen
- [ ] Generator-Bereinigung beim nächsten Deploy auf dem eigenen Portal-Server ausrollen

## Einfacher Portal-Deploy
- [x] deploy.sh auf Node.js, .current, gesicherte Einstellungen und Rückkehr bei Startfehler umstellen; alte Server-Syncs entfernen
- [x] Neues Deploy-Skript einmal auf dem Portal-Server laden und ausführen
- [x] Deploy gleicht das Backend automatisch ab (Datenbank-Änderungen, Funktionen) und aktualisiert sich selbst
- [ ] Backend-Zugang einmalig auf dem Portal-Server einrichten: `bash scripts/setup-backend-access.sh root@190.97.165.82` (wartet auf Jenni)

## Checkliste und Generator
- [x] Go-Live-Checkliste: Landingpage öffnet den Generator, Firmendaten/Ansprechpartner öffnen das Firmen-Formular am passenden Abschnitt
- [x] Generator: Firma per Auswahl, verständliche Speicher-Hinweise, KI-Gespräch/Terminbuchung/SEO/Theme-Inhalte ausgeblendet
- [ ] Im angemeldeten Portal ansehen (wartet auf Deploy; Vorschau ohne Admin-Anmeldung nicht prüfbar)
- [x] Checkliste: „Logo“ und „Kernvorlagen“ entfernt, dafür „E-Mail-Absender hinterlegt“

## Bewerbung auf der Landingpage
- [x] Handynummer Pflicht (Formular it 4 tax und Bewerbungs-Annahme), Hinweis statt nacktem „Danke“, wenn keine neuen Zugangsdaten entstehen
- [x] Deploy meldet geänderte Websites an die Landing-Server
- [ ] Ursache der fehlenden Zugangsdaten bei Jennis Testbewerbung klären (wartet auf Protokoll-Ausgabe vom Portal-Server)

## Professionelle Bewerbungsbestätigung
- [x] Beide Websites: Zugangsdaten-Karte, sichtbarer Portal-Link, Kopieren und nächste Schritte einbauen und prüfen
- [ ] Erfolgsansicht auf eigenem Server ausrollen (wartet auf Jenni: Deploy)

## E-Mail-Zugang, Postfach und Bewerber-Menü
- [x] Einstellungen → E-Mail: Resend-Schlüssel, Signing Secret und Absender je Firma
- [x] Erinnerungen/Sammelmails erkennen den Firmen-Absender (Feld hieß in der Datenbank anders als erwartet)
- [x] Passwort-Mail nutzt Portal-Schlüssel und Absender der Firma
- [x] Postfach nutzt die ganze Breite und Höhe
- [x] Bewerber-Menü zeigt nur Erreichbares; „Passwort ändern“ bleibt im Pflicht-Ablauf offen
- [ ] Auf dem eigenen Server ausrollen und prüfen: Schlüssel eintragen, Absender je Firma setzen, Passwort-Mail und Erinnerung testen (wartet auf Jenni: Deploy, Resend-Domains bestätigt)
- [ ] Twilio-Zugang hinterlegen und SMS-Zustellung prüfen (wartet auf Jennis Twilio-Konto)


## Zugangsdaten-Mail über Resend
- [x] Automatische Portal-Mails (Zugangsdaten, Freischaltung, Erinnerungen) gehen über Resend mit dem Absender der Firma und erscheinen im Postfach
- [ ] Auf dem eigenen Server ausrollen und mit echter Bewerbung prüfen (wartet auf Jenni: Deploy, Absender je Firma, bestätigte Resend-Domain)
- [ ] Landingpage für dieit-jobs.com im Portal anlegen und veröffentlichen (wartet auf Jenni; DNS läuft bereits über Cloudflare)
