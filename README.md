# 🦖 Dino Helper

**by X4rinia und Dino** · *Schlichter Jäger-Buff-Tracker für WoW Forever*

**Dino Helper** ist ein leichtgewichtiges, rahmenloses HUD direkt neben deinem Charakter für **WoW Forever** (`Interface: 16001`) – mit dicken, gut lesbaren Countdown-Zahlen für deine beschworenen Falken, eigenen Buffs, Begleiter-Effekte, Stiche am aktuellen Ziel sowie einem optionalen Unterwasser-Atem-Timer.

![Dino Helper Screenshot](screenshot.jpg)

---

## ⚠️ Hinweis: Nur für Jäger (Hunter)

> Dieses Addon ist **ausschließlich für die Klasse Jäger (`HUNTER`)** entwickelt.  
> Auf allen anderen Klassen bleibt **Dino Helper** komplett inaktiv (kein Fenster, kein Minimap-Button, keine registrierten Events).

> **Hinweis zur Eiskältefalle:** Die Überwachung der **Eiskältefalle** ist aktuell noch in Arbeit und funktioniert noch nicht.

---

## 📦 Installation über WoWUp

1. Öffne **WoWUp** → **Addons holen** → **Von URL installieren**.
2. Füge folgende URL ein:
   ```text
   https://github.com/x4rinia/Dino_Helper
   ```
3. Klicke auf **Installieren**.

---

## ✨ Was macht Dino Helper?

- **Beschworene Falken & Jäger-Buffs (Hellblau):** Verfolgt beschworene Falken (max. 2 gleichzeitig, inklusive Kampf-Fallback), eigene Buffs (*Schnellfeuer*, *Abschreckung*) und Begleiter-Effekte (*Tier heilen*, *Zorn des Wildtiers*).
- **Stiche am aktuellen Ziel (Orange):** Verfolgt eigene Stiche (*Schlangenbiss*, *Vipernbiss*, *Skorpidstich*, *Stich des Flügeldrachen*) strikt nur am aktuellen, lebendigen Ziel – Effekte von Gruppen- oder Schlachtzugsmitgliedern werden ignoriert.
- **Bis zu 8 Einträge & 1-Klick-Auswahl:** Alles zusammen max. **8** überwachte Effekte; über die **Jäger-Liste**, **Gerade aktiv** oder eigene Namen / Zauber-IDs einfach im Menü hinzufügbar.
- **Klare Anzeige ohne Rahmen:** Schlichter Text mit dicken Countdown-Zahlen (ohne `sek`), optionalen Zauber-Icons und automatischem Ausblenden, sobald nichts aktiv und das Fenster gesperrt ist.
- **Atem-Timer (Unterwasser):** Zeigt beim Tauchen automatisch die herunterzählende Restzeit dick geschrieben rechts neben Blizzards Atem-Leiste an (im Menü ein-/ausschaltbar; ab `15` orange, ab `5` rot).
- **Rote Aspekt-Warnung (optional):** Zeigt per Haken im Menü mittig über dem Charakter **„Kein Aspekt aktiv!“** in Rot an (ausgeblendet bei Tod, Reittier oder Flug).
- **Rote Kampf-Meldung (optional):** Zeigt per Haken im Menü (*„Meldung: Kampf“*) während des Kampfes **„Kampf“** in Rot leicht pulsierend direkt über deinem Charakterfenster an und blendet es nach Kampfende sofort wieder aus.
- **Testmodus & Einstellungen:** Schriftgröße (`10`–`36`), Intensität / Transparenz (`10%`–`100%`), Icons an/aus, Fenster sperren/verschieben, Testmodus (`/dh test`) mit echten Zauber-Icons und ein frei verschiebbarer Minimap-Button.

---

## 🎮 Bedienung & Chat-Befehle

- **Minimap-Button:** Linksklick öffnet das Einstellungsmenü, Rechtsklick sperrt/entsperrt das Tracker-Fenster, Ziehen verschiebt den Button.
- **`/dh`** oder **`/dinohelper`** – Einstellungsmenü öffnen/schließen
- **`/dh lock`** – Tracker-Fenster sperren oder zum Verschieben entsperren
- **`/dh test`** – Testmodus ein-/ausschalten
- **`/dh reset`** – Position neben dem Charakter zurücksetzen
- **`/dh add <Name>`** – Effekt direkt zur Überwachung hinzufügen
