# 🦖 Dino Jaeger Helper

**by X4rinia und Dino** · *Schlichter Jäger-Buff-Tracker für WoW Forever*

**Dino Jaeger Helper** ist ein leichtgewichtiges, rahmenloses HUD direkt neben deinem Charakter für **WoW Forever** (`Interface: 16001`) – mit dicken, gut lesbaren Countdown-Zahlen für deine beschworenen Falken, eigenen Buffs, Begleiter-Effekte, Ziel-Debuffs/Stiche über **alle Jäger-Spezialisierungen** hinweg sowie einem optionalen Unterwasser-Atem-Timer.

![Dino Jaeger Helper Screenshot](screenshot_v166.jpg)

---

## ⚠️ Hinweis: Nur für Jäger (Hunter)

> Dieses Addon ist **ausschließlich für die Klasse Jäger (`HUNTER`)** entwickelt.  
> Auf allen anderen Klassen bleibt **Dino Jaeger Helper** komplett inaktiv (kein Fenster, kein Minimap-Button, keine registrierten Events).

---

## 📦 Installation über WoWUp

1. Öffne **WoWUp** → **Addons holen** → **Von URL installieren**.
2. Füge folgende URL ein:
   ```text
   https://github.com/x4rinia/Dino_Jaeger_Helper
   ```
3. Klicke auf **Installieren**.

---

## ✨ Was macht Dino Jaeger Helper?

- **Bis zu 10 Einträge per 1-Klick-Auswahl:** Insgesamt bis zu **10** überwachte Effekte gleichzeitig; über die kuratierte **Jäger-Liste** im Menü mit Specc-Filter (*Alle*, *Basis*, *Tierherrschaft*, *Treffsicherheit*, *Überleben*) direkt anklickbar (nur zuverlässig trackbare Fähigkeiten – ohne Fallen oder freie Eingaben).
- **Tierherrschaft (BM):**
  - *Falke beschwören* (max. 2 gleichzeitig, inklusive Kampf-Fallback), *Tödliche Aspekte* (erkennt *Schnellschüsse* / *Schnelle Schläge*), *Zorn des Wildtiers*, *Raserei*, *Einschüchterung* (Betäubung am Ziel).
- **Treffsicherheit (MM):**
  - *Heckenschützenschuss* (Reichweiten-Buff), *Schneller Tod*, *Rasche Erholung*, *Streuschuss* (am Ziel).
- **Überleben (SV):**
  - *Abschreckung*, *Streichertritt* (Tempo-Buff), *Beute aufspüren* (Mungobiss-Proc), *Aufschlitzende Schläge* (Mungobiss-Blutung am Ziel), *Gegenangriff* (Festhalten am Ziel), *Einfangen* (Fallen-Festhalten am Ziel), *Stich des Flügeldrachen*.
- **Basis / Alle Speccs:**
  - *Schnellfeuer*, *Wutgeheul* (Wolf-Buff), Begleiter-Effekte (*Tier heilen*, *Spurt / Sturzflug*, *Panzerschild*) sowie Ziel-Effekte (*Mal des Jägers*, *Schlangenbiss*, *Vipernbiss*, *Skorpidstich*, *Erschütternder Schuss*, *Zurechtstutzen*, *Eiskältefalle*, *Wildtier ängstigen*).
- **Klare Farbtrennung (Hellblau / Orange / Gelb):**
  - **Hellblau:** Eigene Buffs, Falken und Begleiter-Effekte.
  - **Orange:** Stiche, Blutungen, Markierung und Verlangsamungen am aktuellen, lebendigen Ziel.
  - **Gelb:** Alles, was den Gegner **außer Gefecht** setzt (*Eiskältefalle*, *Einschüchterung*, *Streuschuss*, *Stich des Flügeldrachen*, *Wildtier ängstigen*, *Gegenangriff*, *Einfangen*).
  - Ziel-Timer starten erst, wenn der Effekt wirklich am Ziel landet (kein Fehl-Timer bei *Immun*, *Widerstanden*, *Verfehlt* oder beim bloßen Ablegen einer Falle); Effekte anderer Spieler werden strikt ignoriert.
- **Klare Anzeige mit optionalem dunklem Rahmen:** Kräftige dunkle Umrandung um Buchstaben, Countdown-Zahlen (ohne `sek`), Zauber-Icons sowie HUD-Meldungen (*„Kein Aspekt aktiv!“*, *„Kampf“*, Atem-Timer) für beste Lesbarkeit auf jedem Untergrund – per 1-Klick-Option (*„Dunkler Rahmen (Text, Zahlen & Icons)“*) gemeinsam ein- oder ausblendbar, mit automatischem Ausblenden des Trackers, sobald nichts aktiv und das Fenster gesperrt ist.
- **Atem-Timer (Unterwasser):** Zeigt beim Tauchen automatisch die herunterzählende Restzeit dick geschrieben rechts neben Blizzards Atem-Leiste an (im Menü ein-/ausschaltbar; ab `15` orange, ab `5` rot).
- **Rote Aspekt-Warnung (optional):** Zeigt per Haken im Menü mittig über dem Charakter **„Kein Aspekt aktiv!“** in Rot an (ausgeblendet bei Tod, Reittier oder Flug).
- **Rote Kampf-Meldung (optional):** Zeigt per Haken im Menü (*„Meldung: Kampf“*) während des Kampfes **„Kampf“** in Rot leicht pulsierend direkt über deinem Charakterfenster an und blendet es nach Kampfende sofort wieder aus.
- **Testmodus & Einstellungen:** Schriftgröße (`10`–`36`), Intensität / Transparenz (`10%`–`100%`), Icons an/aus, Fenster sperren/verschieben, Testmodus (`/djh test`) mit echten Zauber-Icons und ein frei verschiebbarer Minimap-Button.

---

## 🎮 Bedienung & Chat-Befehle

- **Minimap-Button:** Linksklick öffnet das Einstellungsmenü, Rechtsklick sperrt/entsperrt das Tracker-Fenster, Ziehen verschiebt den Button.
- **`/djh`** oder **`/dinojaegerhelper`** *(kurz auch `/dh`)* – Einstellungsmenü öffnen/schließen
- **`/djh lock`** – Tracker-Fenster sperren oder zum Verschieben entsperren
- **`/djh test`** – Testmodus ein-/ausschalten
- **`/djh reset`** – Position neben dem Charakter zurücksetzen
