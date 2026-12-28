# BERGUNGSRECHT – Karriere, Akt 1 (Konzept)

[Aktuelle Roadmap ab 4.2](#56-roadmap-ab-42) · [Frühere Planung und Balanceziele](#49-roadmap-ab-3121)

Stand: 08.12.2026 · Ergänzt KONZEPT.md · **Umgesetzt in Version 0.7.0** (Abschnitt 14: was davon abweicht und welche Zahlen gelten)

---

## 1. Ziel und Umfang

- Die Karriere ist der Spielmodus mit Geschichte. Sie ersetzt im Hauptmenü den ausgegrauten Punkt „Karriere“.
- Dieses Konzept beschreibt **Akt 1**: einen Prolog, einen festen ersten Kampf, einen Pfad mit **8 Reihen** und einen Boss. Spieldauer etwa 45 bis 60 Minuten.
- Der Spieler startet mit einem Commando COM-2D (**seit 0.9.0 mit einem Phoenix Hawk PXH-1, 45 t**, siehe Abschnitt 19; die Abschnitte 2–3 beschreiben noch den ursprünglichen Entwurf). **Er darf geborgene Mechs steuern** und **Bergungsgut mitnehmen** (Abschnitt 6).
- Schaden, Munition und Verletzungen bleiben zwischen den Gefechten bestehen.
- **Game Over:** Der aktive Mech wird zerstört, der Pilot stirbt, oder der Spieler kann eine Schuldenrate nicht zahlen (Abschnitt 7).
- Meta-Fortschritt (Landungsschiff, KONZEPT.md Abschnitt 8) kommt später.

**Abweichungen von KONZEPT.md:**
- Abschnitt 2 sagt „keine Handlung“. Die Karriere bekommt eine kurze Geschichte.
- Abschnitt 2 sagt „die Spielfigur hat ihren Mech verloren“. In der Karriere kommt der Spieler erst durch die Geschichte zu einem Mech.
- Die Sonderaktionen (KONZEPT.md 6.0b) werden hier zu **Aktionskarten** mit Vor- und Nachteil (Abschnitt 8).

---

## 2. Prolog: Wie der Spieler zu seinem Mech kommt

**Ort und Zeit:** 3025, Hesper IV, eine Agrarwelt an der Grenze zur Peripherie. Die Welt ist arm, hat einen kleinen Raumhafen und große Getreidesilos.

**Ausgangslage:** Der Spieler ist Techniker im „Voss-Wachdienst“, einer Ein-Mech-Truppe, die den Raumhafen bewacht. Ihr einziger MechKrieger ist **Mara Voss**, Ausbilderin und Ziehmutter des Spielers. Ihr Mech ist ein alter Commando COM-2D, den der Spieler seit Jahren wartet.

**Der Zwischenfall:**
1. Die Piratenbande **Aschekrähen** überfällt den Raumhafen, um die Silos zu plündern.
2. Mara stellt sich zwei Piratenmechs entgegen und schaltet einen aus. Ein Treffer in die Kanzel tötet sie. Der Commando bleibt beschädigt, aber einsatzfähig, auf dem Vorfeld stehen.
3. Der beschädigte UrbanMech der Piraten schießt auf die Silos, in denen sich die Familien der Hafenarbeiter verstecken.
4. Der Spieler zieht Mara aus dem Cockpit, setzt ihren Neurohelm auf und steigt ein.

**Der Name des Spiels:** Nach dem Gefecht will die Hafenverwaltung den Commando verkaufen, um Maras Schulden zu begleichen. Nach dem Bergungsrecht gehört ein im Kampf geborgener Mech aber dem, der ihn birgt. Der Spieler behält den Commando, übernimmt aber Maras Schulden bei der Hafenbank.

**Ziel von Akt 1:** die Raten zahlen und die Basis der Aschekrähen finden. Ihr Anführer, **Kapitän Ruk**, ist geflohen.

**Darstellung:** 4 bis 5 Textbildschirme mit je einem Standbild (Mech-Silhouetten wie im Spiel). Der Prolog lässt sich überspringen.

---

## 3. Der feste erste Kampf: Commando gegen beschädigten UrbanMech

Der erste Kampf ist immer gleich und dient als Einführung.

| | Spieler | Gegner |
|---|---|---|
| Mech | Commando COM-2D, 25 t, 6/9/– | UrbanMech UM-R60, 30 t, 2/3/2 |
| Bewaffnung | ML (linker Arm), KSR-4 (rechter Arm), KSR-6 (Mitteltorso) | AK/10 (rechter Arm), KL (linker Arm) |
| Zustand | Kopfpanzerung weg (Treffer, der Mara tötete), sonst intakt | rechtes Bein ohne Panzerung, nur noch 2 Schuss AK/10, Pilot 2/6 verletzt |
| Pilot | Grün (Schütze 5, Steuern 6) | Grün |

- **Karte:** fest gebaut, nicht zufällig. Raumhafen mit Silos, wenig Wald.
- **Einführung im Kampf:** kurze Hinweise beim ersten Mal für Bewegung, Feuerbogen, Zielwert, Hitze, Torsodrehung und die erste Aktionskarte.
- **Lehre des Kampfes:** Der UrbanMech ist langsam, aber seine AK/10 ist gefährlich, und der Kopf des Commandos ist offen. Wer schnell in die Flanke läuft, gewinnt.
- **Sieg:** Der UrbanMech fällt oder sein Pilot steigt aus. Danach die erste Bergung (der UrbanMech selbst ist der Lohn, wenn Mitteltorso und Reaktor heil sind) und der erste Pfad-Bildschirm.

---

## 4. Ablauf von Akt 1: der Pfad

Nach dem ersten Kampf entscheidet der Spieler selbst, welchen Kontrakt er als Nächstes annimmt. Der Pfad ist eine Karte von unten nach oben, wie in Deckbuilding-Roguelites.

```
Reihe 8             [♛ Boss: Kapitän Ruk]          ← Rate 2 fällig danach
                     /        |        \
Reihe 7      [🔧 Werkstatt] [$ Schwarzmarkt]
                 |    \      /    |
Reihe 6        [⚔]   [☠]       [!]
                | \   /  \      /
Reihe 5        [?]  [⚔]    [⚔]
                 \  /  \    /
Reihe 4          [☠]   [🔧]   [⚔]                   ← Rate 1 fällig danach
                 /  \   |   /
Reihe 3        [⚔]   [!]   [?]
                 \   / \   /
Reihe 2          [⚔]    [!]
                    \   /
Reihe 1       [⚔ Start: UrbanMech]  (immer gleich)
```

### 4.1 Aufbau

- **8 Reihen.** Reihe 1 ist der feste Start, Reihe 8 der Boss.
- **Reihen 2 bis 6:** je 2 bis 3 Stationen. Jede Station ist mit 1 oder 2 Stationen der nächsten Reihe verbunden. Wege kreuzen sich nicht.
- **Reihe 7:** immer Rast vor dem Boss, wahlweise Werkstatt oder Schwarzmarkt.
- **Zufällig erzeugt.** Nur Reihe 1 ist fest.
- Der Spieler sieht den ganzen Pfad von Anfang an, auch die Art jeder Station. Bei Zufallsbegegnungen bleibt der Inhalt verborgen.
- **Jede Station ist eine Begegnung**, auch Ereignis, Werkstatt und Markt. Die Schuldenrate ist nach jeder 4. Begegnung fällig, in Akt 1 also nach Reihe 4 und nach dem Boss.

### 4.2 Stationen

| Zeichen | Station | Inhalt |
|---|---|---|
| ⚔ | **Kontrakt** | Kampf gegen 1 bis 2 Gegner bis zur Vernichtung. Bringt C-Bills und Bergung. |
| ☠ | **Elite-Kontrakt** | Härterer Kampf: Veteranen oder ein schwererer Mech. Mehr C-Bills, mehr Bergung, danach Wahl einer neuen Aktionskarte. |
| ! | **Ereignis** | Textsituation mit 2 bis 3 Entscheidungen, manche riskant. |
| ? | **Zufallsbegegnung** | Unbekannt bis zum Betreten: Ereignis (50 %), Kampf aus dem Hinterhalt (30 %), fahrender Händler (20 %). |
| 🔧 | **Werkstatt** | Reparieren, Pilot ausruhen (−1 Verletzung), Aktionskarte entfernen. Umbau vorgesehen, aber gesperrt (Abschnitt 9). |
| $ | **Schwarzmarkt** | Munition, Ersatzteile und Aktionskarten kaufen, Bergungsgut verkaufen. |
| ♛ | **Boss** | Kapitän Ruk und seine Leibwache. |

### 4.3 Kontrakte sind Kampfkontrakte

- Vorerst gibt es **nur Kampfkontrakte**.
- **Normale und Elite-Kontrakte:** Ziel ist die **Vernichtung** aller Gegner (zerstört, Pilot tot oder ausgestiegen).
- **Boss:** Es reicht, **den Boss auszuschalten**. Die Leibwache flieht danach. Wer sie trotzdem vorher zerstört, bekommt ihre Bergung dazu.
- Der Kontrakt nennt vorab den **Bergungsanteil**: wie viele Teile der Spieler nach dem Kampf behalten darf (Abschnitt 6).

### 4.4 Verteilungsregeln

- **Reihen 2 und 3:** nur Kontrakte, Ereignisse und Zufallsbegegnungen.
- **Ab Reihe 4:** Elite-Kontrakte und Werkstätten möglich.
- Keine zwei Elite-Kontrakte direkt hintereinander auf demselben Weg.
- Jeder Weg hat mindestens 3 Kämpfe (Start nicht mitgezählt) und höchstens eine Werkstatt vor Reihe 7.
- In Reihe 4 (vor Rate 1) gibt es auf jedem Weg mindestens eine Station, die Geld bringt (Kontrakt, Elite oder Markt mit Verkauf).
- Jeder Pfad enthält das Ereignis **Maras Grab** in einer der Reihen 2 bis 6 (8.4).
- Grobe Anteile in den Reihen 2 bis 6: Kontrakt 45 %, Ereignis 20 %, Zufallsbegegnung 15 %, Elite 10 %, Werkstatt oder Markt 10 %.

### 4.5 Gegner in Akt 1

Nur Piraten und Banditen, leichte Mechs, damit ein einzelner leichter Mech eine Chance hat.

| Reihe | Gegner (Beispiele) | Piloten |
|---|---|---|
| 2–3 | 1 leichter Mech: Heuschrecke, Wespe, Stinger | Grün |
| 4–6 | 1 bis 2 leichte Mechs, auch Jenner oder Commando | Grün bis Regulär |
| Elite | Jenner mit Veteran, oder 2 Leichte mit Regulär, oder ein Mittelgewicht mit Schaden | Regulär bis Veteran |
| Boss | Kapitän Ruk im **Phoenix Hawk PXH-1** (45 t, 6/9/6), dazu eine Heuschrecke | Ruk: Veteran |

Gegner sind oft vorbeschädigt (Piraten pflegen ihre Mechs schlecht). Das gleicht den Gewichtsnachteil aus und passt zur Knappheit im Setting.

---

## 5. Der Pfad-Bildschirm

Zwischen den Gefechten erscheint immer der Pfad-Bildschirm. Hochformat, wie das Gefecht.

```
┌──────────────────────────────────────┐
│ AKT 1 · Hesper IV        ₡ 42.000    │
│ Schulden ₡ 300.000 · Rate ₡ 40.000   │
│ fällig in 2 Begegnungen  [Sondertilg.]│
│ Commando ▣▣▣▢ · Pilot 1/6            │
│ [Hangar] [Lager 6/10 t] [Deck 8]     │
│ [Umbau 🔒]                           │
├──────────────────────────────────────┤
│              ♛                       │
│          🔧       $                  │
│        ⚔     ☠       !               │  ← scrollbar,
│          ?     ⚔     ⚔               │    eigene Position
│        ☠     🔧     ⚔                │    blinkt, erreichbare
│       (⚔)  ( ! )                     │    Stationen leuchten
│           ●  ← du bist hier          │
├──────────────────────────────────────┤
│ KONTRAKT: Konvoi-Räuber stellen       │
│ Auftraggeber: Bauerngenossenschaft    │
│ Gegner: Wespe WSP-1A (Grün),          │
│         beschädigt                    │
│ Gelände: Hügel, lichter Wald          │
│ Belohnung: ₡ 35.000 · Bergung: 2 Teile│
│ Risiko: ●●○○○                         │
│ [ Kontrakt annehmen ]                 │
└──────────────────────────────────────┘
```

### 5.1 Kontrakte ansehen („Hover“)

Auf dem Handy gibt es kein Hover. Deshalb:
- **Antippen** einer Station zeigt ihre Beschreibung unten im Vorschaufeld. Das geht mit jeder sichtbaren Station, auch mit weiter entfernten, damit der Spieler seinen Weg planen kann.
- **„Annehmen“** im Vorschaufeld wählt die Station. Das geht nur mit Stationen, die von der aktuellen Position aus erreichbar sind.
- **Am Desktop** zeigt Mauszeiger-über-Station dieselbe Vorschau, ein Klick wählt.

### 5.2 Was die Vorschau zeigt

| Station | Angezeigt |
|---|---|
| Kontrakt / Elite | Titel, Auftraggeber, Gegner (Mech, Pilotenstufe, ob beschädigt), Gelände, Belohnung, Bergungsanteil, Risiko (1–5 Punkte), Besonderheit (z. B. „Gegner flieht bei Verlusten“) |
| Ereignis | Titel und ein Satz Andeutung, z. B. „Rauch über dem Nachbarhof“ |
| Zufallsbegegnung | nur „Unbekannt“ |
| Werkstatt / Markt | was es dort gibt und ungefähre Preise |
| Boss | Kapitän Ruk, sein Mech, seine Leibwache und seine Boss-Karten (8.6) |

Ist nach einer Station eine Rate fällig, steht das in der Vorschau: „Danach Rate fällig: ₡ 40.000“.

### 5.3 Kopfzeile und Knöpfe

- C-Bills, Schulden, nächste Rate mit Countdown in Begegnungen, Knopf **Sondertilgung**.
- Zustand des aktiven Mechs (Zonenschema wie im Gefecht, antippbar für Details), Pilotenverletzungen.
- **Hangar:** geborgene Mechs ansehen und den aktiven Mech wählen (Abschnitt 6.3).
- **Lager:** Bergungsgut ansehen.
- **Deck:** alle Aktionskarten ansehen.
- **Umbau:** sichtbar, aber gesperrt (Abschnitt 9).

---

## 6. Bergung

### 6.1 Was geborgen werden kann

Nach einem gewonnenen Kampf gilt KONZEPT.md 6.12:
- **Intakte Komponenten:** Waffen, Wärmetauscher, Sprungdüsen.
- **Munition:** volle oder angebrochene Munitionsfächer.
- **Ersatzteile:** aus beschädigten Komponenten und zerstörten Zonen.
- **Ganzer Mech:** nur wenn Mitteltorso und Reaktor intakt sind. Ein zerstörter Kopf lässt sich ersetzen.

Der **Bergungsanteil** des Kontrakts legt fest, wie viele Teile der Spieler aus der Liste wählen darf. Normal 2, Elite 3, Boss 4. Ein ganzer Mech zählt als 2 Teile. Ersatzteile gibt es immer zusätzlich.

### 6.2 Mitnehmen: Lager und Tieflader

- **Lager:** 10 t für Komponenten und Munition, Gewicht nach Brettspiel (ML 1 t, KSR-6 3 t, PPK 7 t, 1 Fach Munition 1 t). Ersatzteile zählen nicht.
- **Tieflader:** Platz für **einen** zusätzlichen Mech neben dem aktiven. Ein zweiter Platz lässt sich später kaufen oder über ein Ereignis gewinnen.
- Was nicht passt, muss verkauft oder zurückgelassen werden.

### 6.3 Was man mit Bergungsgut macht

| Bergungsgut | Verwendung |
|---|---|
| Munition | Füllt sofort passende Fächer des aktiven Mechs auf, sonst ins Lager |
| Ersatzteile | Machen Reparaturen in der Werkstatt billiger |
| Komponenten | Am Schwarzmarkt verkaufen. Einbauen erst mit freigeschaltetem Umbau |
| Ganzer Mech | Im Hangar. Vor jedem Kontrakt wählbar als aktiver Mech. Kommt beschädigt an und kann in der Werkstatt repariert werden. Am Schwarzmarkt verkaufbar, bringt viel Geld für die Raten. |

Der Pilot steuert immer genau einen Mech. Wer den Mech wechselt, nimmt sein Deck mit. Karten, die Ausrüstung brauchen (z. B. Sprungdüsen), wirken nur, wenn der aktive Mech sie hat (8.1).

---

## 7. Schulden

Die Schulden machen Druck. Die Zahlen sind Platzhalter, bis Proberunden zeigen, was ein Kontrakt im Schnitt einbringt und eine Reparatur kostet.

| | Wert (Vorschlag) |
|---|---|
| Startschuld | ₡ 300.000 |
| Fällig | nach jeder 4. Begegnung (Akt 1: nach Reihe 4 und nach dem Boss) |
| Rate | Zinsen 5 % der Restschuld + Tilgung ₡ 25.000 |
| Erste Rate | ₡ 15.000 + ₡ 25.000 = **₡ 40.000** |
| Sondertilgung | jederzeit auf dem Pfad-Bildschirm, beliebiger Betrag, senkt die Restschuld und damit die Zinsen |
| Zahlungsunfähig | **Game Over: Pleite.** Die Bank pfändet den Commando. |

- Die Rate wird automatisch nach der 4. Begegnung abgebucht, nach der Abrechnung des Kampfes, also nach Belohnung und Bergung.
- Zahlungsunfähig heißt: Die C-Bills reichen nicht für die Rate. Bergungsgut zählt nicht. **Verkaufen geht nur am Schwarzmarkt**, einen Notverkauf vor der Rate gibt es nicht. Wer knapp ist, muss seinen Weg über einen Schwarzmarkt planen.
- Der Pfad-Bildschirm warnt deutlich, wenn die C-Bills nicht für die nächste Rate reichen.

---

## 8. Aktionskarten

Aus den Sonderaktionen werden Aktionskarten. Jede Karte bringt einen **Vorteil** und hat einen **Nachteil** als Preis. Weitere Kosten gibt es nicht. Die Werte folgen dem W20-System: Ein Punkt ist 5 %, die üblichen Stufen sind ±3 und ±6.

### 8.1 Grundregeln

- Das Deck startet mit **8 Karten** (8.2) und der Belastungskarte **Erinnerung an Mara** aus dem Prolog (8.4), also 9 Karten.
- **Zu Beginn jeder Runde**, nach der Initiative, zieht der Spieler **2 Karten**.
- Er darf **nur eine davon spielen** (vorerst; später vielleicht mehr), in der Phase, die auf der Karte steht. Reaktionskarten bleiben dafür bis zum Rundenende auf der Hand.
- Am Rundenende kommen ungespielte Karten auf den Ablagestapel. Ist der Nachziehstapel leer, wird der Ablagestapel gemischt.
- **Verbraucht:** Diese Karten sind nach dem Ausspielen bis zum Ende des Kampfes weg. Nach dem Kampf kommen sie zurück ins Deck.
- **Ausrüstung:** Manche Karten brauchen Ausrüstung (Sprungdüsen, Raketenwerfer, Energiewaffe, Hand). Fehlt sie am aktiven Mech oder ist sie zerstört, ist die gezogene Karte wirkungslos.
- Die KI spielt keine Karten, außer Bossen (8.6).

Bei 8 Karten und 2 Zügen pro Runde kommt jede Karte etwa alle 4 Runden. Ein Kampf dauert 6 bis 15 Runden, jede Karte erscheint also 2- bis 3-mal.

### 8.2 Startdeck (8 Karten)

| Karte | Anzahl | Phase | Vorteil | Nachteil |
|---|---|---|---|---|
| **Ruhige Hand** | 2 | Waffen | Alle eigenen Zielwerte −3 | Höchstens 2 Waffen feuern in dieser Runde |
| **Vollgas** | 1 | Bewegung | Laufen +2 MP | +3 Hitze |
| **Haken schlagen** | 1 | Bewegung | Bewegungszuschlag gegen dich +3 | Eigene Zielwerte +3 in dieser Runde |
| **Kühlmittel fluten** | 1 | Hitze | −6 Hitze | Verbraucht |
| **Abfangen** | 1 | Reaktion (Pilotenprobe) | Eine Pilotenprobe −6 | Kein Nahkampf in dieser Runde |
| **Zweiter Blick** | 1 | Reaktion (eigener Wurf) | Einen eigenen W20-Wurf wiederholen, der zweite zählt | Verbraucht |
| **Zielerfassung** | 1 | Waffen | Ein Schuss: Trefferzone zweimal würfeln, du wählst | Dieser Schuss +3 |

Das Startdeck ist vielseitig und schwach. Es hilft bei Treffern, Bewegung, Hitze und Stürzen, ohne eine Richtung vorzugeben.

### 8.3 Belohnungskarten

Neue Karten gibt es nach Elite-Kontrakten und dem Boss (Wahl 1 aus 3, Verzicht erlaubt), aus manchen Ereignissen und am Schwarzmarkt. Sie sind stärker als das Startdeck und haben einen größeren Nachteil.

**Feuer**

| Karte | Phase | Vorteil | Nachteil |
|---|---|---|---|
| **Alpha-Schlag** | Waffen | Alle Zielwerte −3, alle Waffen dürfen feuern | Waffenhitze dieser Runde × 1,5 |
| **Raketenkorridor** (Raketenwerfer) | Waffen | Clusterwurf +5 für alle Werfer | Jeder Werfer verbraucht 2 Schuss |
| **Überladung** (Energiewaffe) | Waffen | Eine Energiewaffe +50 % Schaden (ML 8, PPK 15) | Doppelte Hitze dieser Waffe; bei natürlicher 1 ist die Waffe zerstört |
| **Kopfschuss** | Waffen | Ein Schuss auf ein liegendes, abgeschaltetes oder bewegungsunfähiges Ziel trifft bei Treffer den Kopf | Dieser Schuss +6 |
| **Sensoren fokussieren** | Waffen | Ein Schuss ignoriert Wald-Zuschläge | Alle anderen Schüsse +3 |
| **Munition schonen** (Munitionswaffe) | Waffen | Ein Schuss verbraucht keine Munition | Dieser Schuss +3 |

**Bewegung**

| Karte | Phase | Vorteil | Nachteil |
|---|---|---|---|
| **Düsen überlasten** (Sprungdüsen) | Bewegung | Springen +2 MP | Nach dem Sprung W20: bei 1–5 fällt eine Sprungdüse aus |
| **Stellung halten** | Bewegung (Stehen) | Eigene Zielwerte −3 zusätzlich | Gegner −3 gegen dich |
| **Lagebild** | Initiative | Du entscheidest, ob dein Team zuerst oder zuletzt zieht | In der nächsten Runde ziehst du nur 1 Karte |
| **Funk abhören** | Waffen, vor dem Erklären | Alle Gegner erklären zuerst, du siehst ihre Ziele | Verbraucht |

**Nahkampf**

| Karte | Phase | Vorteil | Nachteil |
|---|---|---|---|
| **Rammbock** | Nahkampf | Faustschlag oder Tritt +50 % Schaden | Eigenes Glied (Arm oder Bein) nimmt 3 Schaden |
| **Schulterwurf** (Hand) | Nahkampf | Stoßen −3, das Ziel stürzt bei Treffer automatisch | Du machst danach selbst eine Pilotenprobe |

**Technik und Pilot**

| Karte | Phase | Vorteil | Nachteil |
|---|---|---|---|
| **Notreparatur** | Endphase | Eine Zone bekommt 5 Panzerung zurück (höchstens bis zum Ausgangswert) | Nächste Runde kein Laufen und kein Springen |
| **Munition abwerfen** | jederzeit | Ein Munitionsfach leeren: es kann nicht mehr explodieren | Die Munition ist weg |
| **Reaktor-Neustart** | Hitze | Neustart nach Abschaltung gelingt automatisch | +5 Hitze in der nächsten Hitzephase |
| **Adrenalin** | Reaktion (Bewusstsein) | Bewusstseinswurf gelingt automatisch | Nach dem Kampf +1 Verletzung |

### 8.4 Belastungskarten (nur Nachteil)

Belastungskarten kommen von außen ins Deck: durch Schäden, billige Lösungen in Ereignissen, Billigreparaturen oder Schwarzmarkt-Ramsch. Sie belegen einen der zwei Kartenplätze. Manche lösen beim Ziehen sofort etwas aus.

| Karte | Woher | Beim Ziehen | Wie wird man sie los |
|---|---|---|---|
| **Wackliges Gyroskop** | Gyroskop-Treffer | Laufen oder Springen braucht in dieser Runde eine Pilotenprobe | Gyroskop reparieren |
| **Billig geflickt** | Billigreparatur in Werkstatt oder Ereignis | Eine zufällige Zone verliert 3 Panzerung | Ordentlich reparieren |
| **Klemmende Zufuhr** | Ramsch-Munition vom Schwarzmarkt | Eine zufällige Munitionswaffe feuert in dieser Runde nicht | Werkstatt (kostet) |
| **Albtraum** | 3 oder mehr Pilotenverletzungen | Alle Proben +3 in dieser Runde | Werkstatt: Pilot ausruhen bis unter 3 Verletzungen |
| **Gläubiger im Nacken** | Rate nur knapp bezahlt (weniger als ₡ 5.000 übrig) | Keine Wirkung, blockiert aber den Platz | Sondertilgung von mindestens ₡ 20.000 |
| **Erinnerung an Mara** | Prolog, liegt von Anfang an im Deck | Keine Wirkung, blockiert den Platz | Ein Ereignis in Akt 1 kann sie in die starke Karte **Maras Lektion** verwandeln (alle eigenen Zielwerte −3, ohne Nachteil) |

„Erinnerung an Mara“ macht den Verlust aus dem Prolog im Spiel spürbar: Sie verstopft anfangs die Hand. Das Ereignis „Maras Grab“ (Abschnitt 10) verwandelt sie in **Maras Lektion**. Damit Akt 1 diese Chance sicher bietet, gibt es „Maras Grab“ in jedem Pfad als Ereignis in den Reihen 2 bis 6 (siehe 4.4). Wer einen anderen Weg wählt, behält die Belastungskarte.

### 8.5 Deck verändern

| Wo | Was |
|---|---|
| Elite-Kontrakt, Boss | 1 aus 3 Belohnungskarten wählen oder verzichten |
| Ereignis | Karte gewinnen, Belastungskarte bekommen oder loswerden |
| Schwarzmarkt | 1 bis 2 Karten zum Kauf |
| Werkstatt | Eine Karte entfernen (₡ 10.000, Platzhalter) |

Ein schlankes Deck bringt die besten Karten öfter auf die Hand. Darin liegt der Deckbuilding-Reiz.

### 8.6 Boss-Karten

Bosse haben 2 bis 3 feste Karten, die der Spieler vorab in der Vorschau sieht (KONZEPT.md, Grundprinzip 4: „Gegner zeigen an, was sie vorhaben“). Kapitän Ruk:
- **Feiger Hund:** Hat er seit der letzten Runde Schaden genommen, weicht er aus: Bewegungszuschlag gegen ihn +3 in dieser Runde, und er hält mehr Abstand.
- **Scharfschütze** (ersetzt „Aschekrähen-Funk“): Ruks erste Salve im Kampf, alle seine Zielwerte −3. Gefangene Piraten verraten, dass er diesen Vorteil nicht mehr hat (Ereignis „Verletzter Pirat“): dann fehlt die Karte.

### 8.7 Darstellung im Gefecht

Die zwei Handkarten liegen über dem Hauptknopf. Antippen zeigt die Karte groß mit Vorteil und Nachteil. Spielbare Karten leuchten in der passenden Phase. Ausgespielte Karten erscheinen im Protokoll und im Zielwert-Bericht als eigene Zeile, z. B. „Ruhige Hand −3“.

---

## 9. Werkstatt und Umbau

- Die **Werkstatt-Station** hat drei Reiter: **Reparieren**, **Karten**, **Umbau**.
- **Umbau** ist im Pfad-Bildschirm und in der Werkstatt sichtbar, aber gesperrt mit dem Hinweis „kommt später“, wie die Karriere im Hauptmenü.
- Später kommen dort hinein: geborgene Komponenten einbauen, Panzerung umverteilen, Waffen tauschen. Grenzen sind Tonnage und Kritplätze nach Brettspielregeln.

---

## 10. Ereignisse (Beispiele)

| Ereignis | Entscheidungen |
|---|---|
| **Verletzter Pirat** im Graben neben seinem Wrack | Gefangen nehmen (Ruk verliert die Boss-Karte „Scharfschütze“) · Laufen lassen · Wrack ausschlachten (Ersatzteile) |
| **Schmuggler** bietet Munition | Kaufen (teuer) · Ramsch kaufen (billig, dazu „Klemmende Zufuhr“) · Ablehnen |
| **Flüchtlingskonvoi** bittet um Schutz | Begleiten (Kampf aus dem Hinterhalt möglich, danach eine Belohnungskarte) · Wegschicken |
| **Altes Wrack** aus dem Ersten Nachfolgekrieg | Durchsuchen (Glückssache: Komponente, Ersatzteile oder Sprengfalle) · Liegen lassen |
| **Bankbote** der Hafenbank | Rate stunden (eine Rate später, aber Zinsen +2 %) · Ablehnen |
| **Maras Grab** am Rand des Raumhafens | Innehalten (verwandelt „Erinnerung an Mara“ in „Maras Lektion“) · Weiterfahren |

---

## 11. Der Boss: Kapitän Ruk

- Ruk fliegt einen **Phoenix Hawk PXH-1**. Er ist schneller als der Commando und kann springen. Dazu kommt eine Heuschrecke als Leibwache.
- **Absicht:** Ruk kämpft auf Distanz mit seinem Großen Laser und springt weg, wenn er Schaden nimmt (Boss-Karte „Feiger Hund“).
- **Sieg:** Ruk ist ausgeschaltet, die Heuschrecke flieht. Beim Phoenix Hawk winkt eine saubere Bergung, also ein zweiter Mech für Akt 2. Danach ist Rate 2 fällig.
- **Niederlage:** Game Over. Bildschirm mit dem, was erreicht wurde.

---

## 12. Was technisch dazukommt

- **Neue Mechs:** Commando COM-2D, UrbanMech UM-R60, Stinger STG-3R und Phoenix Hawk PXH-1. Das wären genau die 4 Mechs für die nächste Version. Daten aus Flechs Sheets.
- **Neue Waffen:** AK/10 (UrbanMech), Großer Laser (Phoenix Hawk).
- **Gefechte mit Vorgaben:** vorbeschädigte Mechs, feste Pilotenstufen, feste Karte für den ersten Kampf, Siegbedingung „Boss ausgeschaltet“.
- **Mech-Zustand zwischen Gefechten** übernehmen statt jedes Mal neu zu erzeugen.
- **Aktionskarten** im Gefecht: Deck, Hand, Ablage, Zuschläge als eigene Zeile in der Zielwert-Rechnung.
- **Pfad-Generator** nach den Regeln aus 4.4 und der Pfad-Bildschirm.
- **Bergung, Lager, Hangar, Schulden.**
- **Ereignisse** als Daten (Text, Entscheidungen, Folgen).
- **Speicherstand** nach jeder Station, damit eine Karriere auf dem Handy unterbrochen werden kann.

---

## 13. Entschieden und offen

**Entschieden (08.12.2026):**
- 8 Reihen für Akt 1.
- Der Spieler darf geborgene Mechs steuern und Bergungsgut mitnehmen.
- Umbau in der Oberfläche vorsehen, aber gesperrt.
- Aktionskarten: Startdeck 8 Karten, pro Runde 2 ziehen, nur 1 spielen.
- „Erinnerung an Mara“ liegt als zusätzliche Belastungskarte im Startdeck.
- Bergungsgut lässt sich nur am Schwarzmarkt verkaufen, kein Notverkauf vor der Rate.
- Startschuld ₡ 300.000.
- „Maras Lektion“: alle eigenen Zielwerte −3, ohne Nachteil.
- Nur Kampfkontrakte. Boss: Boss ausschalten reicht. Sonst Vernichtung.
- Schulden: Rate (Zinsen und Tilgung) nach jeder 4. Begegnung, Sondertilgung frei, Zahlungsunfähigkeit ist Game Over.

**Offen:**
1. Zahlen: Zinssatz, Belohnungen, Reparatur- und Munitionspreise, Verkaufswerte (erste Werte in Version 0.7.0, nach Proberunden anpassen).

---

## 14. Umsetzung in Version 0.7.0

**Zahlen (erste Werte, nach Proberunden anpassen):**

| | Wert |
|---|---|
| Startgeld | ₡ 20.000 |
| Kontrakt | ₡ 30.000 bis 45.000 (spätere Reihen mehr), Bergung 2 |
| Elite | ₡ 60.000 bis 80.000, Bergung 3, danach Kartenwahl |
| Boss | ₡ 100.000, Bergung 4, danach Kartenwahl |
| Hinterhalt (Zufallsbegegnung) | ₡ 15.000, Bergung 2 |
| Reparatur in der Werkstatt | Panzerung ₡ 500 je Punkt, Struktur ₡ 1.200 je Punkt, Komponenten nach Teil (ML ₡ 4.000, Gyroskop ₡ 15.000, Reaktor ₡ 30.000 …) |
| Billig flicken | 40 % des Panzerungspreises, dazu „Billig geflickt“ |
| Ersatzteile | je ₡ 2.500 Rabatt auf Reparaturen, am Schwarzmarkt 3 für ₡ 6.000 |
| Pilot ausruhen | ₡ 5.000 je Verletzung |
| Karte entfernen | ₡ 10.000 (Klemmende Zufuhr ₡ 8.000) |
| Munition | ₡ 3.000 je Fach, Ramsch ₡ 1.000 je Fach mit „Klemmende Zufuhr“ |
| Aktionskarte kaufen | Schwarzmarkt ₡ 15.000, fahrender Händler ₡ 12.000 |
| Verkauf | Komponenten etwa 10 % des Brettspielpreises (ML ₡ 5.000, AK/10 ₡ 18.000), Mech: Tonnen × ₡ 4.000 × Zustand |

**Ergänzungen gegenüber dem Konzept:**
- **Feldreparatur:** Auf dem Pfad-Bildschirm lässt sich jederzeit die Panzerung des aktiven Mechs reparieren, zum doppelten Werkstattpreis. Struktur und Komponenten gibt es nur in der Werkstatt. Grund: Ohne jede Reparatur zwischen den Stationen war der Schaden aus 3 Kämpfen in Folge nicht zu überleben.
- **Pilotenerfahrung:** Der Pilot startet grün (Schütze 5, Steuern 6). Nach dem ersten Sieg wird er Schütze 4, nach dem dritten Steuern 5.
- **Ruk ist vorbeschädigt** (etwa ein Viertel seiner Panzerung fehlt, Maras Treffer aus dem Prolog), seine Heuschrecke ist grün. In Simulationen gewinnt ein KI-gesteuerter Commando gegen ihn kaum, ein geborgener Hunchback etwa zwei von drei Kämpfen: Ein besserer geborgener Mech ist der eigentliche Weg zum Boss.
- **Wann Karten spielbar sind:** Bewegungskarten, bevor die Einheit zieht; Waffenkarten, bevor sie erklärt; Nahkampfkarten, bevor sie ihren Nahkampf erklärt; „jederzeit“-Karten in jeder Phase. Man muss nicht am Zug sein. Einzelschuss-Karten (Zielerfassung, Überladung, Kopfschuss, Sensoren fokussieren, Munition schonen) wirken auf die stärkste passende Waffe. Reaktionskarten (Abfangen, Zweiter Blick, Adrenalin) werden vorbereitet und wirken beim nächsten passenden Wurf dieser Runde.
- **Lagebild:** Müsste dein Team zuerst ziehen, zieht es zuletzt (statt freier Wahl).
- **Bergung:** Gleiche Teile eines Gegners erscheinen nur einmal in der Liste. Zerstörte und beschädigte Teile werden zur Hälfte zu Ersatzteilen.
- **Speicherstand** nach jeder Station und nach jedem Kampf. Wird das Spiel in einem Kampf beendet, beginnt der Kampf beim Fortsetzen neu.
- **Nicht umgesetzt:** Einführungshinweise im ersten Kampf gibt es nur als ein Textfenster zu Beginn; zweiter Tieflader-Platz; Desktop-Hover zeigt die Vorschau, aber keine eigene Hover-Hervorhebung außer einem Ring.

## 15. Umsetzung in Version 0.8.0

**Reparatur nach Zonen.** In der Werkstatt und unterwegs (Feldreparatur) öffnet „Nach Zonen reparieren …“ das Zonenschema des Mechs. Man tippt eine Zone an und wählt einzeln, was gemacht wird:

| Eintrag | Werkstatt | Unterwegs |
|---|---|---|
| Panzerung (Front und Heck der Zone) | ja | ja, doppelter Preis |
| Struktur | ja | nur mit Strukturteilen, doppelte Arbeit |
| Zerstörte Zone neu aufbauen (Struktur) | ja, danach erscheinen Panzerung und Bauteile der Zone | nein |
| Bauteil ersetzen oder instand setzen | ja, Ersatzteile senken den Preis um je ₡ 2.500 | nein |

Dazu gibt es „Alles reparieren“ und „Alle Panzerung“. Die Sammelpreise rechnen die Reparaturen der Reihe nach durch: Schrott und Ersatzteile zählen nur einmal, und bei einer zerstörten Zone sind Neuaufbau, Panzerung und Bauteile eingerechnet. „Billig flicken“ bleibt wie in 0.7.

**Schrott.** Panzerungsschrott und Strukturteile ersetzen den Materialpreis, man zahlt nur die Arbeit:

| | Panzerung | Struktur |
|---|---|---|
| Preis je Punkt ohne Schrott | ₡ 500 | ₡ 1.200 |
| Arbeit je Punkt mit Schrott | ₡ 100 | ₡ 300 |
| Punkte je Tonne im Lager (10 t) | 16 | 10 |
| Bergung aus einem besiegten Mech | 50 % der übrigen Panzerung | 40 % der übrigen Struktur |
| Schwarzmarkt: kaufen | 16 Punkte für ₡ 5.000 | 10 Punkte für ₡ 8.000 |
| Schwarzmarkt: verkaufen | ₡ 150 je Punkt | ₡ 300 je Punkt |

Ein Schrottposten kostet in der Bergungsliste 1 Bergungspunkt und belegt Lagerplatz. Was nicht ins Lager passt, verfällt. Der Panzerungsschrott ist im Speicherstand schon nach Panzerungsart getrennt (derzeit nur Standard). So lassen sich später weitere Panzerungsarten einbauen.

**Piloten und Erfahrung.** Die Pilotenübersicht (Kopfzeile „Pilot“ und Werkstatt) zeigt jeden Piloten mit Mech, Verletzungen, besiegten Mechs, XP und den beiden Fertigkeiten. Sie ist für mehrere Piloten ausgelegt; in Akt 1 gibt es einen. Die automatische Beförderung aus 0.7 entfällt.

- 1 XP je ausgeschaltetem Gegner (nur bei gewonnenem Kampf). +1 XP aus Ereignissen: den verwundeten Piraten ausfragen, dem Konvoi Begleitschutz geben.
- Kosten der n-ten Verbesserung: **Schütze** n·(n+1)/2 XP, also 1, 3, 6, 10. **Steuern** n·(n−1)/2 + 1 XP, also 1, 2, 4, 7. Start: Schütze 5, Steuern 6. Bestwert: 1.
- Speicherstände aus 0.7 werden übernommen: Der Pilot erhält die Werte, die er in 0.7 durch die automatische Beförderung hatte.

**Teamnamen.** Statt Blau und Rot heißt es gegen die KI „Lanze“ (L1, L2 …) und „Gegner“ (G1, G2 …). Spielen zwei Spieler oder zwei KIs, heißen die Teams „Lanze A“ und „Lanze B“.

**Neue Mechs:** Panther PNT-9R, Centurion CN9-A, Rifleman RFL-3N, Awesome AWS-8Q. Der Centurion steht in der Gegnerliste der mittleren Kontrakte, der Panther ist ein möglicher Elite-Veteran.

## 16. Fail-safes in Version 0.8.1

Anlass: Ein Gefecht hing fest. Der UrbanMech lag mit bewusstlosem Piloten, der eigene Mech hatte ein Bein verloren und konnte nicht aufstehen.

- **Besiegt** ist ein Mech auch, wenn sein Pilot 3 Endphasen in Folge bewusstlos bleibt oder er beide Beine verloren hat (Kopf zerstört galt schon vorher). In der Bergung zählt er wie jeder ausgeschaltete Mech; ein Mech ohne Beine ist im Hangar „nicht einsatzbereit“, bis die Beine neu aufgebaut sind.
- **Aufstehen mit einem Bein:** Reichen die Bewegungspunkte nicht für das Aufstehen (2 BP), kann der Mech mit allen Bewegungspunkten aufstehen und bleibt im Feld. Pilotenprobe mit +15 für das zerstörte Bein; die natürliche 20 gelingt immer. Stehend hat er 1 BP: eine Seite drehen oder ein Feld gehen.
- **Stillstand:** Ändert sich 5 Runden lang nichts (Stellungen, Panzerung, Struktur, Bauteile, Munition, Pilot, Liegen, Abschalten), wird das Gefecht abgebrochen. Gegen die KI zählt das als Niederlage, in der Karriere also Game Over. Zwei Spieler oder zwei KIs: unentschieden.
- **Game-Over-Texte** nennen den Grund: Stillstand, beide Beine verloren, Pilot zu lange bewusstlos.

## 17. Version 0.8.2

- **Rückzug:** Knopf „Rückzug“ unten im Gefecht, mit Bestätigung. In der Karriere: keine Belohnung, keine Bergung, Mech und Pilot behalten ihren Schaden, die Begegnung zählt für die nächste Rate, kein Game Over. Gegen Kapitän Ruk gibt es keinen Rückzug. Im Scharmützel zählt der Rückzug als Niederlage.
- **Kampfunfähig = besiegt:** keine Fernwaffe mit Munition (oder Sensoren zerstört) und kein Nahkampf mehr möglich (kein Arm mit Schulter, kein Tritt wegen Bein- oder Hüftschaden, oder liegend ohne Aufstehen). Solch ein Mech ist im Hangar „nicht einsatzbereit“.
- **Bericht seitenweise:** eine Seite je Mech in Aktivierungsreihenfolge (Bewegungsreihenfolge nach Initiative), darin die Phasen wie bisher; zuletzt eine Seite mit dem neuen Zug. Knöpfe: Zurück, Schließen, Weiter.
- **Oberer Rand** um 36 Pixel größer (Kameraloch); auf dem Telefon mindestens so groß wie die sichere Zone des Displays.

## 18. Featurepaket Version 1.0.0 (umgesetzt in 1.0.0, siehe 21)

**Stand 0.9.0:** Punkt 1 (Teilreparaturen) und Punkt 2 (Lager 30 t, ausbaubar) sind in 0.9.0 umgesetzt (Abschnitt 19). Für 1.0.0 bleiben Umbau und Umgebungseinflüsse.

Aufgenommen am 08.12.2026. Der Umbau macht daraus ein **Major-Release (1.0.0)**. Dazu kommen wie in jeder neuen Version 4 neue Mechvarianten (Innere Sphäre bis 3025).

1. **Teilreparaturen:** Panzerung und Struktur lassen sich auch in kleinen Mengen reparieren, also 1 oder 2 Punkte statt nur die ganze Zone. Bisher repariert ein Eintrag in der Zonenreparatur immer alles Fehlende einer Zone (Abschnitt 15). Zu klären: Bedienung (Knöpfe +1, +2, alles oder ein Regler) und ob Front und Heck getrennt gewählt werden.
2. **Lager:** Startgröße **30 t** (bisher 10 t, `Career.STORAGE_TONS`), und das Lager lässt sich erweitern. Zu klären: wie (kaufen in der Werkstatt oder am Schwarzmarkt, Preis je Stufe, Obergrenze) und ob 30 t die Schrottpreise und Bergungsmengen aus Abschnitt 15 verschieben.
3. **Umbau** (bisher sichtbar, aber gesperrt, Abschnitt 9): Bestimmte Dinge am Mech lassen sich nach Brettspielregeln ändern, zum Beispiel geborgene Komponenten einbauen, Waffen tauschen, Panzerung umverteilen und Wärmetauscher ergänzen. Grenzen: Tonnage, Kritplätze je Zone, höchste Panzerung je Zone (doppelte Struktur, Kopf 9), Munition in passenden Zonen. Zu klären: was genau erlaubt ist (Reaktor, Gyroskop und Bewegung bleiben vermutlich fest), Kosten und Dauer sowie ob Umbau nur in der Werkstatt-Station geht.
4. **Umgebungseinflüsse der Karte:** Jede Karte hat eine Umgebung mit Regelfolgen, zum Beispiel:
   - Wüste: mehr Hitze bzw. weniger Kühlung
   - Eiswüste: Kälte, also bessere Kühlung, dafür rutschiger Boden (Pilotenproben)
   - Regen: Zuschläge auf Treffer und Sicht
   - Sumpf: Bewegungskosten und Gefahr steckenzubleiben
   - weitere Umgebungen, etwa Nacht, Sturm oder Vulkan

   Grundlage: die Tabelle in KONZEPT.md 7.2 und, wo vorhanden, die Regeln aus dem Regel-PDF bzw. Tactical Operations, auf W20 umgerechnet (etwa dreifache Zuschläge). Zu klären: ob die Umgebung je Station zufällig ist oder je Region bzw. Akt feststeht, und ob sie auf der Pfadvorschau angezeigt wird.


## 19. Version 0.9.0

Umgesetzt am 08.12.2026, Grundlage: Fehlerliste zu 0.8.2 und Wünsche danach. Die APK ist noch nicht gebaut.

**Regeln und Kampf**
- **Pilotenwerte als W20-Punkte:** Grün 6/6 ist der Startwert, Regulär 3/3, Veteran 0/0, Elite −3/−3. Der Schütze steht jetzt sichtbar im Zielwert („Schütze 6“), die Gegner nutzen dieselbe Skala (KONZEPT 6.0).
- **Aufstieg:** Eine Stufe Schütze kostet so viele XP, wie es die wievielte Stufe ist (1, 2, 3 …), Steuern eine weniger (mindestens 1). Untergrenze −3. **2 XP je besiegtem Mech.**
- **Nahkampf:** Ein liegendes Ziel auf gleicher Höhe kann nur getreten werden. Liegt es eine Stufe höher, trifft der Faustschlag mit der normalen Schlagtabelle; steht es dort, gilt die Tritttabelle. Nicht mögliche Angriffe gegen Nachbarn stehen mit Grund in der Nahkampfauswahl. Faustschläge nach vorn waren schon möglich (Armbogen = vorn + eigene Seite).
- **Einheitenliste** neben der Karte mit kleinem Zonenschema je Mech, auch für die Gegner.

**Herkunft**
- **Startmech ist ein 45-t-Mech, der Phoenix Hawk PXH-1** (Wunsch des Spielers, ersetzt den Commando; im Prototyp der einzige 45-t-Mech), für jede Herkunft gleich (`Career.START_MECH`).
- Zu Beginn wählst du, wer du warst: Maras Techniker (+3 Ersatzteile), Spross eines verarmten Adelshauses (+₡10.000), Agro-Mech-Fahrer von den Feldern (+16 Panzerungsschrott), Deserteur der Planetenmiliz (2 XP). Die Herkunft ändert die Geschichte im Prolog.
- Dann die Ausbildung bei Mara: Ruhig zielen (Schütze 5), Die Maschine fühlen (Steuern 5) oder Selbst schrauben (+3 Ersatzteile, +10 Strukturteile).
- Der Startmech hat wie bisher keine Kopfpanzerung.

**Bergung und Belohnung**
- **Bergungsrecht je Kontrakt:** Kontrakte erlauben 1–4 Teile, Elite 2–5. Jedes Teil mehr kostet ₡6.000 Belohnung, jedes weniger bringt ₡6.000 (bezogen auf 2 bzw. 3 Teile). Die Pfadvorschau zeigt beides.
- **Munition als Vorrat je Typ:** alle LSR teilen sich einen Typ, alle KSR einen, Autokanonen je Kaliber (AK/5, AK/10, AK/20), MG einen. Geborgene Munition geht in den Vorrat (Raketen bzw. Schuss), eine Tonne kostet ₡3.000 (MG ₡1.500). Nachladen ist kostenlos, auch unterwegs, je Fach oder alles auf einmal.
- **Lager 30 t**, ausbaubar in 3 Stufen zu je 10 t (₡15.000, ₡25.000, ₡40.000), höchstens 60 t. Munition zählt mit.

**Reparatur**
- **Teilreparatur:** Panzerung und Struktur auch +1 oder +2 Punkte.
- **Aufträge unterwegs:** Eine zerstörte Zone (zum Beispiel ein abgetrennter Arm) lässt sich auch in der Feldreparatur neu aufbauen, wenn genug Strukturteile da sind. Das dauert **2 Begegnungen**. Ein Bauteil braucht 1 Begegnung und ein passendes Teil aus dem Lager oder Ersatzteile; der Arbeitslohn ist ein Viertel des Werkstattpreises. Bezahlt wird beim Erteilen, fertig ist der Auftrag nach dem Ende der jeweiligen Begegnung. Das geht für jeden Mech im Hangar, also auch für geborgene.
- Reaktor, Gyroskop, Cockpit, Sensoren und Lebenserhaltung gehen nur in der Werkstatt. Eine Werkstatt-Station erledigt alle laufenden Aufträge sofort.
- Die Sammelreparatur lässt Aufträge aus.

**Neue Mechs:** Spider SDR-5V, Wolverine WVR-6R, Thunderbolt TDR-5S, BattleMaster BLR-1G (21 Mechs). Spider und Wolverine kommen auch als Gegner vor.

**Speicherstand v3:** Munitionsvorrat, Lagergröße, Aufträge und Herkunft. Stände aus 0.8 werden übernommen (Pilotenwerte umgerechnet, Munitionsfächer im Lager werden zum Vorrat).


## 20. Entwicklungsplan (Stand 09.12.2026; umgesetzt bis 1.0.0, siehe 21)

Anlass: In mehreren Spielen mit 0.9.0 ist der Spieler nie bis zum Boss gekommen. Auch in den KI-Probekarrieren gewinnt keine Karriere den Bosskampf. Aufgenommen sind die 6 Vorschläge vom 09.12.2026 und die offenen Punkte aus Bugs.md.

### 20.1 Vorschläge vom 09.12.2026 mit Einschätzung

1. **Zuschläge mit Faktor 2 statt 3, Pilotenwerte für den Start besser.**
   - Ein Brettspiel-Zuschlag von +1 ist im W20 bisher +3, künftig +2:
     - Reichweite 0/4/8
     - eigene Bewegung Gehen +2, Laufen +4, Springen +6
     - Zielbewegung +2 je Stufe
     - Wald +2 je Punkt
   - Umrechnung der Pilotenwerte: W20-Punkte = 2 × Brettspielwert − 5. Damit bleibt ein Brettspiel-Zielwert 7 bei etwa 60 %.
   - Neue Skala: Grün 5/7, Regulär 3/5, Veteran 1/3, Elite −1/1.
   - **Spielerstart 4/5:** Schütze zwischen Grün und Regulär, Steuern wie Regulär. So ist der Spieler zu Beginn etwas besser als grüne Gegner. Ein Aufstieg senkt den Wert weiterhin um 1, also um eine halbe Brettspielstufe.

   Trefferchancen (Brettspiel mit Schütze 4 / heute mit Schütze 6 und Faktor 3 / Vorschlag mit Schütze 4 und Faktor 2):

   | Lage | Brettspiel | heute | Vorschlag |
   |---|---|---|---|
   | kurz, stehend, Ziel 3–4 Felder bewegt | 83 % | 60 % | 75 % |
   | mittel, stehend, Ziel 3–4 Felder | 58 % | 30 % | 55 % |
   | mittel, gegangen, Ziel 5–6 Felder | 28 % | 5 % | 35 % |
   | weit, gegangen, Ziel 5–6 Felder | 8 % | 5 % | 15 % |

   Einschätzung: Das ist sinnvoll. Heute hängen viele normale Schüsse bei „nur die natürliche 20“, das macht Kämpfe lang und zufällig. Der Vorschlag liegt in der Mitte nah am Brettspiel und ist an den Rändern etwas gnädiger. Er gilt für beide Seiten. Dem Spieler hilft vor allem, dass er etwas besser startet als grüne Gegner.

2. **Zweiter Pilot nach dem Introkampf.**
   - Vorschlag: Der UrbanMech aus dem ersten Kampf wird automatisch geborgen. Das passt zum Bergungsrecht aus der Geschichte.
   - Sein Pirat ergibt sich und fährt fortan für dich, als zweiter Pilot mit schwächeren Werten.
   - Ab dann sind Karrierekämpfe Lanzenkämpfe mit 2 Mechs. Die Gegner werden nach der Stärke der eigenen Lanze erzeugt.
   - Jeder Pilot hat eigene Erfahrung, Verletzungen und Aufstiege.
   - Einschätzung: Das ist der größte Hebel gegen die Schwierigkeit, und er nutzt die Mehrmech-Kämpfe aus dem Scharmützel.
   - Zu klären: Bekommt nur der Hauptpilot Aktionskarten oder jeder Pilot?

3. **Hangar mit 4 Plätzen als Standard, Erweiterungen kaufbar.**
   - Heute ist auf dem Tieflader nur Platz für 1 weiteren Mech (`tow_slots`).
   - Künftig hat der Hangar 4 Plätze, und es ziehen höchstens 4 Mechs in einen Kampf. Ausbaustufen kosten Geld.

4. **Personal kaufbar.**
   - Piloten (am Markt und über Ereignisse), Techniker und vielleicht ein Sanitäter:
     - Techniker: mehr Aufträge gleichzeitig, kürzere Dauer, weniger Lohn
     - Sanitäter: Verletzungen heilen schneller
   - Laufende Löhne werden mit der Rate alle 4 Begegnungen fällig. Das erzeugt die gewollte Spannung zwischen Schulden und Truppe.

5. **Übermacht schwerer werten.**
   - Heute zählt die Gefahr nur die Summe aus Tonnage, Zustand und Pilot (`Career.risk`). Zwei 20-t-Mechs gelten so gefährlich wie ein 40-t-Mech.
   - Künftig hängt die Gefahr vom Verhältnis zur eigenen Lanze ab, und jeder zusätzliche Gegner wiegt mehr als seine Tonnage (Aktionen und Feuerkraft verteilen sich).
   - Die Vorschau zeigt die Übermacht, etwa „3 gegen 1“. Die Belohnung steigt mit der Gefahr.

6. **Bergung stärker gewichten als Geld.**
   - Heute ist 1 Bergungsteil ₡6.000 wert. Dabei bringt ein ganzer Mech (2 Teile) beim Verkauf ₡4.000 je Tonne, also zum Beispiel ₡180.000 für 45 t, und ein einzelnes Teil ₡1.000–25.000. Die Wahl „mehr Geld“ war deshalb nie sinnvoll.
   - Künftig richtet sich der Geldwert eines Bergungsteils nach dem erwarteten Wert der Bergung bei diesen Gegnern. Die Vorschau zeigt ihn an („1 Bergungsteil ≈ ₡ …“).
   - Möglich wäre auch eine Wahl beim Annehmen: viel Geld, ausgewogen oder viel Bergung.

### 20.2 Offene Punkte aus Bugs.md

- **Bewegung prüfen, „stimmt noch nicht richtig“.** Braucht eine konkrete Situation: Mech, Gelände, erwartete und angezeigte Bewegungspunkte.
- **Berichte:** Der Name der Einheit nur als Überschrift, danach die Ergebnisse der Waffen. Ansagen weglassen, sie bleiben im Protokoll.
- **„Multiple Gegner ansagen fehlt“.** Haupt- und Nebenziele mit Zuschlag gibt es schon (★ markiert das Hauptziel). Zu klären: Ist damit die Bedienung gemeint, der Bericht oder etwas anderes?
- **Bewegungsradius der Gegner** anzeigen, wenn man sie antippt.
- **2 garantierte Werkstattbesuche** im Pfad von Akt 1.
- 45-t-Startmech: erledigt in 0.9.0 (Phoenix Hawk PXH-1).

### 20.3 Reihenfolge

| Version | Art | Inhalt |
|---|---|---|
| 0.9.1 | Patch | Berichte kürzer, Bewegungsradius der Gegner, Bewegungsfehler (sobald beschrieben), Klärung „mehrere Gegner ansagen“ |
| 0.10.0 | Minor | Balance und Wirtschaft: Faktor 2 und neue Pilotenwerte (1), Übermacht in der Gefahrenwertung (5), Bergung gegen Geld (6), 2 garantierte Werkstätten, 4 neue Mechs |
| 0.11.0 | Minor | Lanze: zweiter Pilot und UrbanMech nach dem Introkampf (2), Hangar 4 und Ausbau (3), Personal mit Löhnen (4), Gegner nach Lanzenstärke, 4 neue Mechs |
| 1.0.0 | Major | Umbau nach Brettspielregeln, Umgebungseinflüsse (Abschnitt 18), 4 neue Mechs |

Begründung der Reihenfolge: Zuerst die Würfelskala, weil sie jede weitere Balance-Messung verändert. Danach die Lanze, weil sie die Gegnerstärke noch einmal verschiebt. Die KI-Probekarrieren aus den Tests dienen jeweils als Maßstab. Ziel für 0.10.0: Eine sichtbare Zahl von KI-Karrieren gewinnt den Boss.

## 21. Versionen 0.9.1 bis 1.0.0 (umgesetzt 09.12.2026)

Umgesetzt ist der Plan aus Abschnitt 20 mit den Entscheidungen vom 09.12.2026:
- Aktionskarten bekommt nur der Hauptpilot.
- Fällt der Hauptpilot im Kampf aus (bewusstlos, Mech zerstört, kampfunfähig), geht der Kampf weiter, solange ein eigener Pilot kämpfen kann.
- Eine Flucht (Rückzug) zählt als verlorener Kampf, beendet die Karriere aber nicht.
- Mechs kommen so beschädigt aus dem Kampf, wie sie sind, auch geborgene.

Ausgeliefert wird nur die APK 1.0.0, die Zwischenstände 0.9.1, 0.10.0 und 0.11.0 stecken darin.

### 21.1 Bedienung (0.9.1)

- **Berichte:** eine Seite je Einheit mit ihrem Namen als Überschrift. Darunter stehen nur Ergebnisse: Treffer, Schaden, Krits, Proben, Stürze. Ansagen („erklärt“, „greift nicht an“, Züge ohne Probe, gespielte Karten) stehen nur im Protokoll.
- **Bewegungsradius der Gegner:** Ein angetippter Gegner zeigt rot schraffiert, wohin er nächste Runde laufen oder springen kann. Eigene Mechs zeigen das nur in der Bewegungsphase, wenn sie schon gezogen sind (für Hot-Seat).
- **Mehrere Gegner:** Hat der Mech mehr als ein Ziel, steht unter den Zielen ein Hinweis zu Haupt- und Nebenziel. Die Waffenliste ist überschrieben mit „Waffen auf X · Hauptziel“ oder „· Nebenziel (+n)“. Eine Zeile „Erklärt: ★ …“ fasst zusammen, welche Waffen auf welches Ziel gehen. „★ zum Hauptziel“ macht das gewählte Ziel zum Hauptziel.
- **Bewegungsfehler (Bugs.md):** noch offen. Dafür braucht es eine konkrete Situation: Mech, Gelände, erwartete und angezeigte Bewegungspunkte.

### 21.2 Balance und Wirtschaft (0.10.0)

- **Faktor 2:** ein Brettspielpunkt = 2 W20-Punkte, Tabelle in KONZEPT 6.0.
- **Pilotenwerte:** Spielerstart 4/5, Grün 5/7, Regulär 3/5, Veteran 1/3, Elite −1/1.
  - Ausbildung „Ruhig zielen“: Schütze 3. „Fahrstunden“: Steuern 4.
  - Die Kosten der Aufstiege zählen ab dem Startwert des Piloten.
- **Gefahr (Risiko 1–5):** Verhältnis der gegnerischen Kampfkraft zur eigenen Lanze, Grenzen 0,55 / 0,8 / 1,05 / 1,35.
  - Kampfkraft je Mech: Tonnage × Zustand × (1 + 0,08 × (4 − Schütze)).
  - Jeder Gegner mehr als eigene Mechs: +20 %.
  - Die Vorschau zeigt „Übermacht: X gegen Y“.
  - Je Risikostufe über 2 gibt es mehr Belohnung: ₡7.500 bei Kontrakten, ₡10.000 bei Elite.
- **Bergung gegen Geld:** Ein Bergungsteil ist bei diesen Gegnern etwa „Ø Tonnage × ₡1.000, nach Zustand“ wert.
  - Für jedes Teil unter 4 (Elite 5) zahlt der Auftraggeber 60 % davon mehr.
  - Die Vorschau zeigt beides.
- **Werkstätten:** Jeder Weg führt durch die Werkstatt in Reihe 4 und die Werkstatt mit Schwarzmarkt in Reihe 7. Der Schwarzmarkt ist über „Zum Schwarzmarkt“ erreichbar. Maras Grab liegt nie in Reihe 4.
- **Gegner nach Reihe:** Budget 50 % bis 110 % der eigenen Kampfkraft, Höchsttonnage 30 t bis 80 t. Ab Reihe 2 gibt es keine UrbanMechs mehr als Gegner.
- **Mechs:** Valkyrie VLK-QA, Enforcer ENF-4R, Dragon DRG-1N, Archer ARC-2R (neu: LSR-5).

### 21.3 Lanze (0.11.0)

- **Nach dem ersten Kampf** gehört dir der UrbanMech, so beschädigt, wie er ist. Sein Pilot Jory Kast ergibt sich und fährt für dich (Grün 5/7). Ist der Pirat tot, steigt Jory als Hafenarbeiter ein.
- **Lanze:** Jeder Pilot mit einem einsatzbereiten Mech und unter 6 Verletzungen zieht mit, höchstens 4.
  - Im Hangar weist „Pilot …“ einem Mech einen Piloten zu.
  - Ohne einsatzbereiten Mech mit Pilot startet kein Kampf („Keine Lanze“).
- **Im Kampf:**
  - Aktionskarten hat nur der Hauptpilot.
  - XP bekommt der Pilot, der den Gegner ausgeschaltet hat. Ohne Schützen (Sturz, Hitze) bekommt sie der Hauptpilot.
  - Verletzungen und Schaden werden je Pilot und Mech übernommen.
- **Wie ein Kampf ausgeht:**
  - Hauptpilot tot: Game Over.
  - Ein anderer Pilot tot: Er verlässt die Truppe, die Karriere geht weiter.
  - Ganze Lanze geschlagen: Game Over.
  - Rückzug: Kampf verloren, keine Belohnung, keine Bergung, kein Game Over.
- **Hangar:** 4 Plätze, Ausbau auf 6 für ₡30.000 und auf 8 für ₡50.000 (Versorgung in der Werkstatt). Der Tieflader entfällt.
- **Personal** (Schwarzmarkt und Werkstatt, Lohn mit jeder Rate):
  - Piloten: Grün ₡15.000, Regulär ₡35.000, Lohn ₡5.000.
  - Techniker (höchstens 2): ₡10.000, Lohn ₡4.000. Je Techniker dauern Aufträge 1 Begegnung kürzer und die Feldreparatur kostet 25 % weniger.
  - Sanitäterin (höchstens 1): ₡12.000, Lohn ₡4.000. Sie heilt nach jeder Begegnung 1 Verletzung je Pilot.
- **Gegner nach Lanzenstärke:** Die Zahl der Gegner richtet sich nach der Größe der Lanze, ab Reihe 2 mit 30 % Chance einer mehr (Elite 40 %).
  - Ändert sich die Lanze, werden die offenen Kämpfe neu ausgewürfelt.
  - Der Boss Ruk (Veteran, Phoenix Hawk) bringt je eigenem Mech einen Begleiter mit.
- **Mechs:** Cicada CDA-2A, Shadow Hawk SHD-2H, Crusader CRD-3R, Victor VTR-9B.

### 21.4 Umbau und Umgebungen (1.0.0)

- **Umbau** in der Werkstatt (Reiter „Umbau“), nach Brettspielregeln:
  - Waffen, Wärmetauscher, Sprungdüsen und Munitionsfächer ein- und ausbauen, Panzerung je Zone verteilen.
  - Grenzen:
    - Tonnage: Der variable Teil wird gegen die Werksausstattung gerechnet.
    - Kritplätze: Kopf 6, Torso und Arme 12, Beine 6.
    - Panzerung: höchstens doppelte Struktur, Kopf 9; Torso vorn und hinten zusammen; 16 Punkte je Tonne.
    - Sprungdüsen: nur in Torso und Beinen, höchstens so viele wie Geh-BP; 0,5 / 1 / 2 t je nach Gewichtsklasse.
    - Keine Munition im Kopf.
    - Reaktor, Gyroskop, Aktuatoren und Bewegung bleiben.
  - Eingebaut wird, was im Lager liegt. Neue Wärmetauscher und Munitionsfächer kann man kaufen.
  - Ausgebaute Teile:
    - Waffen und Wärmetauscher kommen ins Lager.
    - Munition kommt in den Vorrat.
    - Zerstörte Teile werden zu Ersatzteilen.
    - Abgebaute Panzerung wird zu Panzerungsschrott.
  - Lohn: ₡2.000 je Ein- oder Ausbau. Mehr Panzerung wird danach wie eine Reparatur aufgefüllt.
  - Der Umbau gehört zum Mech und bleibt im Spielstand.
- **Umgebungen:** Werte in KONZEPT 7.2. Ab Reihe 2 sind sie zufällig, mit der Reihe steigt die Chance. Der Boss kämpft ohne Umgebung. Im Scharmützel ist die Umgebung wählbar.
- **Mechs:** Clint CLNT-2-3T, Trebuchet TBT-5N, Zeus ZEU-6S, King Crab KGC-0000. Für den King Crab gibt es im Katalog nur KGC-0000, kein KGC-000.
- **Spielstand v4:** Ältere Stände werden umgerechnet: Pilotenwerte auf Faktor 2, Hangar 4 Plätze.

### 21.5 Messung

In 12 KI-Probekarrieren erreichen die KI-Piloten 2 bis 8 Stationen, eine gewinnt den Boss. In 0.9.0 war es keine. Die KI repariert sparsam, heuert kein Personal an und rüstet nicht um. Ein Mensch sollte deutlich weiter kommen.


## 22. Roadmap nach 1.0.0 (Entwurf 10.12.2026; 1.0.1 bis 1.4.3 umgesetzt, siehe 23; 22.5 bis 22.7 umgesetzt in 2.0.0, siehe 24)

Anlass: In 1.0.0 wurde der Boss zum ersten Mal besiegt. Es liegen 10 Vorschläge vom 10.12.2026 vor.

| Version | Art | Inhalt |
|---|---|---|
| 1.0.1 | Patch | Krit durch die Panzerung wie im Brettspiel (Bestätigungswurf), Trefferzähler im Protokoll („Reaktor 2/3“); Umgebungssymbol am Kartenrand und leichte Wetterdarstellung |
| 1.1.0 | Minor | Detailfenster für jeden Mech (Zonen, Bauteile, Waffen, Munition, Bewegung, Pilot); Erklärtexte beim Antippen; Waffensymbole in Listen und Protokoll; 4 Mechs |
| 1.2.0 | Minor | Karten stärker, dazu ein dritter Pilotenwert „Taktik“, der Kartenwirkungen verstärkt; 4 Mechs |
| 1.3.0 | Minor | Fahrzeuge (Panzer): Begegnungen in Akt 1 eher Mech + Fahrzeug, Boss mit Fahrzeugbegleitung; 4 Mechs |
| 1.4.0 | Minor | Akt 1 länger und breiter; jedes Wrack als Chassis bergbar; Arme und Beine als Beute und Ersatz; Grundstock an Material zum Start; 4 Mechs |
| 2.0.0 | Major | Akt II (vorerst nur Konzept) |

Reihenfolge: Zuerst die Lesbarkeit, damit die neuen Kartenwerte und Fahrzeuge verständlich sind. Fahrzeuge kommen vor dem längeren Akt, weil sie die Gegnermischung verändern. Länge und Wirtschaft von Akt 1 werden zuletzt mit der fertigen Gegnermischung abgestimmt.

### 22.1 Punkt 2: Reaktor durch einen Frontaltreffer zerstört

Die Regel ist richtig umgesetzt:
- Der Treffer kam von vorn, sonst stünde „(Heck)“ im Protokoll.
- Ein Trefferwurf 1 ist im W20 das Gegenstück zur 2 auf 2W6. Dann wird trotz intakter Panzerung auf Krits gewürfelt (Krit durch die Panzerung).
- Krit-Wurf 20 = 3 Krits, im Brettspiel ist es die 12 im Torso.
- Der Reaktor hält 3 Treffer aus. Im Protokoll stehen nur 2, er war also schon vorher getroffen. Das passt zur Hitze im Zug davor: Großer Laser 8 + mittlerer Laser 3 + Gehen 1 + Reaktortreffer 5 = 17.

Abweichung von der Brettspiel-Wahrscheinlichkeit:
- Krit durch die Panzerung: 5 % statt 2,8 %.
- 3 Krits: 5 % statt 2,8 %.

Korrektur in 1.0.1:
- Ein Bestätigungswurf wie beim Kopftreffer (zweiter W20 ≥ 10, 55 %) bringt beide Werte auf etwa 2,8 %. Ohne Bestätigung beim Krit durch die Panzerung gibt es keinen Krit, beim Krit-Wurf 20 nur 2 Krits.
- Das Protokoll zeigt den Zähler: „Reaktor beschädigt (2/3)“.

### 22.2 Vorschläge mit Einschätzung

1. **Karten:**
   - Viele Karten wirken nur eine Brettspielstufe (±2), mit Nachteil. Das ist zu schwach.
   - Vorschlag: Grundwerte anheben, zum Beispiel Ruhige Hand −4.
   - Dazu der dritte Pilotenwert **Taktik**, Start 0, mit XP steigerbar, kostet wie Steuern:
     - je Stufe +1 auf jede Zahl einer Karte
     - ab Taktik 2: 3 Karten ziehen
     - ab Taktik 4: eine Karte für die nächste Runde halten
   - Das setzt Schütze, Steuern und Taktik in Konkurrenz um die XP. Das ist gewollt.
   - Alternative oder später: verbesserte Kartenfassungen (+) in der Werkstatt.
2. **Trefferzonen:** siehe 22.1.
3. **Detailfenster:** Knopf „Details“ im Gefecht und im Hangar. Er öffnet ein Fenster mit:
   - jeder Zone: Panzerung vorn und hinten, Struktur
   - jedem Bauteil: intakt, Treffer n/m oder zerstört
   - Waffen mit Zone, Zustand und Restmunition
   - Bewegung jetzt (nach Schäden und Hitze), Hitze, Pilotentreffer, Bewusstsein
   - Für Gegner gilt dasselbe, wie am Brettspieltisch ist alles offen.
4. **Länge von Akt 1:**
   - Heute: 8 Stationen und 2 Raten. Eine Rate mehr bei einer Rate alle 4 Begegnungen hieße 12 Stationen (+50 %).
   - Vorschlag: 11 Stationen (+37 %), dazu eine Schlussrate nach dem Boss. Das ergibt 3 Raten.
   - Die mittleren Reihen haben meist 3 Stationen, einzelne bis 5.
   - 2 Werkstätten bleiben garantiert, eine dritte ist möglich.
   - Der Pfad wird scrollbar.
5. **Umgebung sichtbar:**
   - Symbol in der Kartenecke (Sonne, Schneeflocke, Regen, Sumpf, Mond, Sturm, Vulkan), antippen zeigt die Wirkung.
   - Dazu eine leichte Überlagerung: Regenstriche, Schnee, dunkler Rand bei Nacht, Flimmern bei Hitze.
6. **Erklärtexte und Waffensymbole:**
   - Begriffe zum Antippen: Zielwert, Hitze, Krit, Bewegungszuschlag, Nebenziel …
   - Waffen als Symbol mit Größe (Laser klein, mittel, groß; PPK; AK/2–20; LSR/KSR mit Rohrzahl; MG), in Listen und Protokoll.
   - Antippen zeigt Name und Werte.
   - Das Protokoll wird dafür auf formatierten Text mit antippbaren Stellen umgestellt.
7. **Wracks und Gliedmaßen:**
   - Jeder ausgeschaltete Mech ist als Chassis bergbar, wenn ein Hangarplatz frei ist, auch mit zerstörtem Mitteltorso oder Reaktor. Der Neuaufbau ist dann teuer.
   - Arme und Beine kommen als Beute. Sie passen an jede Variante desselben Modells (Commando-Arm an jeden Commando), links und rechts sind gleich.
   - Eine Gliedmaße bringt Struktur und Aktuatoren mit, aber keine Panzerung. Waffen darin werden getrennt geborgen.
   - Anbauen ersetzt eine zerstörte Zone. Das geht auch unterwegs als Auftrag von 1 Begegnung, ohne Strukturteile.
8. **Grundstock zum Start:**
   - Ersatzteile reparieren oder ersetzen Bauteile: Aktuatoren, Wärmetauscher, Waffen, Sensoren. Unterwegs sind sie nötig, in der Werkstatt spart jedes ₡2.500.
   - Der Neuaufbau einer Zone braucht Strukturteile, ihre Bauteile danach Ersatzteile. Panzerung nutzt Panzerungsschrott.
   - Neu: Mit Mech und Kredit übernimmt man ein Lager, etwa 40 Punkte Panzerungsschrott, 10 Strukturteile, 6 Ersatzteile und etwas Munition. Damit lässt sich der UrbanMech halbwegs instand setzen. Die Herkunft gibt weiterhin ihren Bonus obendrauf.
9. **Fahrzeuge** (Brettspielregeln für Kampffahrzeuge):
   - Ketten, Räder, Schweber.
   - Höhe 1 statt 2: Sie werden leichter verdeckt, sehen aber auch schlechter über Hügel und Wald. Räder kommen nicht in Wald, Ketten nicht in schweren Wald.
   - Eigene Trefferzonen (vorn, Seiten, hinten, Turm), Antriebsschaden bis zur Bewegungsunfähigkeit, Fahrzeug-Krits (Besatzung betäubt, Turm blockiert, Munition).
   - Keine Hitze; Energiewaffen brauchen ausreichend Wärmetauscher.
   - Nahkampf gegen Fahrzeuge doppelt (Hausregel). Faustschläge nur, wenn das Fahrzeug höher steht, Tritte immer.
   - „Überrennen“ als Nahkampfangriff des Mechs.
   - Daten aus den MegaMek-Fahrzeugdateien (Scorpion, Vedette, Striker, Pegasus, Bulldog, Manticore, Demolisher …).
   - In Akt 1 werden zwei Gegnermechs oft zu Mech + Fahrzeug. Der Boss kommt mit Fahrzeugbegleitung.
10. **Akt II:** siehe 22.3.

### 22.3 Akt II (Konzept für 2.0.0)

Ziel: Akt II soll sich wie ein neues Kapitel anfühlen, nicht wie ein zweiter Pfad mit stärkeren Gegnern.

- **Übergang:** Ruks Logbuch zeigt, wer ihn bezahlt hat, eine Spur zu deinem Gläubiger und zu Maras Tod. Am Ende von Akt I steht eine Wahl:
  - Die Schuld abarbeiten, mit einem schmutzigen Auftrag für den Gläubiger.
  - Oder gegen ihn arbeiten, mit einem neuen Auftraggeber.
  - Diese Wahl teilt Akt II in zwei Wege.
- **Landungsschiff als Heimat** (KONZEPT 8): Man verlässt Hesper IV und reist zu 2–3 Welten mit eigenen Umgebungen. Zwischen den Welten liegt das Schiff mit Hangar, Crew und Abteilungen.
- **Vertragsverhandlung** (KONZEPT 4) als neue Kernmechanik: Sold, Bergungsrecht, Kommandorecht und Transport werden gegeneinander abgewogen.
- **Folgen aus Akt I:** Jory, Maras Grab, Ereignisentscheidungen und wie Ruk fiel tauchen wieder auf. Die Merker (`flags`) gibt es schon.
- **Wiederkehrender Gegner:** Ruks Stellvertreter entkommt im Bosskampf. Er kehrt mehrmals zurück, jedes Mal besser ausgerüstet, und kennt deinen Mech.
- **Mehrteilige Einsätze:** 2–3 Kämpfe ohne Werkstatt dazwischen. Hier zählen eine breite Lanze und der Hangar.
- **Maras Faden:** Wer ihre Geschichte aufklärt, verwandelt „Erinnerung an Mara“ in eine starke Karte.
- **Abschluss:** eine volle gegnerische Lanze mit Verstärkung mitten im Kampf.
- **Metaebene über Runs:** Gefallene Piloten früherer Karrieren tauchen als Wracks oder Legenden auf. Freigeschaltete Herkünfte und Startkarten bleiben erhalten (KONZEPT 8.1).

### 22.4 Entscheidungen (10.12.2026)

1. Karten: Taktikwert, so umsetzen.
2. Fahrzeuge: „Überfahren“ meint, dass Fahrzeuge Höhenstufen überwinden, also auf Berge fahren. Kein Überrennen.
3. Akt 1: 11 Stationen, Boss und Schlussrate.
4. Gliedmaßen: nur Arme und Beine.
5. Akt II: Die Überlegungen bleiben in der Roadmap (2.0.0).
6. Zusätzlich: Krater mit Stufe −1 bis −2, gleiche Logik wie Hügel. Im Gebirge Berge bis Stufe 3.
7. Krit durch die Panzerung mit Bestätigungswurf (etwa 2,5 %), dabei zählt der Schütze-Wert des Angreifers.
8. Umgebungssymbole auch in den Kontraktbeschreibungen. Alle Texte formatiert.
9. Liegt ein Teil schon vor, kostet der Einbau die Hälfte: eine Hälfte ist Arbeitszeit, die andere Material.

### 22.5 Gefechtskarte (Wunsch vom 10.12.2026, umgesetzt in 2.0.0)

1. **Token-Bilder auf der Karte:**
   - Jede Einheit zeigt auf der Karte das Bild ihres Modells statt des farbigen Kreises (Mech) oder Quadrats (Fahrzeug).
   - Die Bilder gibt es schon: `assets/mechs` (49 Mechs) und `assets/vehicles` (9 Fahrzeuge). Hangar und Besprechung nutzen sie bereits.
   - Erhalten bleiben muss:
     - die Teamfarbe als Ring oder Sockel
     - der Blickrichtungspfeil und der Pfeil der Torsodrehung
     - die Nummer (L1, G2 …)
     - die Markierungen für gewählt, Ziel und wartet
     - die Zustände liegend, abgeschaltet, bewusstlos und Besatzung betäubt
     - das Wrack
   - Die Texturen werden einmal geladen und zwischengespeichert, wie das Umgebungssymbol (sonst weiße Quadrate).
2. **Zoombare Karte:**
   - Zoom mit zwei Fingern (Pinch), dazu Verschieben mit einem Finger. Ein Tipp ohne Bewegung bleibt ein Feld-Tipp (Ziel, Zielfeld, Gegner).
   - Standard: so gezoomt, dass alle Kombattanten mit etwas Rand sichtbar sind, auch Gegner. Kommen die Einheiten näher zusammen, zoomt die Karte zu Beginn jeder Runde wieder passend, solange man nicht selbst gezoomt hat.
   - Ein Knopf „Alle zeigen“ stellt den Standardzoom wieder her.
   - Die Zoomgrenzen gehen von der ganzen Karte bis etwa 3 Felder Breite. Hineingezoomt sind die Token-Bilder gut zu erkennen.


### 22.6 Für 2.0.0: Einstellbare Karriere (Wunsch vom 10.12.2026, umgesetzt in 2.0.0)

Beim Start einer neuen Karriere wählt man eine Voreinstellung: „Leicht“, „Normal“ (die heutigen Werte), „Hart“ oder „Eigene“. Bei „Eigene“ lassen sich die Werte einzeln ändern.

- Die Einstellung gilt für die ganze Karriere und steht im Spielstand. Unterwegs lässt sie sich nicht mehr ändern.
- Sie steht auch im Kopf des Durchlauf-Protokolls. So lassen sich Testläufe vergleichen.

Einstellbar (heutiger Wert in Klammern):

1. **Erfahrung:**
   - XP je besiegtem Gegner für den Piloten, der ihn ausgeschaltet hat (2)
   - XP je besiegtem Fahrzeug (heute wie ein Mech)
   - XP für jeden Piloten, der am gewonnenen Kampf teilnimmt (0)
   - Sonder-XP aus Ereignissen (×1)
2. **Startressourcen:**
   - Geld (₡ 20.000)
   - Panzerungsschrott (40 P), Strukturteile (10 P), Ersatzteile (6)
   - Munition (1 t je Waffentyp des Startmechs)
   - Lager (30 t) und Hangar (4 Plätze)
   - Startwerte des eigenen Piloten (Schütze 4, Steuern 5, Taktik 0)
   - Zahl der Handkarten pro Runde (2)
3. **Schulden:** Höhe (₡ 300.000), Rate alle wie vielen Begegnungen (4), Zins (5 %), Tilgung je Rate (₡ 25.000), „Pleite = Game Over“ an/aus.
4. **Gegner:**
   - Stärke als Faktor auf das Budget je Reihe (100 %)
   - höchste Tonnage im Akt (55 t, Elite 65 t)
   - Anteil regulärer und Veteran-Piloten
   - Anteil Fahrzeuge (60 %)
   - höchster Vorschaden (25 %)
5. **Bergung und Geld:**
   - Bergungsrecht je Kontrakt (1–4, Elite 2–5)
   - Geld je Bergungsteil, auf das man verzichtet (60 % des geschätzten Werts)
   - Verkaufspreise
   - Löhne
6. **Reparatur:** Preisfaktor in der Werkstatt (×1) und unterwegs (×2), Dauer der Aufträge unterwegs (Zone 2, Bauteil 1 Begegnung).
7. **Härte:**
   - Tod des Hauptpiloten = Game Over (an)
   - Rückzug ohne Game Over (an)
   - Vorschau (heute nur die direkt nächsten Stationen; Alternative: ganzer Pfad offen)

Umsetzung: Die heutigen Konstanten in `career.gd` werden zu Werten eines Einstellungs-Objekts im Spielstand. Die Tests laufen mit „Normal“.

### 22.7 Taktik in der Charakterwahl (Wunsch vom 10.12.2026, umgesetzt in 2.0.0)

Seit 1.2.0 gibt es den dritten Pilotenwert Taktik. Die Anfangsauswahl kennt ihn noch nicht. Vorschlag:

- **Vierte Ausbildung** bei Mara: „Die Lage lesen“, Zitat „Wer zuerst denkt, schießt zuletzt – und trifft.“, Bonus Taktik 1 statt 0. Das ist so viel wert wie Schütze 3 oder Steuern 4, denn jede erste Stufe kostet 1 XP. Im Kampf gibt es +1 auf jede Zahl der Aktionskarten.
- **Herkunft:** Der Spross des Adelshauses wählt zwischen dem Familienschmuck (+₡ 10.000) und dem Hauslehrer für Kriegskunst (Taktik +1). Alternative: Der Bonus bleibt, und die neue Ausbildung reicht.
- Der Prolog und die Kartenhilfe erwähnen die Taktik, sobald sie über 0 liegt.

Klein genug, um es vor 2.0.0 als Patch nachzuziehen.

## 23. Versionen 1.0.1 bis 1.4.3 (umgesetzt 10.12.2026)

Gebaut wurde nur die APK für 1.4.0 (`build/bergungsrecht-1.4.0.apk`), danach der Hotfix 1.4.1 (`build/bergungsrecht-1.4.1.apk`). Danach wurde 1.4.2 gebaut (`build/bergungsrecht-1.4.2.apk`). Danach wurde 1.4.3 gebaut (`build/bergungsrecht-1.4.3.apk`).

### 23.1 Version 1.0.1: Trefferwürfe und Umgebung

- **Krit durch die Panzerung** (Trefferwurf 1): Bestätigungswurf W20 ≥ 8 + Schütze des Angreifers. Regulär (Schütze 3) braucht 11+, das sind 50 %, zusammen 2,5 %. Ein Veteran (Schütze 1) braucht 9+, also 60 %. Bessere Piloten finden die Lücken.
- **3 Krits** (Krit-Wurf 20): Bestätigung W20 ≥ 11, sonst 2 Krits. Arme, Beine und Kopf werden nur mit Bestätigung abgerissen.
- Das Protokoll zählt Treffer an Bauteilen mit Gesamtzahl, zum Beispiel „Reaktor beschädigt (2/3)“.
- Das Umgebungssymbol steht oben links auf der Karte (antippbar). Darüber liegt ein leichtes, festes Wetterbild.

### 23.2 Version 1.1.0: Lesbarkeit

- **Details**: Der Knopf steht im Kopf jeder Einheit im Gefecht. Der Hangar nutzt dasselbe Fenster. Es zeigt Zonen, Bauteile, Waffen mit Zone und Munition, Bewegung jetzt, Hitze und Pilot.
- **Formatierte Texte** überall: Protokoll, Berichte, Karriere-Texte, Vorschau. Fachbegriffe (erstes Vorkommen) sind antippbar und erklären sich, zum Beispiel Zielwert, Krit, Bewegungszuschlag, Taktik, Wrack oder Gliedmaße.
- Waffen erscheinen als Symbol mit Größe: Laser klein, mittel und groß, PPK, AK/2 bis AK/20, LSR und KSR mit Rohrzahl, MG. Antippen zeigt Name und Werte.
- In den Waffenknöpfen steht neben dem Symbol weiter der Kurzname. So bleiben sie auch auf kleinen Bildschirmen eindeutig.
- 4 Mechs: Javelin, Assassin, Quickdraw, Stalker.

### 23.3 Version 1.2.0: Karten und Taktik

- **Höhere Grundwerte:**
  - Ruhige Hand −4, Maras Lektion −4, Alpha-Schlag −3, Stellung halten −4, Schulterwurf −4.
  - Vollgas +3 BP, Düsen überlasten +3 BP, Haken schlagen +4.
  - Kühlmittel −10 Hitze, Abfangen −6, Raketenkorridor +6, Notreparatur 8 Panzerung.
  - Überladung und Rammbock bleiben bei +50 %.
- **Taktik**, der dritte Pilotenwert:
  - Start 0, höchstens 5. Kosten wie Steuern: 1, 1, 2, 3, 4 XP.
  - Jede Stufe gibt +1 auf jede Kartenzahl, bei Prozentwerten +10.
  - Ab Taktik 2 zieht man 3 Karten, ab Taktik 4 bleibt eine markierte Karte in die nächste Runde auf der Hand.
  - Nur der eigene Pilot kann Taktik steigern, denn nur er hat Aktionskarten.
- Spielstand-Version 5: Ältere Stände bekommen Taktik 0.
- 4 Mechs: Ostscout, Vindicator, Grasshopper, Banshee.

### 23.4 Version 1.3.0: Fahrzeuge, Gebirge, Krater

- 9 Panzer aus den MegaMek-Daten: Scorpion, Galleon, Striker, Pegasus, Saladin, Vedette, Bulldog, Manticore, Demolisher. Regeln: KONZEPT 6.9.
- Höhenstufen: Fahrzeuge überwinden 1 Stufe je Feld und fahren so auf Berge.
- **Karriere:**
  - Der erste Gegner ist immer ein Mech, jeder weitere ist zu 60 % ein Fahrzeug.
  - Ein einzelner Gegnermech bekommt ab Reihe 2 meist ein Fahrzeug dazu.
  - Ruk kommt mit Panzern, ab drei Begleitern ist einer davon ein Mech.
  - Kampfkraft eines Fahrzeugs: 0,7 × Mech gleicher Tonnage. Für die Übermacht zählt es halb.
- **Gebirge** als neunte Umgebung: viele Hügel, Berge bis Stufe 3, Krater. Krater mit Stufe −1 bis −2 gibt es auf jeder Karte.
- Kein Überrennen: Mit „überfahren“ war das Befahren von Höhen gemeint.
- 4 Mechs: Whitworth, Blackjack, JagerMech, Orion.

### 23.5 Version 1.4.0: Akt 1 länger, Wracks, Gliedmaßen, Grundstock

- **Akt 1** hat 12 Reihen: Start, 10 Reihen Stationen und den Boss.
  - Raten fallen nach Begegnung 4, 8 und 12 an, die letzte nach dem Boss.
  - Die Reihen haben meist 3 Stationen, manche 2, 4 oder 5.
  - Feste Werkstatt in Reihe 5, Werkstatt mit Schwarzmarkt in Reihe 10, eine dritte Werkstatt ist möglich.
  - Jeder Weg hat mindestens 5 Kämpfe.
  - Die Wegeprüfung rechnet über alle Wege zugleich statt jeden Weg einzeln.
  - Der Pfad scrollt und springt zur aktuellen Reihe.
- **Wrack**: Ein Mech mit zerstörtem Mitteltorso oder Reaktor ist für 3 Bergungsteile als Chassis zu haben, wenn ein Hangarplatz frei ist. Der Neuaufbau läuft über die Zonenreparatur.
- **Gliedmaßen**:
  - Heile Arme und Beine erledigter Mechs sind Beute für 1 Bergungsteil.
  - Sie bringen Struktur und Aktuatoren mit, keine Panzerung und keine Waffen.
  - Sie passen an dasselbe Modell, links und rechts gleich, Arm an Arm, Bein an Bein.
  - Gewicht im Lager: 5 % (Arm) oder 8 % (Bein) der Mech-Tonnage.
  - Anbauen ersetzt eine zerstörte Zone. Es kostet die Hälfte von Struktur und Aktuatoren, also nur die Arbeit. Unterwegs ist es ein Auftrag über 1 Begegnung, ohne Strukturteile.
- **Teil vorhanden = halber Preis**: Ein zerstörtes Bauteil mit Ersatz aus dem Lager kostet in der Werkstatt die Hälfte. Unterwegs bleibt es bei einem Viertel (Hotfix 1.4.1).
- **Grundstock**: Maras Werkstattcontainer bringt 40 Punkte Panzerungsschrott, 10 Strukturteile, 6 Ersatzteile und je 1 t Munition für die Waffen des Startmechs. Der Prolog erwähnt ihn. Die Herkunft gibt ihren Bonus obendrauf.
- 4 Mechs: Kintaro, Dervish, Ostroc, Charger. Der Prototyp hat jetzt 49 Mechs und 9 Fahrzeuge.

### 23.6 Hotfix 1.4.1

- Aufträge unterwegs für Bauteile kosten wieder ein Viertel des Ersatzpreises (`JOB_LABOUR` 0,25), wie vor 1.4.0. In 1.4.0 war es die Hälfte.
- Die halben Kosten mit einem Teil aus dem Lager gelten nur in der Werkstatt (`PART_LABOUR` 0,5), ebenso der Anbau einer Gliedmaße.

### 23.7 Version 1.4.2: Bergung kurz, Einsatzbesprechung, Rückweg

Ein Patch: Die Punkte verbessern bestehende Bildschirme. Deshalb gibt es keine neuen Mechs.

- **Kürzel und Symbole:**

  | Zeichen | Bedeutung |
  |---|---|
  | ◆ | Bergungsteil |
  | L, M, S, ÜS | leicht (bis 35 t), mittel (bis 55 t), schwer (bis 75 t), überschwer |
  | Fz | Fahrzeug |
  | P | Panzerungspunkte |
  | Str. | Struktur |
  | Akt. | Aktuatoren |
  | ●○ | Risiko, 1 bis 5 |

- **Bergung:**
  - Oben steht groß „Noch X von Y ◆ frei“. Jeder Eintrag zeigt seine Kosten in ◆, zum Beispiel „☐ ◆◆◆ G1 · Wrack: …“.
  - Einträge, die nicht mehr gehen, sind blass und nennen den Grund, etwa „Lager voll“ oder „Hangar voll“.
  - Die Knöpfe brechen um und gehen nicht mehr über die Bildschirmbreite.
- **Vorschau eines Kontrakts:** Sie zeigt nur Auftraggeber, grobe Gegner („2 Mechs (L, ÜS) + 1 Fz (L)“), Gelände, Bezahlung mit ◆ und das Risiko.
- **Einsatzbesprechung vor jedem Kampf:** Das gilt auch für Hinterhalt, Ereigniskampf und Konvoi-Überfall. Sie zeigt:
  - die genauen Gegner
  - die Umgebung mit ihrer Wirkung, zum Beispiel „Sturm – Raketen +2, Springen unmöglich“, oder „ruhig, keine Sondereffekte“
  - Besonderheiten und Boss-Karten
  - das Risiko mit der gewählten Lanze und den Siegbedingungen
- **Lanze in der Besprechung:**
  - Je Hangar-Mech gibt es einen Haken ✓/✗ (mitnehmen oder im Hangar lassen) und einen Pilotenknopf zum Tauschen.
  - Der eigene Mech fährt immer mit.
  - Lässt man einen Mech da, geht sein Pilot in die Unterkunft.
  - Die Gegner stehen beim Betreten fest. Das Risiko wird neu berechnet und zeigt so, ob die kleinere Lanze reicht.
- **Zurück in Werkstatt, Schwarzmarkt oder zum Händler:** Das geht, solange man noch keine neue Station betreten hat. Der Pfad zeigt dafür oben einen Knopf „‹ Zurück …“.

- **Hauptmech wechseln**: Das geht in der Besprechung und im Hangar über den Pilotenknopf, dort wählt man sich selbst (★). Der bisherige Fahrer übernimmt den alten Mech.
- **Durchlauf-Protokoll** (`scripts/core/run_log.gd`):
  - Jeder Durchlauf (Karriere oder Scharmützel) landet als Textdatei in `user://logs`.
  - Das Protokoll enthält:
    - jeden gedrückten Knopf (▶) und angetippte Felder
    - Bildschirmtitel (==) und ihre Texte
    - Meldungen (✉) und Begriffserklärungen (ℹ)
    - eine Zustandszeile bei jedem Pfad-Bildschirm
    - das vollständige Kampfprotokoll (│) mit Kampf-Seed
    - den Karriere-Seed, die Version und das Gerät
  - Die Karriere merkt sich ihre Datei im Spielstand. Beim Fortsetzen schreibt sie weiter in dieselbe Datei.
  - Im Hauptmenü unter „Protokolle“ gibt es für jedes Protokoll drei Knöpfe:
    - „Speichern“ legt eine Kopie im Download-Ordner ab.
    - „Kopieren“ legt den Text in die Zwischenablage, höchstens 150.000 Zeichen vom Ende.
    - „Ende ansehen“ zeigt die letzten 200 Zeilen.
  - Game Over und Aktende haben einen Knopf „Protokoll speichern (Download)“.
  - Die letzten 15 Protokolle bleiben erhalten. Das Mitschreiben ist in den Einstellungen abschaltbar.

### 23.8 Patch 1.4.3: Schwarzmarkt kompakt, breite Scrollbalken, Akt I leichter

- **Verborgener Pfad**: Entfernte Stationen zeigen nur ihre Art (⚔ Kontrakt, ☠ Elite, ! Ereignis, ? Zufall, beim Boss auch „Kapitän Ruk“). Gegner, Gelände, Bezahlung und Risiko erscheinen erst, wenn die Station direkt erreichbar ist.
- **Gegner nach möglicher Kampfkraft**:
  - Grundlage ist die Kampfkraft der Lanze, als wären alle ihre Mechs heil: Tonnage × Schützenwert.
  - Die Gegner aller offenen Stationen werden neu berechnet:
    - nach jeder Begegnung
    - bei Änderungen der Lanze
    - vor jedem Pfad-Bildschirm
  - Jede Station hat einen eigenen Würfel-Seed: Bei gleicher Lanze kommen dieselben Gegner, Öffnen und Schließen würfelt nicht neu.
  - Schäden ändern die Gegner nicht, damit Reparieren nicht bestraft wird. Bessere Piloten oder mehr Mechs bringen mehr Gegenwehr.
  - Das angezeigte Risiko rechnet mit dem echten Zustand.
- **Akt I leichter** (weitere Akte bringen schwere Mechs und größere Gruppen):

  | | vorher | jetzt |
  |---|---|---|
  | Kontrakte, höchstes Gewicht | bis 80 t | 30 t am Anfang, bis 55 t |
  | Elite, höchstes Gewicht | | 10 t mehr, höchstens 65 t |
  | Budget je Reihe (Anteil der eigenen Kampfkraft) | 50 % bis 100 % | 50 % bis 85 % |
  | Vorschaden | bis 50 % | höchstens 25 % |

  Der Vorschaden ist gedeckelt, damit keine schweren, halb kaputten Mechs mit allen Waffen mehr kommen. Die Tonnage liegt deshalb näher am Budget.
- **Boss**:
  - Ruk (Phoenix Hawk, Veteran) bekommt so viele Begleiter, wie die Lanze Mechs hat (vorher einer mehr).
  - Die Begleiter haben zusammen mindestens 70 % der eigenen Kampfkraft und wiegen höchstens 50 t. Das Budget der Boss-Reihe liegt bei 115 %.
- **Messung** mit Phoenix Hawk und UrbanMech (300 Stichproben je Reihe):
  - Kontrakt in Reihe 10: im Schnitt 87 t statt 112 t, Risiko 3.
  - Elite in Reihe 10: im Schnitt 102 t, Risiko 4.
  - Boss: Ruk und 2 Panzer, 130 t, Risiko 4.
  - Mit 4 Mechs: Kontrakt in Reihe 10 im Schnitt 176 t, Risiko 3; Boss Risiko 4.

- **Schwarzmarkt kompakt** (gilt auch für Lager und Personal in der Werkstatt und beim Händler):
  - Jeder Eintrag ist eine Zeile mit kleinem Symbol und Kurztext, zum Beispiel „KSR ×100 · ₡ 3.000“, „Techniker 0/2 · ₡ 10.000“ oder „Alpha-Schlag · ₡ 15.000“.
  - Der Knopf „i“ daneben zeigt die genaue Beschreibung, bei Karten ihre Wirkung.
  - Lange Erklärtexte stehen hinter einem „i“ in der Kopfzeile des Abschnitts.
  - Die Symbole liegen in `assets/icons/ui_*.svg`: Nachladen, Lager, Hangar, Pilot, Techniker, Sanitäterin, Ersatzteile, Panzerung, Struktur, Karte, Ramsch-Munition. Munition und Waffen nutzen die Waffensymbole, Mechs ihr Bild.
- **Scrollbalken** überall gut 20 px breit (vorher etwa 8 px), damit er mit dem Finger greifbar ist.

### 23.9 Offen

- Fahrzeuge mit Energiewaffen tragen ihre Wärmetauscher, eine Prüfung findet nicht statt (Fahrzeuge haben keine Hitze).
- Infanterie, Battle Armor, Jäger und VTOL: MegaMek hat Daten und Regeln dafür. Sie kämen nach Akt II in Frage.
- Akt II: 22.3.

## 24. Version 2.0.0 (umgesetzt 10.12.2026)

Gebaut: `build/bergungsrecht-2.0.0.apk`. Akt II bleibt Konzept (22.3, Entscheidung 22.4 Nr. 5).

### 24.1 Erfahrung

- **Jeder besiegte Gegner bringt 1 XP** dem Piloten, der ihn ausgeschaltet hat. Das gilt für Mechs und Fahrzeuge gleich.
- **Die Teilnahme am Kampf bringt 1 XP** jedem überlebenden Piloten der Lanze.
- Beides gilt auch bei einem Rückzug. Vorher zählten Abschüsse nur bei einem Sieg.
- **Fehler behoben (Rückmeldung aus einem Test):** Ein Gegner, der nach Treffern stürzte und am Sturz zugrunde ging, wurde dem Mech zugeschrieben, der in der Phase **zuletzt** geschossen hatte. Oft war das der Hauptpilot, nicht etwa der UrbanMech, der den Gegner zu Fall gebracht hatte. Jetzt zählt Sturzschaden für niemanden. Der Abschuss bleibt bei dem, der den Gegner zuletzt getroffen hat.
- Ohne Schützen (etwa Abschalten durch Hitze) geht der Abschuss wie bisher an den Hauptpiloten.

### 24.2 Einstellbare Karriere (22.6)

Eine neue Karriere beginnt mit dem Bildschirm „Neue Karriere“. Dort wählt man eine Voreinstellung:

| Voreinstellung | Abweichungen von Normal |
|---|---|
| Leicht | Abschuss 2 XP, Sonder-XP ×1,5, ₡ 40.000, Material ×1,6, Munition 2 t, Schulden ₡ 200.000 bei 3 % Zins, Gegner 80 % bis 50 t, Reparatur günstiger. Der eigene Pilot überlebt schwer verletzt. |
| Normal | die bisherigen Werte, aber mit der neuen XP-Regel |
| Hart | keine Teilnahme-XP, ₡ 10.000, wenig Material, Schulden ₡ 400.000 bei 7 % Zins, Gegner 120 % bis 60 t, mehr erfahrene Gegner, Rückzug = Game Over |
| Eigene | Jeder Wert lässt sich mit − und + ändern. Ausgangspunkt ist die zuletzt gewählte Voreinstellung. |

- Die einstellbaren Werte stehen in `scripts/core/career_config.gd`. Es sind die Gruppen aus 22.6: Erfahrung, Start, Schulden, Gegner, Bergung und Geld, Reparatur, Härte.
- Die Einstellung steht im Spielstand (Version 6) und im Kopf des Durchlauf-Protokolls. „Fortsetzen“ zeigt sie an.
- Ältere Spielstände laufen mit „Normal“ weiter.
- Bei „Pleite = Game Over: nein“ wird eine unbezahlte Rate auf die Schulden geschlagen. Das Geld fällt auf 0, und der Gläubiger legt eine Karte ins Deck.

### 24.3 Taktik in der Charakterwahl (22.7)

- Mara bietet eine vierte Ausbildung an: „Die Lage lesen“ – „Wer zuerst denkt, schießt zuletzt – und trifft.“
- Bonus: Taktik 1 statt 0.
- Die Texte der Ausbildungen richten sich nach den eingestellten Startwerten.
- Die Adels-Variante (Hauslehrer statt Familienschmuck) wurde nicht umgesetzt. Die neue Ausbildung reicht.

### 24.4 Gefechtskarte (22.5)

- **Token-Bilder:** Jede Einheit zeigt ihr Modellbild auf einem Sockel in Teamfarbe. Mechs haben einen runden Sockel, Fahrzeuge einen eckigen.
  - Der Blickrichtungspfeil sitzt weiß am Rand.
  - Die Torsodrehung zeigt ein orangefarbener Pfeil.
  - Die Nummer steht als Abzeichen unten rechts.
  - Ein abgeschalteter, bewusstloser oder betäubter Pilot dunkelt das Bild ab. Liegende Einheiten tragen ein X.
  - Wracks zeigen das Bild dunkel mit X.
- **Zoom:**
  - Mit zwei Fingern zoomen, mit einem Finger verschieben. Am Rechner gehen auch Mausrad und Ziehen.
  - Ein Tipp ohne Bewegung bleibt ein Feld-Tipp. Er zählt jetzt beim Loslassen, nicht beim Drücken.
  - Im Standard passt die Karte alle Kombattanten mit Rand ein. Zu Beginn jeder Runde passt sie sich neu an, solange man nicht selbst gezoomt hat.
  - Hat man gezoomt, erscheint oben rechts der Knopf „Alle zeigen“.
  - Die Zoomgrenzen reichen von der ganzen Karte bis etwa 3–4 Felder Breite.

### 24.5 Neue Mechs (Inner Sphere bis 3025)

| Mech | Gewicht | Bewaffnung |
|---|---|---|
| Mongoose MON-67 | 25 t, Gehen 8 | 3 mittlere Laser, kleiner Laser |
| Hoplite HOP-4C | 55 t | LSR-5, AK/10. Aus TRO 3050, weil kein mittlerer Mech aus TRO 3025 mehr frei war. |
| Ostsol OTL-4D | 60 t | 2 schwere Laser, 4 mittlere Laser |
| Cyclops CP-10-Z | 90 t | AK/20, LSR-10, KSR-4, 2 mittlere Laser |

Damit gibt es 53 Mechs.


## 25. Roadmap nach 2.0.0 (Entwurf 11.12.2026, besprochen mit dem Nutzer; 25.1 und 25.5 umgesetzt in 2.1.0, siehe 26)

### 25.1 Wechselnde Startmechs (umgesetzt in 2.1.0)

- Bei der Befragung zu Beginn, neben Herkunft und Ausbildung, gibt es 3 zufällige Angebote aus den Mechs mit 40–45 t. Man wählt einen davon.
  - 45 t: Phoenix Hawk PXH-1, Vindicator VND-1R, Blackjack BJ-1
  - 40 t: Cicada CDA-2A, Clint CLNT-2-3T, Assassin ASN-21, Whitworth WTH-1
  - Kommen in 2.1.0 neue Mechs mit 40–45 t dazu, wandern sie in den Pool.
- Ein 40-t-Mech bringt einen kleinen Ausgleich, wählbar wie bei der Herkunft: +₡ 10.000 oder 4 Ersatzteile und 1 t Munition.
- Unter „Eigene“ (einstellbare Karriere) gibt es zusätzlich die Wahl „3 Angebote“, „rein zufällig“ oder „Phoenix Hawk fest“.
- **Prolog und Geschichte holen weiter aus:** Der Mech ist Maras Maschine. Der Prolog erzählt, wie sie ihn gefahren hat:
  - eine kurze Rückblende auf einen ihrer Einsätze
  - was sie an genau diesem Modell geschätzt hat (Sprungdüsen beim Phoenix Hawk, die AK/20 des Blackjack …)
  - wie er zu dir kam
  - Dafür bekommt jeder der 7 Mechs einen eigenen Absatz. Die übrigen Texte, die heute den Phoenix Hawk beim Namen nennen, richten sich nach dem gewählten Mech.

### 25.2 Nahkampf: Treffertabellen nach Höhe und Lage (Fehler, umgesetzt in 2.0.1)

Die Miniaturenregeln (`../references/CBTMiniRules_Final.pdf`) enthalten nur die Abweichungen und verweisen für die Treffertabellen auf Total Warfare. Seit 11.12.2026 liegt auch Total Warfare in `../references/` (7th Printing, 2021). Maßgeblich sind dort die Different Levels Table und „Physical Attacks Against Prone ’Mechs“ (S. 150–151). Die Miniaturenregeln bestätigen:
- Nahkampf ist nur bei höchstens 1 Stufe Höhenunterschied möglich.
- Die Pilotenproben: getreten 0, gestoßen 0, gerammt oder Todessprung getroffen +2, selbst erfolgreich gerammt +2, Todessprung +4, verfehlter Todessprung = automatischer Sturz. Hier gilt die Brettspielskala, im Spiel doppelt.
- Die Schadensformel für Rammangriffe und die Versetzung bei Rammen und Todessprung.

Grundsatz (Total Warfare, so auch MegaMek): Getroffen wird der Teil des Ziels, der auf der Höhe der angreifenden Gliedmaße liegt, jeweils nach der Seite, von der der Angriff kommt.

| Tabelle | Körperteil |
|---|---|
| Schlagtabelle | Oberkörper: Arme, Torsi, Kopf |
| Tritttabelle | Unterkörper: Beine |
| normale Treffertabelle | ganzer Körper |

Ein stehender Mech belegt 2 Stufen: Beine auf der Stufe des Feldes, Oberkörper eine darüber. Ein liegender Mech belegt nur die Stufe seines Feldes.

| Angriff | Ziel steht | Ziel liegt |
|---|---|---|
| Faustschlag, gleiche Stufe | Schlagtabelle | nicht möglich (Arme reichen nicht hinab) |
| Faustschlag, Ziel 1 höher | Tritttabelle | **normale Tabelle** |
| Tritt, gleiche Stufe | Tritttabelle | **normale Tabelle** (heute fälschlich Tritttabelle) |
| Tritt, Ziel 1 tiefer | Schlagtabelle | **nicht möglich** (heute fälschlich Schlagtabelle) |

- Total Warfare: Gegen einen liegenden Mech gehen nur Tritt und Todessprung, eine Stufe höher auch Faustschlag. Alle nutzen die normale Treffertabelle in der Spalte der Angriffsseite. Ein Todessprung trifft immer die Heckspalte. Stoßen gegen Liegende geht nicht, das war schon so umgesetzt.
- Fahrzeuge eine Stufe tiefer lassen sich nicht treten. Das ist ebenfalls behoben.
- Das Protokoll nennt die benutzte Tabelle und den Grund, z. B. „Tritttabelle: Ziel steht eine Stufe höher“.
- Faustschlag und Tritt bei stehendem Ziel sind schon richtig umgesetzt.

### 25.3 Protokolle an einem wählbaren Ort speichern (umgesetzt in 2.0.1)

- „Speichern“ öffnet den Dateidialog des Systems. Unter Android ist das die Ordnerauswahl über Godots nativen Dateidialog.
- Der Download-Ordner bleibt als Ausweichlösung, falls der Dialog auf einem Gerät nicht verfügbar ist.
- Muss auf dem Handy getestet werden.

### 25.4 Folgen im Abschlussbericht am Schuss (umgesetzt in 2.0.1)

- Löst ein Treffer eine Folge aus, steht sie im Bericht direkt an diesem Treffer, nicht gesammelt am Ende. Beispiele:
  - Die Schadensschwelle wird erreicht: „⚠ 22 Schaden in dieser Phase: Pilotenprobe fällig“.
  - Ein Krit, eine Munitionsexplosion oder ein Pilotentreffer.
- Die Probe selbst wird weiterhin am Ende der Phase gewürfelt. Ihr Ergebnis steht im Bericht auf der Seite des Schützen, der sie ausgelöst hat, eingerückt mit „↳“. Proben aus eigenem Handeln (Laufen mit beschädigtem Gyroskop, verfehlter Tritt) bleiben beim Mech selbst.

### 25.5 Schadensschwelle für die Pilotenprobe nach Größe (entschieden, für 2.1.0)

Bisher löst „20 Schaden in einer Phase“ bei jedem Mech eine Pilotenprobe aus. Künftig gilt:

**Schwelle = 15 + Tonnage ÷ 5** (Vorschlag des Nutzers, Rest abgerundet).

| Mech | Tonnage | Schwelle |
|---|---|---|
| Locust | 20 t | 19 |
| Phoenix Hawk | 45 t | 24 |
| Hunchback | 50 t | 25 |
| Marauder | 75 t | 30 |
| Atlas | 100 t | 35 |

- Ein Atlas fällt also nicht mehr durch einen einzelnen AK/20-Treffer. Leichte Mechs müssen dagegen schon ab 19 Schaden würfeln statt ab 20.
- Die Schwelle steht in den Details des Mechs.
- Unter „Eigene“ lässt sich der Grundwert (15) einstellen.
- Abweichung vom Brettspiel, bewusst so gewollt. Gilt auch im Scharmützel.

### 25.6 Rammen und Todessprung, Stürze aus der Höhe (umgesetzt in 2.2.0, siehe 27)

- **Rammen (Charge):** mit Anlauf und dem ganzen Körper gegen einen anderen Mech rennen. Davon zu unterscheiden ist das **Stoßen** (Push), das es schon gibt: ein Schubsen aus dem Stand mit den Armen. (Bestätigt vom Nutzer, 11.12.2026.)
  - In der Bewegungsphase in das Feld des Ziels laufen.
  - Schaden am Ziel = Tonnage ÷ 10 × gelaufene Felder, in 5er-Gruppen.
  - Der Angreifer nimmt Tonnage des Ziels ÷ 10.
  - Beide machen eine Pilotenprobe.
  - Das Ziel wird um 1 Feld versetzt.
  - Treffertabelle nach Höhe wie in 25.2: gleiche Stufe = normale Tabelle.
- **Todessprung (DFA):**
  - Springen auf das Ziel.
  - Schaden am Ziel = Tonnage ÷ 10 × 3 auf der Schlagtabelle.
  - Der Angreifer nimmt Tonnage ÷ 5 auf die Beine.
  - Verfehlt der Angreifer, stürzt er automatisch.
  - Das Ziel wird versetzt.
- **Stürze aus der Höhe:**
  - Wird eine Einheit versetzt (Stoßen, Rammen, Todessprung) und landet sie 2 oder mehr Stufen tiefer, stürzt sie.
  - Schaden ×(Stufen + 1).
  - Pilotenprobe mit Zuschlag je gefallener Stufe.
  - Der Sturz selbst ist schon so gebaut (`Combat._fall` mit `levels`). Es fehlt die Versetzung über Kanten.
- Die KI muss beide Angriffe bewerten können.

### 25.7 Gebäude und erste Missionsarten (umgesetzt in 2.5.0, siehe 29)

- **Gebäude** nach Total Warfare, vereinfacht:
  - Höhe und Bauklasse (leicht, mittel, schwer, gehärtet) mit Strukturpunkten.
  - Sie blockieren die Sichtlinie und geben Deckung.
  - Treffer beschädigen sie, und sie können einstürzen. Trümmer werden zu Geröll.
  - **Mechs können Gebäude betreten:** Das kostet Bewegungspunkte und eine Pilotenprobe. Ein Teil des Schadens an Einheiten im Gebäude wird abgefangen.
  - Stadtkarten als neue Umgebung.
- **Missionsarten** neben „alle Gegner zerstören“, zum Ausprobieren in 2.5.0:
  1. **Attentat:** Ein bestimmtes Ziel ausschalten. Ist es besiegt, endet der Kampf und der Rest flieht, wie beim Boss in Akt I.
  2. **Aufklärung:** Markierte Felder anfahren und die Karte wieder verlassen. Wenig Bergung, mehr Geld.
  3. **Stellung halten:** Ein Gebiet N Runden lang halten, die Gegner kommen in Wellen.
- **Konvoi schützen** erst später und nur mit eigener Balance. Konvois sind fragil, und man kann Angreifer kaum davon abhalten, jede Runde auf den Konvoi zu schießen. Ideen:
  - Die Transporter starten vorn und haben einen Vorsprung.
  - Die Angreifer kommen verzögert oder von der Seite.
  - Die Transporter sind gepanzert.
  - Teilerfolg je Transporter, der ankommt.

### 25.8 Akt II, Infanterie und VTOLs (umgesetzt in 3.0.0, siehe 30)

- Akt II nach dem Konzept in 22.3.
- Infanterie und VTOLs, auch in der Risikobewertung. MegaMek hat Daten und Regeln dafür.

### 25.9 Versionsplan

| Version | Inhalt | Mechs |
|---|---|---|
| 2.0.1 (Patch) | 25.2 Treffertabellen, 25.3 Speicherort, 25.4 Folgen am Schuss, 25.11 Sichtlinie | keine |
| 2.1.0 (umgesetzt) | 25.1 Startmechs mit neuem Prolog, 25.5 Schadensschwelle, Lagerübersicht bei der Bergung | Hermes II, Vulcan, Firestarter, Longbow |
| 2.2.0 (umgesetzt) | 25.6 Rammen, Todessprung, Stürze aus der Höhe, Beil | Flea, Hatchetman, Grand Dragon, Cataphract |
| 2.3.0 (umgesetzt) | 25.13 Wassertiefen 1–3, Rumpfbruch, Seen | Falcon, Sentinel, Gladiator, Annihilator |
| 2.5.0 (umgesetzt) | 25.7 Gebäude, Stadtkarten, Attentat, Aufklärung, Halten | Hornet, Crab, Merlin, Striker |
| 3.0.0 (umgesetzt) | 25.8 Akt II, Infanterie, VTOLs | Imp, Hammerhands, Hunchback HBK-4P, Wolverine WVR-6K |

### 25.10 Offene Fragen

- Entschieden am 11.12.2026: Die Schwelle wird 15 + Tonnage ÷ 5 (25.5). „Stoß“ meint Rammen (25.6).

### 25.11 Sichtlinie in beide Richtungen (Fehler, umgesetzt in 2.0.1)

Der Fehler: Ein Fahrzeug hinter einem Hügel der Stufe 1 war nicht zu sehen, konnte aber dahinter hervor schießen.

Total Warfare, Line of Sight, S. 99–102:
- Mechs sind 2 Stufen hoch. Fahrzeuge und **liegende Mechs** sind 1 Stufe hoch.
- Gelände entlang der Sichtlinie verdeckt in drei Fällen:
  - es ist mindestens so hoch wie beide Einheiten,
  - es liegt direkt neben dem **Schützen** und ist mindestens so hoch wie er,
  - es liegt direkt neben dem **Ziel** und ist mindestens so hoch wie dieses.
- Die Sichtlinie gilt damit in beide Richtungen.

Umgesetzt:
- Die Prüfung neben dem Schützen fehlte und ist jetzt ergänzt. Ein Fahrzeug hinter einer Kante sieht nicht hinaus.
- Auch ein liegender Mech gilt als 1 Stufe hoch. Hinter einer Kante ist er verdeckt.
- Teildeckung gibt es nur für stehende Mechs und nur, wenn der Schütze nicht höher steht als das Ziel. Schießt man von oben, entfällt sie.
- Direkt benachbarte Einheiten sehen sich immer.

### 25.12 Patch 2.0.1 (umgesetzt 11.12.2026)

Umfang: 25.2, 25.3, 25.4 und 25.11. Gebaut: `build/bergungsrecht-2.0.1.apk`.

### 25.13 Wassertiefen und Kühlung (Frage vom 11.12.2026, umgesetzt in 2.3.0, siehe 28)

**Heute:**
- Es gibt nur eine Sorte Wasser, im Grunde Tiefe 1. Die Teiche liegen auf Stufe 0.
- Schon richtig nach Total Warfare umgesetzt:
  - Betreten kostet +1 Bewegungspunkt. In Wasser laufen (Laufen-Bewegung) geht nicht.
  - Pilotenprobe beim Betreten mit −1 (im Spiel −2).
  - Teildeckung für einen stehenden Mech im Wasser.
  - **Kühlung:** Wärmetauscher unter Wasser kühlen doppelt. Ein stehender Mech hat nur die Wärmetauscher in den Beinen unter Wasser, ein liegender alle. Höchstens +6 je Runde (Total Warfare, Kapitel Heat, Abschnitt Water).
- Fahrzeuge: Ketten und Räder können nicht ins Wasser, Luftkissen fahren darüber.

**Vorschlag nach Total Warfare:**
- **Tiefen 1 bis 3:** Seen mit flachem Rand und tiefer Mitte, Flüsse mit Tiefe 1. Der Grund liegt so viele Stufen tiefer, das Wasser verdeckt wie Gelände auf Höhe der Oberfläche.
- **Bewegung:**
  - Tiefe 2 und mehr kostet +3 Bewegungspunkte.
  - Pilotenprobe beim Betreten: Tiefe 1 −1, Tiefe 2 ±0, Tiefe 3 +1 (im Spiel doppelt).
  - Aus Tiefe 2 und mehr kann man nicht springen. Aus Tiefe 1 nur mit 3 Sprungpunkten und ohne die Düsen in den Beinen.
- **Kühlung:** Ab Tiefe 2, oder liegend ab Tiefe 1, ist der Mech ganz untergetaucht. Dann zählen alle Wärmetauscher doppelt, höchstens +6.
- **Untergetaucht kämpfen:**
  - Sicht nur zu anderen Untergetauchten.
  - In Tiefe 1 feuern nur die Beinwaffen nach unten. Waffen im Oberkörper treffen nur Oberkörper.
- **Rumpfbruch:** Jeder Treffer an einem untergetauchten Mech kann die Zone fluten (2W6 ≥ 10, also etwa 17 %; im Spiel W20 ≥ 18, also 15 %). Eine Zone ohne Panzerung ist sofort geflutet. In einer gefluteten Zone fallen alle Bauteile aus.
- Fahrzeuge bleiben außen vor. Wer ins tiefe Wasser gestoßen wird, stürzt (25.6).

Viel davon gilt nur in tiefem Wasser. Darum gehören Seen mit Tiefe 2–3 zur Kartenerzeugung, im Sumpf häufiger, in der Wüste nie.

### 25.14 Patch 2.0.2: Wischen statt Scrollbalken, Umgebung auf der Karte (umgesetzt 11.12.2026)

Gebaut: `build/bergungsrecht-2.0.2.apk`.

- **Wischen statt Scrollbalken** (`scripts/ui/touch_scroll.gd`):
  - Jede Liste lässt sich mit dem Finger scrollen, auch wenn der Finger auf einem Knopf liegt.
  - Ab 14 Pixeln Bewegung wird gescrollt, und der Knopf löst nicht aus. Ein kurzes Tippen bleibt ein Knopfdruck. Knöpfe, Pfad-Stationen und Zonen im Zonenschema lösen deshalb erst beim Loslassen aus.
  - Nach schnellem Wischen läuft die Liste mit Schwung nach.
  - Die Scrollbalken sind ausgeblendet. Beim Wischen zeigt ein schmaler Strich am Rand die Position. Am Rechner scrollt das Mausrad wie gewohnt.
  - Die Gefechtskarte behält ihr eigenes Verschieben und Zoomen.
  - Test: `tests/touch_scroll_test.gd`. Er braucht einen Bildschirm (Xvfb), weil Eingaben nur innerhalb des Fensters ankommen.
- **Umgebung auf der Karte:**
  - Oben auf der Gefechtskarte steht neben dem Umgebungssymbol eine kurze Beschreibung, z. B. „Nacht – Fernkampf +2, auf mittlere und weite Reichweite noch einmal +2.“
  - Die Karte beginnt unter diesem Streifen, damit die Beschreibung keine Einheiten verdeckt.
  - Antippen von Symbol oder Text zeigt die Erklärung groß.
  - Der Knopf „Alle zeigen“ ist nach unten rechts gewandert.


## 26. Version 2.1.0 (umgesetzt 11.12.2026)

### 26.1 Maras Mech: wechselnde Startmechs

- Nach „Karriere starten“ fragt das Spiel zuerst: „Welchen Mech fuhr Mara?“ Danach folgen Herkunft und Ausbildung.
- **Angebote:** 3 verschiedene Mechs aus allen Mechs mit 40–45 t. Das sind 9 Mechs:
  - 45 t: Phoenix Hawk PXH-1, Vindicator VND-1R, Blackjack BJ-1
  - 40 t: Cicada CDA-2A, Clint CLNT-2-3T, Assassin ASN-21, Whitworth WTH-1, Hermes II HER-2S, Vulcan VL-2T
- Die Angebote hängen am Karriere-Seed: gleicher Seed, gleiche Angebote. Sie haben einen eigenen Zufallsgenerator, der Pfad bleibt also gleich.
- Jede Angebotskarte zeigt Bild, Name, Klasse, Tonnage, Bewegung, Kühlung und Waffen. „Details“ öffnet das volle Datenblatt.
- **Ausgleich bei 40 t,** auf einer eigenen Seite:
  - Maras Notgroschen: +₡ 10.000
  - Maras Werkzeugkiste: +4 Ersatzteile und 1 t Munition je Waffentyp des Mechs. Ein Mech ohne Munitionswaffen (Cicada) bekommt stattdessen 16 Punkte Panzerungsschrott.
- **Einstellung „Startmech“** (Gruppe Start, nur unter „Eigene“ änderbar): 3 Angebote (Normal), Zufall (ein Angebot) oder Phoenix Hawk fest.
- **Texte:**
  - Herkunftstexte und Einleitung nennen den gewählten Mech (Platzhalter `{mech}`).
  - Neue Prologseite „Maras …“ nach „Mara Voss“. Für jeden der 9 Mechs gibt es einen eigenen Absatz: wie Mara ihn gefahren hat und was sie ihren Schützling gelehrt hat. Für spätere Mechs gibt es einen allgemeinen Text.
  - „Die Aschekrähen“ zeigt Maras Mech und nennt ihn.
- Spielstand v7 speichert `start_mech` und `start_offers`. Ältere Spielstände behalten den Phoenix Hawk.

### 26.2 Schadensschwelle der Pilotenprobe nach Tonnage

- Pilotenprobe ab **15 + Tonnage ÷ 5** Schaden in einer Phase, abgerundet (vorher fest 20). Beispiele: Locust 19, Phoenix Hawk 24, Hunchback 25, Atlas 35.
- Gilt in Karriere und Gefecht. Die Basis 15 ist unter „Eigene“ einstellbar (10–25, Gruppe Härte).
- Die Mechdetails zeigen die Schwelle, z. B. „Pilotenprobe ab 35 Schaden in einer Phase (15 + 100 t ÷ 5)“. Das Glossar „Pilotenprobe“ erklärt die Regel.

### 26.3 Lagerübersicht bei der Bergung (Wunsch des Nutzers)

- Die Bergungsseite zeigt unter „BERGUNG“ den Abschnitt **DEIN LAGER**:
  - Panzerungsschrott, Strukturteile und Ersatzteile
  - Munition je Typ
  - Teile im Lager, gleiche Teile zusammengefasst („2× Mittlerer Laser“)
- Rechts steht die Belegung („Lager 5,5/30 t“). „Ganzes Lager ansehen“ öffnet die volle Lagerliste mit Gewicht und Wert.

### 26.4 Neue Mechs und Flammenwerfer

- 4 neue Mechs aus TRO 3039, Technik von 3025, Werte nach den MegaMek-Dateien. Damit gibt es 57 Mechs.

| Mech | t | Bewegung | Bewaffnung | Panzerung |
|---|---|---|---|---|
| Hermes II HER-2S | 40 | 6/9/– | AK/5, Flammenwerfer, mittlerer Laser | 120 |
| Vulcan VL-2T | 40 | 6/9/6 | AK/2, mittlerer Laser, MG, Flammenwerfer | 80 |
| Firestarter FS9-H | 35 | 6/9/6 | 4 Flammenwerfer (einer hinten), 2 mittlere Laser, 2 MG | 88 |
| Longbow LGB-0W | 85 | 4/6/– | 2 LSR-20, 2 LSR-5, kleiner Laser | 144 |

- Hermes II und Vulcan kommen in den Pool der Startmechs.
- **Neue Waffe Flammenwerfer:** 2 Schaden, 3 Hitze, Reichweite 1/2/3, 1 Kritplatz, keine Munition. Am Schwarzmarkt kostet er ₡ 3.000.
- **Noch offen:** Der Flammenwerfer macht nur Schaden. Die Hitze-Variante aus Total Warfare (Hitze beim Ziel statt Schaden) und das Anzünden von Wald fehlen noch.


## 27. Version 2.2.0 (umgesetzt 12.12.2026)

Der Nutzer hat am 12.12.2026 entschieden, alle geplanten Versionen bis einschließlich 3.0.0 zu bauen. Jede Version bekommt ein eigenes APK.

### 27.1 Rammen (Total Warfare S. 148)

- Angebot im Nahkampf, wenn der Mech in dieser Runde **gegangen oder gelaufen** ist, **keine Waffe abgefeuert** hat und das Ziel **direkt vor ihm** steht (Blickrichtung der Beine, Torsodrehung zählt nicht).
- Weil die Waffen vor dem Nahkampf feuern, zeigt die Waffenphase einen Hinweis: „Rammen auf G1 möglich (30 Schaden, selbst 5, W20 ≥ 7): dafür jetzt keine Waffe abfeuern.“
- Ziel: ein stehender Mech, höchstens 1 Stufe Unterschied. Fahrzeuge und liegende Mechs lassen sich nicht rammen.
- **Zielwert:** Pilot des Angreifers plus Bewegung, Zielbewegung und Gelände, dazu der Unterschied der Steuern-Werte (Angreifer minus Ziel). Ein besserer Pilot zählt damit doppelt, wie in Total Warfare.
- **Schaden am Ziel:** Tonnage ÷ 10 × gelaufene Felder, aufgerundet, in 5er-Gruppen auf die normale Treffertabelle.
- **Schaden am Angreifer:** Zieltonnage ÷ 10, vorn.
- Das Ziel wird ein Feld zurückgedrängt, der Angreifer rückt nach. Beide machen eine Pilotenprobe +4 (Brettspiel +2).
- Daneben: nichts passiert.
- Je Ziel und Runde nur ein Rammen oder Todessprung. Wer selbst rammt oder springt, ist kein Ziel dafür.

### 27.2 Todessprung (Total Warfare S. 149)

- Angebot im Nahkampf, wenn der Mech in dieser Runde **gesprungen** ist und **keine Waffe abgefeuert** hat. Ziel im Nachbarfeld, auch liegend oder ein Fahrzeug.
- Die Sprungkraft muss über das Ziel reichen: Stufe des Zielfelds + 2 (stehender Mech) bzw. + 1, minus eigene Stufe.
- **Zielwert:** wie Rammen, aber ohne Geländezuschlag.
- **Schaden am Ziel:** Tonnage ÷ 10 × 3 in 5er-Gruppen auf die Schlagtabelle. Liegende Ziele: normale Tabelle, Heckspalte. Fahrzeuge: vordere Spalte.
- **Schaden am Springer:** Tonnage ÷ 5 auf die Tritttabelle (Beine).
- Das Ziel wird versetzt, der Springer landet in seinem Feld. Pilotenproben: Ziel +4, Springer +8.
- **Daneben:** Das Ziel weicht in ein freies Nachbarfeld aus. Der Springer landet im Zielfeld und stürzt wie aus 2 Stufen, immer auf den Rücken.

### 27.3 Versetzung und Stürze aus der Höhe (Total Warfare S. 151–152)

- Stoßen, Rammen und Todessprung versetzen das Ziel um ein Feld. Das ist jetzt eine gemeinsame Regel (`Combat._displace`).
- Hinauf geht es höchstens 2 Stufen, bei Fahrzeugen 1. Hinab geht es beliebig weit.
- Ab 2 Stufen hinab stürzt die Einheit: Schaden Tonnage ÷ 10 × (Stufen + 1). Die Pilotenprobe gegen Pilotenschaden bekommt +2 je Stufe. Auch ein liegender Mech nimmt den Sturzschaden.
- Fahrzeuge nehmen denselben Sturzschaden. In Gelände, das sie nicht befahren können, werden sie nicht versetzt.
- Ein besetztes Feld blockiert die Versetzung. Den Dominoeffekt aus Total Warfare gibt es noch nicht.

### 27.4 Beil

- Neues Bauteil „Beil“ im Arm (3 Kritplätze, Gewicht Tonnage ÷ 15).
- Angriff wie ein Faustschlag mit diesem Arm: Zielwert −2 (Brettspiel −1), Schaden Tonnage ÷ 5, gleiche Höhenregeln und Treffertabellen.
- Beil und Faustschlag schließen sich für denselben Arm aus. Die andere Hand darf zuschlagen.
- Braucht Unterarm und Hand. Ein zerstörter Oberarm kostet +4.
- Umbau: nur in einen Arm mit Unterarm und Hand, höchstens ein Beil je Arm. Bergbar und verkäuflich wie andere Teile.
- Vereinfachung: Das Beil belegt immer 3 Kritplätze, das Gewicht hängt aber vom Mech ab.

### 27.5 KI

- Die KI bewertet Rammen und Todessprung nach erwartetem Schaden minus eigenem Schaden und Sturzrisiko (eigene Pilotenprobe, beim Todessprung auch das Danebenspringen).
- Lohnt sich ein Rammangriff deutlich mehr als die Waffen (Faktor 1,5), feuert sie in dieser Runde nicht. Ihre Bewegung plant Rammangriffe noch nicht gezielt.
- Das Beil behandelt sie wie einen Faustschlag mit diesem Arm.

### 27.6 Neue Mechs

Mit diesen 4 Mechs gibt es 61. Der Hatchetman (45 t) ist auch Startmech; der Pool hat damit 10 Mechs, mit eigener Prologgeschichte.

| Mech | t | Bewegung | Bewaffnung | Panzerung |
|---|---|---|---|---|
| Flea FLE-4 | 20 | 6/9/– | großer Laser, 2 kleine Laser, Flammenwerfer hinten | 32 |
| Hatchetman HCT-3F | 45 | 4/6/4 | AK/10, 2 mittlere Laser, Beil | 104 |
| Grand Dragon DRG-1G | 60 | 5/8/– | PPK, LSR-10, 3 mittlere Laser (einer hinten) | 160 |
| Cataphract CTF-1X | 70 | 4/6/– | PPK, AK/10, 4 mittlere Laser (2 hinten) | 176 |

Werte nach den MegaMek-Dateien (TRO 3039). Grand Dragon und Cataphract erscheinen dort 3024 bzw. 3025.

## 28. Version 2.3.0 (umgesetzt 12.12.2026)

Umsetzung von 25.13 nach Total Warfare (Kapitel Movement, Abschnitt Water; Kapitel Combat, Underwater Combat; Kapitel Heat).

### 28.1 Wassertiefen und Karten

- Jedes Wasserfeld hat eine Tiefe von 1 bis 3. Die Karte zeigt tiefes Wasser dunkler und mit „T2“ bzw. „T3“. Die Feldbeschreibung nennt die Tiefe.
- Der Mech steht auf dem Grund: seine Höhe für Nahkampf und Rammen ist Stufe des Felds minus Tiefe.
- **Seen:** Die Kartenerzeugung legt Seen mit tiefer Mitte (Tiefe 2, zu 35 % Tiefe 3) und flachem Rand an. Im Sumpf 1–2 Seen, sonst in jeder zweiten Karte einer, in der Wüste nie. Seen haben einen eigenen Zufallsstrom, damit sich die übrigen Karten nicht ändern. Start- und Zielfelder bleiben frei.

### 28.2 Bewegung

- Tiefe 1 kostet +1 Bewegungspunkt, Tiefe 2 und 3 kosten +3. Laufen ins Wasser geht weiterhin nicht.
- Pilotenprobe beim Betreten: Tiefe 1 −2, Tiefe 2 ±0, Tiefe 3 +2 (Brettspiel −1/0/+1).
- Aus Tiefe 2 und mehr kann man nicht springen.
- Vereinfachung: Aus Tiefe 1 springt man normal. Die Brettspielregel (nur mit 3 Sprungpunkten, ohne die Düsen in den Beinen) fehlt noch.

### 28.3 Untergetaucht

- Ein Mech ist untergetaucht ab Tiefe 2 oder liegend ab Tiefe 1.
- Zwischen einem untergetauchten und einem nicht untergetauchten Mech gibt es weder Sicht noch Nahkampf. Untergetauchte können sich gegenseitig beschießen und schlagen.
- In Tiefe 1 feuern die Beinwaffen nicht („Waffe im Bein unter Wasser“).
- Vereinfachung: Die Regel, dass Waffen im Oberkörper nur den Oberkörper treffen, fehlt noch.
- Todessprung ist nicht möglich auf ein untergetauchtes Ziel oder aus Tiefe 2 und mehr.

### 28.4 Kühlung

- Stehend in Tiefe 1 kühlen die Wärmetauscher in den Beinen doppelt. Untergetaucht kühlen alle doppelt. Höchstens +6 je Runde, wie bisher.

### 28.5 Rumpfbruch

- Jeder Treffer an einer Zone unter Wasser (untergetaucht alle Zonen, in Tiefe 1 die Beine) kann sie fluten: W20 ≥ 18 (15 %, Brettspiel 2W6 ≥ 10).
- Eine Zone ohne Panzerung wird sofort geflutet.
- In einer gefluteten Zone fallen alle Bauteile aus. Ein Seitentorso nimmt den Arm mit, der Mitteltorso den Reaktor, der Kopf den Piloten. Das Protokoll meldet „⚠ Rumpfbruch“.
- Zu Beginn jedes Kampfs ist der Rumpfbruch vergessen. Zerstörte Bauteile bleiben zerstört und werden normal repariert.

### 28.6 Versetzung ins Wasser und KI

- Wer in Tiefe 2 oder mehr gestoßen, gerammt oder von einem Todessprung versetzt wird, stürzt. Wer in Tiefe 1 versetzt wird, macht eine Pilotenprobe.
- Fahrzeuge bleiben außen vor: Wassertiefe gilt für sie nicht. Ketten und Räder können ohnehin nicht ins Wasser.
- Die KI meidet tiefes Wasser. Bei viel Hitze nutzt sie es zum Kühlen.

### 28.7 Neue Mechs

Mit diesen 4 Mechs gibt es 65. Der Sentinel (40 t) ist auch Startmech. Der Pool hat damit 11 Mechs, mit eigener Prologgeschichte.

| Mech | t | Bewegung | Bewaffnung | Panzerung |
|---|---|---|---|---|
| Falcon FLC-4N | 30 | 6/9/6 | mittlerer Laser, 2 kleine Laser, 2 MG hinten | 96 |
| Sentinel STN-1S | 40 | 6/9/– | AK/2, KSR-4, kleiner Laser | 96 |
| Gladiator GLD-4R | 55 | 5/8/5 | PPK, KSR-6, 2 mittlere Laser | 152 |
| Annihilator ANH-1A | 100 | 2/3/– | 4 AK/10, 4 mittlere Laser | 200 |

Werte nach den MegaMek-Dateien. Alle vier erscheinen dort spätestens 3025.

## 29. Version 2.5.0 (umgesetzt 12.12.2026)

Umsetzung von 25.7. Gebäude nach Total Warfare (S. 166–179), vereinfacht.

### 29.1 Gebäude

- **Bauart und Festigkeit:** leicht 15, mittel 40, schwer 90, gehärtet 120 (Construction Factor). Höhe 1–3 Stufen, die Zahl steht auf dem Dach. Ein Balken unter dem Dach zeigt die verbleibende Festigkeit.
- **Sicht:** Ein Gebäude verdeckt wie ein Hügel seiner Höhe. Ein stehender Mech in einem Gebäude der Höhe 1 hat Teildeckung; Beintreffer gehen dann ins Gebäude.
- **Betreten:**
  - Kostet +1/+2/+3/+4 Bewegungspunkte, auch beim Laufen.
  - Jedes betretene Gebäude verlangt eine Pilotenprobe: Bauart +0/+2/+4/+10 (Brettspiel 0/+1/+2/+5), dazu die gelaufenen Felder (Brettspiel 3–4 Felder +1, 5–6 +2, 7–9 +3, ab 10 +4, im Spiel doppelt).
  - Misslingt die Probe, nimmt der Mech Festigkeit ÷ 10 Schaden von vorn. Er stürzt nicht.
  - Das Gebäude nimmt immer Tonnage ÷ 10 Schaden.
  - Per Sprung kommt man nicht hinein (es gibt keine Dächer). Hinausspringen geht.
  - Fahrzeuge fahren nicht in Gebäude.
- **Deckung:** Wer in einem Gebäude steht, dem fängt es je Treffer (jede 5er-Gruppe, jede Raketengruppe) Festigkeit ÷ 10 ab. Maßgeblich ist die Festigkeit zu Beginn der Phase. Der abgefangene Schaden trifft das Gebäude, erst nach allen Angriffen der Phase.
- **Einsturz bei Festigkeit 0:** Wer darin steht, nimmt Festigkeit zu Beginn der Phase ÷ 10 × (Höhe + 1) Schaden in 5er-Gruppen auf die Schlagtabelle. Das Feld wird zu Geröll.
- **Geröll:** +1 Bewegungspunkt und eine Pilotenprobe beim Betreten.
- **Nahkampf:** Keiner in ein Gebäude hinein oder aus ihm heraus. Versetzte Einheiten können nicht in ein Gebäude ausweichen.
- **Vereinfachungen:**
  - Einheiten stehen immer im Erdgeschoss; Dächer und obere Etagen gibt es nicht.
  - Jedes Feld ist ein eigenes Gebäude, es gibt keine Gebäude über mehrere Felder.
  - Auf leere Gebäude kann man noch nicht schießen.
  - Keine Keller.
- **KI:** Sie rechnet mit dem abgefangenen Schaden. Probe und Schaden beim Betreten zieht sie ab.

### 29.2 Stadtkarten

- Neue Umgebung **Stadt**, im Scharmützel wählbar und in der Karriere unter den widrigen Umgebungen.
- Straßen im Raster: Spalten 2, 7 und 12, Zeilen 4, 8 und 12. Straßen sind dunkelgrau.
- Dazwischen Blöcke: 62 % Gebäude (35 % leicht, 40 % mittel, 20 % schwer, 5 % gehärtet), dazu Parks mit lichtem Wald, Plätze und Geröll.
- Die Aufstellungsräume oben und unten sind Vorstadt mit wenig Wald. Alles liegt auf Stufe 0.

### 29.3 Sonderaufträge

- Kontrakte ab Reihe 2 sind zu 45 % ein Sonderauftrag, je zu gleichen Teilen. Die neue Einstellung „Anteil Sonderaufträge“ (Gruppe Gegner) regelt das von 0 bis 100 %.
- Vorschau und Besprechung nennen die Art. Die Besprechung erklärt die Siegbedingung. Alle Gegner auszuschalten gewinnt immer.
- **Attentat** (Belohnung ×1,1):
  - Der schwerste gegnerische Mech ist das Ziel, mit einem Piloten eine Stufe besser.
  - Auf der Karte trägt er ein rotes Fadenkreuz.
  - Ist er ausgeschaltet, ist der Kampf gewonnen. Die übrigen Gegner ziehen ab; geborgen wird, was zerstört ist.
- **Aufklärung** (Belohnung ×1,4, höchstens 1 Bergungsteil):
  - Drei markierte Felder (◇) in der gegnerischen Hälfte, links, Mitte und rechts.
  - Ein Feld ist erkundet, wenn eine eigene Einheit ihre Bewegung darauf oder daneben beendet. Dann wird es grün.
  - Danach muss eine Einheit an den eigenen Kartenrand unten. Dann ist der Kampf gewonnen.
- **Stellung halten** (Belohnung ×1,15):
  - Ein Gebiet aus 7 Feldern in der Kartenmitte, gelb markiert.
  - Ein Gegner mehr als sonst. Die zweite Hälfte der Gegner kommt erst in Runde 3, vom gegnerischen Rand.
  - Am Ende von Runde 6 muss eine eigene Einheit im Gebiet stehen.
  - Sonst ist der Auftrag gescheitert: keine Belohnung, keine Bergung, aber kein Game Over (wie ein Rückzug).
- Die Kopfzeile im Kampf zeigt den Stand des Auftrags.
- Konvoi schützen bleibt für später (25.7).

### 29.4 Neue Mechs

Mit diesen 4 Mechs gibt es 69. Keiner hat 40–45 t; der Pool der Startmechs bleibt bei 11.

| Mech | t | Bewegung | Bewaffnung | Panzerung |
|---|---|---|---|---|
| Hornet HNT-151 | 20 | 5/8/5 | LSR-5, mittlerer Laser, kleiner Laser | 64 |
| Crab CRB-20 | 50 | 5/8/– | 2 große Laser, mittlerer Laser, kleiner Laser (Kopf) | 144 |
| Merlin MLN-1A | 60 | 4/6/4 | PPK, LSR-5, 2 mittlere Laser, Flammenwerfer, MG | 168 |
| Striker STC-2C | 80 | 4/6/– | PPK, großer Laser, AK/5, 3 mittlere Laser (einer im Kopf) | 216 |

Werte nach den MegaMek-Dateien. Der Striker heißt im Spiel kurz „Striker STC“, damit er nicht mit dem Panzer Striker verwechselt wird.

## 30. Version 3.0.0 (umgesetzt 12.12.2026)

Umsetzung von 25.8: Infanterie und VTOL nach Total Warfare (vereinfacht), dazu Akt II nach dem Konzept in 22.3.

### 30.1 Infanterie

- Drei Züge aus dem Brettspiel-Standard: Schützenzug (28 Mann, Gewehre, zu Fuß 1 BP), Sprungzug (21 Mann, Lasergewehre, 1 BP, Sprung 3), motorisierter KSR-Zug (24 Mann, tragbare KSR, 3 BP).
- **Werte:** Die Struktur sind die Soldaten (eine Zone „Trupp“), keine Panzerung, keine Krits. Ein Zug ohne Soldaten ist aufgerieben.
- **Bewegung:** ohne Ausrichtung, in jede Richtung ohne Drehen. Kein Laufen. Höchstens 1 Stufe je Feld. Kein Wasser. Lichter Wald, Gebäude und Geröll kosten 2 BP, dichter Wald 3 BP (motorisiert gar nicht). Infanterie geht in Gebäude, ohne Pilotenprobe.
- **Angriff:** Clusterwurf auf 20, auf die Zugstärke umgerechnet, ergibt die treffenden Soldaten. Den Schaden liefert die Infantry Damage Table von Total Warfare (Gewehre 28 Mann → 11, Laser 21 → 6, KSR 24 → 11). Er wird in 2er-Gruppen verteilt. Reichweiten: Gewehre 1/2/3, Laser und KSR 2/4/6. Die eigene Bewegung ändert den Zielwert nicht.
- **Schaden gegen Infanterie** (Total Warfare, Non-Infantry Weapon Damage Against Infantry):
  - Direktfeuer: Schaden ÷ 10, aufgerundet.
  - Raketen: getroffene Raketen × Schaden ÷ 5.
  - MG 2W6, Flammenwerfer 4W6.
  - Im Freien (offenes Gelände, Straße, Geröll) doppelt, im Gebäude halb.
  - Infanterie gegen Infanterie: der Tabellenschaden direkt als Verluste.
- **Nahkampf:** Mechs treten Infanterie nur (Schaden ÷ 10). Alles andere, das Infanterie trifft (Einsturz, Sturz auf sie), zählt ebenfalls Schaden ÷ 10.
- **Bergung:** Infanterie hinterlässt nichts.
- **KI:** Infanterie sucht Deckung (Wald, Gebäude), weil sie dort weniger verliert.

### 30.2 VTOL

- Ferret (5 t, Marsch 15, MG) und Warrior H-7 (21 t, Marsch 9, AK/2 und KSR-4), Werte nach MegaMek (TRO 3039).
- **Bewegung:** 1 BP je Feld über alles (Wald, Wasser, Gebäude, Höhen). Kein Springen, kein Nahkampf.
- **Sicht:** Sichthöhe 3 über dem Boden. Wald zwischen Schütze und VTOL zählt nicht, Wald im Feld des VTOL auch nicht. Hügel und hohe Gebäude verdecken weiter.
- **Zielwert gegen ein VTOL:** „Ziel fliegt“ +2 (Brettspiel +1).
- **Treffer:** Fahrzeugtabellen. Die Turmspalte trifft den Rotor (Panzerung 2). Antriebstreffer entfallen. Ist der Rotor zerstört, stürzt das VTOL ab und gilt als zerstört.
- Vereinfachung: keine Flughöhen, keine Pflicht zur Bewegung, kein Absturzschaden für Einheiten darunter.

### 30.3 Gegner und Risiko

- **Kampfwert:** Infanterie und VTOL tragen einen Wert „power“ (Schützen 16, Sprungzug 16, KSR-Zug 22, Ferret 8, Warrior 26). Die Risikowertung rechnet mit ihm statt mit der Tonnage. Für die Übermacht zählen sie wie Fahrzeuge halb.
- **Akt I:** In Stadtkontrakten wird ein Fahrzeugplatz zu 35 % ein Infanteriezug. Sonst keine Infanterie und keine VTOL.
- **Akt II:** Fahrzeugplätze werden zu 30 % VTOL und zu 20 % Infanterie (in der Stadt 50 %).
- Im Scharmützel stehen beide in der Auswahl (Kennzeichen „VTOL“ und „Inf“, bei Infanterie die Mannstärke).

### 30.4 Akt II: Übergang und Wege

- Nach Ruks Fall öffnet sich **Ruks Logbuch** (3 Seiten). Das Varga-Konsortium hat den Überfall bezahlt, „Werkstatt Voss zuerst“. Varga hält Maras Schuldschein. Ruks Stellvertreter Brakk ist entkommen.
- **Folgen aus Akt I** in den Texten: ob Jory noch dabei ist, ob du an Maras Grab warst und ob du den verletzten Piraten gefangen hast.
- **Wahl des Wegs:**
  - **Für Varga arbeiten:** keine Zinsen mehr, die Raten bleiben, 25 % jeder Belohnung gehen direkt an Varga und tilgen die Schuld.
  - **Gegen Varga kämpfen:** keine Raten mehr (Löhne bleiben), Belohnungen +20 %, Brakk taucht auch in Kontrakten auf (ab Reihe 2, 25 %).
  - Man kann die Wahl aufschieben; der Speicherstand bleibt.
- Hangar, Truppe, Lager, Deck, Geld und Schulden gehen mit. Der Begegnungszähler beginnt neu.
- Ein altes Speicherformat lädt mit Akt 1.

### 30.5 Akt II: Pfad

- 12 Reihen wie in Akt I. Reihe 0 ist die **Landung auf Ostara**, ein Kontrakt.
- **Zwei Welten:** Ostara (Reihen 0–5; Wüste, Gebirge, Sturm, Nacht) und Valdris (Reihen 6–11; Stadt, Regen, Sumpf, Nacht). 60 % der Kämpfe haben die Umgebung der Welt.
- Die festen Werkstätten (Reihen 4 und 9) sind das **Landungsschiff**: Werkstatt und Markt zugleich.
- **Gegner:** Kampfkraft ×1,2, schwerster Gegner +20 t, mehr reguläre Piloten. Kontrakte bringen etwa 30 % mehr Grundlohn.
- Kein Bankbote mehr unter den Zufallsereignissen.
- **Feldzug** (30 % der Kontrakte ab Reihe 1, Symbol »): zwei Kämpfe hintereinander ohne Werkstatt. Bergung nach jedem Kampf, das Geld (×1,6) erst nach dem zweiten. Ein Rückzug beendet den Feldzug ohne Geld.
- **Maras Faden** (ein Ereignis je Akt II): Für ₡ 10.000 kaufst du Maras Notizen. „Maras Lektion“ wird zu „Maras Vermächtnis“ (alle Zielwerte −6, dazu 4 Kühlung). Hast du nur „Erinnerung an Mara“, wird sie zu „Maras Lektion“.

### 30.6 Vertragsverhandlung

- In Akt II für Kontrakte, Feldzüge und Elite-Kämpfe, in der Einsatzbesprechung.
- Drei Punkte, Start 1/1/1:
  - **Vorschuss:** je Punkt 12 % der Belohnung sofort beim Einsatz, auch bei Rückzug.
  - **Bergung:** je Punkt +1 ◆.
  - **Prämie:** je Punkt +15 % der Belohnung bei Sieg.
- Mit dem Einsatz ist der Vertrag unterschrieben.
- Kommandorecht und Transport aus KONZEPT 4 sind noch nicht dabei.

### 30.7 Brakk

- Ruks Stellvertreter führt jeden Elite-Kampf in Akt II an, als Veteran.
- **Er flieht**, sobald sein Mech unter halbe Stärke fällt (Zustand < 50 %). Er zählt dann als besiegt, bringt aber weder Erfahrung noch Bergung.
- Wird er vorher ausgeschaltet, ziehen ihn seine Leute aus dem Wrack. Sein Mech ist bergbar, er selbst kommt wieder.
- Jeder Auftritt bringt ihm einen besseren Mech: Shadow Hawk, Dragon, Thunderbolt, Warhammer.

### 30.8 Finale und Abschluss

- **Boss:** Brakk im Marauder mit voller Lanze (3 Mechs), dazu Verstärkung in Runde 3 (ein VTOL und ein Panzer). Der Kampf findet in der Stadt statt.
- Brakks Boss-Karte ist „Scharfschütze“; er flieht im Finale nicht. Ist er ausgeschaltet, flieht seine Lanze.
- Titel und Texte hängen vom Weg ab: „Vargas letzte Rechnung“ (Varga will Zeugen beseitigen) oder „Sturm auf Vargas Depot“.
- Nach dem Sieg ist Maras Schuldschein nichtig (Schulden 0). Die Seite **Karriere abgeschlossen** erzählt das Ende des gewählten Wegs. Danach wird der Speicherstand gelöscht.
- Offen für später: Metaebene über mehrere Karrieren (Legenden, freigeschaltete Herkünfte), eine dritte Welt.

### 30.9 Neue Mechs

Mit diesen 4 Mechs gibt es 73. Zwei sind Varianten bestehender Chassis (Regel seit 2.1.0).

| Mech | t | Bewegung | Bewaffnung | Panzerung |
|---|---|---|---|---|
| Hunchback HBK-4P | 50 | 4/6/– | 8 mittlere Laser, kleiner Laser (Kopf), 23 Wärmetauscher | 160 |
| Wolverine WVR-6K | 55 | 5/8/– | großer, mittlerer und kleiner Laser im Arm, mittlerer Laser (Kopf), KSR-6 | 184 |
| Hammerhands HMH-3D | 75 | 3/5/3 | 2 AK/10, 2 mittlere Laser, KSR-6 | 184 |
| Imp IMP-2E | 100 | 3/5/– | 2 PPK, LSR-15, 5 mittlere Laser, 30 Wärmetauscher | 288 |

Werte nach den MegaMek-Dateien (Rules Level 1).

## 31. Roadmap nach 3.0.0 (Entwurf 12.12.2026, aus `features.md` und `kampagnen idee.md`)

### 31.1 Story über fünf Akte

Der Nutzer hat am 12.12.2026 den Verlauf der ganzen Kampagne skizziert. Er gibt den Rahmen für alle weiteren Akte vor.

| Akt | Titel | Inhalt | Stand |
|---|---|---|---|
| 1 | Vom Nebencharakter zum Hauptcharakter | Durch einen tragischen Unfall übernimmt der frühere Schüler Maras Mech und jagt ihren Mörder auf einem Rachefeldzug. | umgesetzt (Ruk) |
| 2 | Die Folgen der Rache | Die Söldnergruppe jagt ein paar Jahre lang die Hintermänner. | umgesetzt in 3.0.0 (Varga, Brakk); Anpassungen siehe 31.2 |
| 3 | Für die Zukunft | Die Rache hat nicht befriedigt. Der Held will eine Zukunft für sich und seine Truppe schaffen. Am Ende setzt er sich zur Ruhe. | neu |
| 4 | Clan-Invasion | Die Clan-Invasion (3050) zwingt den Helden zurück in den Dienst, mit einem wählbaren Teil der alten Truppe. Die Clan-Mechs sind fremdartig und überlegen. | neu, braucht Clan-Technik |
| 5 | Für die Ehre | Eigentlich ist das Leben als MechKrieger vorbei, doch die Heimatwelt muss verteidigt werden: ein letztes Gefecht. | neu |
| Ende | Ein Ruhestand als Held | Epilog | neu |

### 31.2 Anpassungen an Akt 1 und Akt 2

- **Akt 1:** passt zur Skizze. Der Prolog betont stärker, dass der Lehrling vom Nebencharakter zur Hauptfigur wird. Maras Tod bleibt der Überfall der Aschekrähen; als „Mörder“ jagt der Held Ruk.
- **Akt 2:** inhaltlich passend (Hintermann Varga, Stellvertreter Brakk). Neu wäre:
  - ein **Zeitsprung** von einigen Jahren zwischen Akt 1 und Akt 2, mit einer Seite „Einige Jahre später“;
  - die Truppe bekommt einen **Namen** (Wahl beim Übergang) und tritt als Söldnergruppe auf;
  - die Jagd zieht sich über mehrere Welten. Heute sind es zwei (Ostara, Valdris); eine dritte Welt ist schon als Erweiterung vorgesehen (30.8).

### 31.3 Akt 3: Für die Zukunft (Vorschlag)

- Die Truppe baut sich eine **Heimatbasis** auf, z. B. auf Hesper IV rund um die Werkstatt Voss: Ausbaustufen (Hangar, Werkstatt, Kaserne, Lager), die über Akt 3 hinaus bestehen.
- Langfristige Verträge statt Einzelaufträge: Garnisonsdienst, Schutzverträge, Ruf bei Auftraggebern.
- Nachwuchs: junge Piloten ausbilden, die später die Truppe führen können.
- **Ende von Akt 3:** Der Held setzt sich zur Ruhe. Was er hinterlässt (Basis, Truppe, Ruf), bestimmt den Start von Akt 4.

### 31.4 Frühere Planung zur Clan-Invasion

> Seit 3.15.2 gilt Abschnitt 49.4. Die Invasion beginnt bereits in Akt III. Die folgenden Ideen stammen aus dem früheren Entwurf für Akt IV.

- Zeitsprung bis 3050. Der Held ist älter. Seine Werte könnten leicht sinken; seine Erfahrung bleibt als Taktik.
- Er wählt, wer aus der alten Truppe mitkommt (Piloten, Mechs, Personal). Das ist die „auswählbare“ Truppe aus der Skizze.
- Clan-Mechs als Gegner: Doppelwärmetauscher, ER-Waffen, Clan-Ausrüstung, Binärsterne statt Lanzen, Bieten der Clans.
- **Widerspruch zur Regel „nur Innere Sphäre bis 3025, Clans als Addon“** (Mech-Regel seit 0.6.0): Akt 4 braucht genau dieses Addon. Siehe 31.8, Frage 1.
- Auch die Innere Sphäre hat um 3050 neue Technik (Star-League-Wiederentdeckungen). Sie gehört in dasselbe Addon.

### 31.5 Akt 5 und Ende (Vorschlag)

- **Akt 5, Für die Ehre:** kurzer Akt auf der Heimatwelt. Verteidigung von Basis und Bevölkerung, mehrteilige Einsätze (Feldzüge wie in Akt 2), ein Finale gegen eine Clan-Übermacht.
- **Ende:** Epilog mit Rückblick: Mara, Ruk, Varga und Brakk, die Truppe, die gefallenen Piloten, Siege. Der Ruhestand als Held schließt die Karriere ab.

### 31.6 Neue Funktionen aus `features.md`

Der ausgearbeitete Umsetzungsplan steht in 32.2. `features.md` wurde danach geleert (16.12.2026).


1. **Tutorial:** ein großes Tutorial zu Oberfläche und Hauptfunktionen.
   - Beim ersten Start wird gefragt, ob es laufen soll. In den Einstellungen lässt es sich ab- und wieder anschalten.
   - Inhalt: Bewegung, Zielwerte, Waffenwahl, Karten, Bericht, Pfad, Werkstatt, Bergung, Lanze.
   - Am besten als geführte Hinweise im echten Spiel (Pfeil auf den Knopf, kurzer Text), nicht als eigene Lernkarte.
2. **Roguelike-Metaebene über mehrere Karrieren** (deckt sich mit KONZEPT 8.1 und dem offenen Punkt in 30.8):
   - Verbesserungen im Konto, die künftige Karrieren leichter machen: z. B. freigeschaltete Herkünfte, Startkarten, Startmechs, Startvorräte, Legenden gefallener Piloten.
   - Dafür wird die Grundschwierigkeit wieder angehoben.
   - Der Fortschritt wird getrennt vom Karriere-Speicherstand gespeichert und überlebt Game Over.
3. **Grafischer Rundenablauf:** Ergebnisse und Folgen des Schlachtberichts auf der Karte sichtbar machen.
   - Schüsse als Linien oder Leuchtspur, Treffer und Schaden als Zahlen am Ziel, zerstörte Zonen, Stürze, Explosionen.
   - Schritt für Schritt abspielbar, im Takt der Berichtsseiten. Überspringbar.
4. **Neuen Zug erst nach dem Bericht zeigen:** Gewinnt die eigene Seite die Initiative, zieht der Gegner zuerst. Seine Bewegung wird erst ausgeführt und angezeigt, wenn der Schlachtbericht geschlossen ist. Bisher sieht man die neue Lage schon unter dem Bericht.

### 31.7 Versionsplan (Vorschlag)

Überholt seit 16.12.2026: Der gültige Plan steht in 32.4.


| Version | Inhalt | Mechs |
|---|---|---|
| 3.0.1 (Patch, umgesetzt) | neue Mechbilder des Nutzers für 49 Mechs (siehe 31.9) | keine |
| 3.0.2 (Patch) | 31.6 Nr. 4: neuer Zug erst nach dem Bericht | keine |
| 3.1.0 | 31.6 Nr. 1: Tutorial (abschaltbar) | 4 neue |
| 3.2.0 | 31.6 Nr. 3: grafischer Rundenablauf | 4 neue |
| 3.5.0 | 31.6 Nr. 2: Metaebene über Karrieren, höhere Grundschwierigkeit; 31.2 Zeitsprung und Truppenname | 4 neue |
| 4.0.0 | 31.3 Akt 3 „Für die Zukunft“ mit Heimatbasis und Ruhestand | 4 neue |
| 5.0.0 | 31.4 Akt 4 nach Beginn der Invasion in Akt III | Auswahl offen |
| 5.5.0 | 31.5 Akt 5 „Für die Ehre“, Ende und Epilog | 4 neue |

Die ursprüngliche Regel für neue Mechs wurde in [Abschnitt 49.4](#494-weitere-planung-bis-akt-iii) durch vier gemischte Einheiten pro Version ersetzt.

### 31.8 Offene Fragen an den Nutzer

1. **Clans** (überholt, siehe 49.4). Bisher galt „Clans und Technik nach 3025 nur als Addon“. Soll Akt 4 dieses Addon sein (Teil des Hauptspiels ab 5.0.0), oder bleibt Akt 4 ein eigenes, abschaltbares Addon?
2. **Zeitsprünge:** Akt 2 einige Jahre nach Akt 1, Akt 4 im Jahr 3050. Sollen Piloten altern (Werte sinken, Erfahrung bleibt)?
3. **Ruhestand am Ende von Akt 3:** Spielt man in Akt 4 wieder denselben Helden (so die Skizze), und was kommt von Basis, Mechs und Truppe mit?
4. **Metaebene:** Was soll freigeschaltet werden, und wie stark soll die Grundschwierigkeit dafür steigen?
5. **Tutorial:** Geführte Hinweise im echten Spiel oder ein eigenes Übungsgefecht?

### 31.9 Patch 3.0.1 (umgesetzt 12.12.2026)

- Der Nutzer hat neue, detaillierte Bilder für 49 Mechs geliefert (`assets/mechs`, quadratisch 660 × 660).
- Vier Dateien hießen anders als im Spiel und wurden umbenannt: `king-crab` → `kingcrab`, `phoenix-hawk` → `phoenixhawk`, `shadow-hawk` → `shadowhawk`, `wespe` → `wasp`.
- Keine Regeländerung, keine neuen Mechs. Gebaut: `build/bergungsrecht-3.0.1.apk`.

## 32. Umsetzungsplan nach 3.0.1 (16.12.2026)

Grundlage: die vier Punkte aus `features.md` (31.6) und zwei Protokolle des Nutzers mit Version 3.0.1 auf dem Nokia X20, beide auf „Normal“:

- **Lauf A, 14./15.12.:** Hatchetman, Deserteur. Game Over in Reihe 7 nach 4 Siegen: Reaktor zweimal getroffen, Hitze nicht mehr abbaubar, Pilot 3 Runden bewusstlos.
- **Lauf B, 15.12.:** Phoenix Hawk, Deserteur. Game Over in Reihe 11 nach 5 Siegen: Kopftreffer mit abgerissenem Kopf im Kampf gegen den Crab, also Pilot tot. Der Crab fiel in derselben Phase, der Auftrag war gewonnen.
- Danach hat der Nutzer eine Karriere auf „Leicht“ begonnen.

### 32.1 Befunde aus den Protokollen

**Fehler**

| Nr. | Befund | Beleg | Lösung |
|---|---|---|---|
| P1 | Nach einem App-Neustart mitten im Kampf beginnt der Kampf neu: neuer Kampf-Seed, neue Karte, alle Schäden aus dem abgebrochenen Kampf sind weg. Damit lässt sich jeder verlorene Kampf wiederholen. | Lauf A: Der Hatchetman war bereits kampfunfähig (21:37). Am nächsten Morgen startete derselbe Auftrag frisch mit einem anderen Seed und wurde gewonnen. | Den Kampfstand zu Beginn jeder Phase speichern und beim Fortsetzen genau dort weitermachen. Dafür bekommen `Combat` und `HexMap` je ein `to_dict`/`from_dict`. Siehe Frage 32.5 Nr. 1. |
| P2 | Die Statuszeile zeigt beim Fortsetzen „Reihe 6/12“, vorher stand dort „Reihe 5/12“, obwohl dieselbe Station gespielt wird. Grund: `log_state` zählt die betretene Station schon mit. | Lauf A, 21:33 bzw. 09:19 | Die Reihe der aktuellen Station ausgeben, nicht `visited.size()`. |
| P3 | Wird während der Bewegung eine Karte gespielt, gehen die gewählte Bewegungsart und das Zielfeld verloren. Man muss beides neu antippen. | Haken schlagen (beide Läufe), Abfangen, Vollgas (Lauf B) | Auswahl behalten, Reichweite neu berechnen und das Zielfeld nur verwerfen, wenn es nicht mehr erreichbar ist. |
| P4 | Bei „Vollgas“ ist nicht klar, dass die Karte nur beim Laufen wirkt. Der Nutzer öffnete sie beim Gehen und ging zurück. | Lauf B, 19:48–19:49 | Beim Spielen von Vollgas automatisch Laufen wählen. Ist das nicht möglich, den Grund im Kartenfenster nennen. |
| P5 | Im Protokoll steht bei der neuen Aktionskarte nur „Nehmen“, nicht welche Karte. | beide Läufe | Den Kartennamen mitschreiben. |

**Gegner-KI**

| Nr. | Befund | Beleg | Lösung |
|---|---|---|---|
| K1 | Bei „Stellung halten“ greifen die Gegner das Gebiet nicht an. In Runde 5 und 6 bleiben alle stehen oder schießen nicht. Der Auftrag war gewonnen, ohne dass ein Gegner fiel. | Lauf B, „Siedlung verteidigen“ | Im Auftrag „Stellung halten“ bekommt die KI ein Ziel: Sie zieht ins Gebiet oder auf Sichtlinie dazu und greift bevorzugt Einheiten im Gebiet an. In Runde 5 und 6 nimmt sie dafür mehr Risiko in Kauf. |
| K2 | Fahrzeuge bleiben über viele Runden stehen und greifen nicht an, auch gegen einen abgeschalteten Mech. | Lauf A: Pegasus in Zug 8–14. Lauf B: Scorpion. | Prüfen, ob Sichtlinie, Munition oder Bewegungsbewertung die Ursache sind. Danach im KI-Test eine Regel: Ein Fahrzeug mit Waffen und Bewegung, das 2 Runden lang kein Ziel hat, rückt vor. |

**Ablauf und Balance**

| Nr. | Befund | Beleg | Lösung |
|---|---|---|---|
| B1 | Jorys UrbanMech kommt nach dem ersten Kampf so zerstört an (55 % bzw. 25 %, Mitteltorso weg), dass er unterwegs nicht zu reparieren ist und auch in der Werkstatt zu teuer bleibt. Jory sitzt den halben Akt ohne Mech herum. | Lauf A: nie repariert. Lauf B: in Reihe 9 verkauft. | Werkstatt Voss flickt den UrbanMech nach dem Prolog-Kampf kostenlos bis zur Einsatzbereitschaft, ohne Panzerung. Das passt zur Geschichte: Jory ergibt sich, Voss hilft. |
| B2 | Ein freier Pilot wird nicht angeboten. Der einsatzbereite Commando hatte keinen Piloten, weil Jory im kaputten UrbanMech saß. Antippen von ✗ meldete nur „Kein freier Pilot“. | Lauf B, Elite-Kontrakt 19:36: allein in den Kampf | Piloten nicht einsatzbereiter Mechs gelten als frei. Die Einsatzbesprechung schlägt vor: „Jory Kast sitzt im kaputten UrbanMech. In den Commando setzen?“ Mit einem Tipp ist er umgesetzt. |
| B3 | Bergungsrecht verfällt, wenn nichts zu bergen ist. Bei „Stellung halten“ ziehen die Gegner ab, ◆ 3 blieben ungenutzt. | Lauf B, 16:54 | Jedes ungenutzte ◆ zum angezeigten Tauschpreis („je ◆ weniger +₡ …“) auszahlen, auch wenn der Spieler freiwillig weniger nimmt. |
| B4 | Reaktortreffer: 2 Treffer bringen +10 Hitze je Runde. Bei 9 Kühlung schaltet der Mech auch im Stehen ab. Das ist regelgerecht (TW), aber man sieht es nicht kommen. | Lauf A, Zug 6–14 | Im Mech-Panel „Reaktor 2/3: +10 Hitze je Runde“ und den erwarteten Hitzestand der nächsten Runde anzeigen. Ab „Abschalten droht jede Runde“ einen Hinweis auf Rückzug geben. |
| B5 | Das Geld ist sehr knapp. Nach jeder Werkstatt blieben ₡ 400 bzw. ₡ 650. In Lauf A ging der Hatchetman mit 64 % in einen Kampf mit Risiko ●●●●○. Beide Läufe auf „Normal“ endeten vor dem Boss. | beide Läufe | Jetzt keine Zahlen ändern. Die Grundwerte werden in 3.5.0 zusammen mit der Metaebene neu eingestellt (32.2 F2). Bis dahin helfen B1–B3, die genau diese Engpässe treffen. |

Bestätigt hat sich außerdem Feature 4: In jedem Zug, in dem der Gegner die Initiative verliert, steht seine neue Bewegung im Protokoll vor dem ersten „Weiter ›“ des Berichts.

### 32.2 Umsetzungsplan der vier Funktionen

**F4 · Neuer Zug erst nach dem Bericht (3.0.2)**

- **Ursache:** `Combat._advance()` beginnt nach dem Hitzeschritt sofort den neuen Zug und lässt die Gegner, die zuerst ziehen, gleich laufen. Die Oberfläche zeigt den Bericht erst danach.
- **Kern (`combat.gd`):**
  - Neue Variable `hold_for_report`. Beginnt ein neuer Zug, während ein Bericht ansteht (`resolved_since_input`) und mindestens eine Seite menschlich ist, hält `_advance()` vor der ersten KI-Bewegung an.
  - Neue Funktion `release_hold()` setzt die Variable zurück und ruft `_advance()` auf.
  - KI gegen KI, die Simulation und die Tests halten nie an.
- **Oberfläche (`main.gd`):**
  - Beim Schließen des Berichts mit OK `combat.release_hold()` aufrufen, danach `_after_action()`.
  - Sind die Berichte in den Einstellungen aus, sofort freigeben.
  - Die Initiative-Zeile des neuen Zugs darf schon im Bericht stehen, die Bewegungen erst danach.
- **Tests:**
  - Im Kampf mit menschlicher Seite steht vor `release_hold()` keine Gegnerbewegung des neuen Zugs im Protokoll, danach schon.
  - KI gegen KI läuft unverändert durch.
  - Der Rauchtest spielt Gefechte mit Bericht an und aus.

**F1 · Tutorial (3.1.0)**

- **Form:** geführte Hinweise im echten Spiel, kein eigenes Übungsgefecht. Der feste erste Kampf gegen den UrbanMech ist dafür schon ideal. (Vorschlag zu 31.8 Frage 5.)
- **Einschalten:**
  - Beim ersten Start fragt das Spiel „Tutorial anzeigen?“ (Ja / Nein).
  - In den Einstellungen gibt es „Tutorial: An / Aus“ und „Tutorial neu starten“.
  - Gespeichert wird in `user://settings.cfg`, zusammen mit den Schritten, die schon gesehen wurden.
- **Technik:**
  - Neue Datei `scripts/ui/tutorial.gd`: Das Overlay dunkelt den Bildschirm ab und lässt einen Knopf ausgespart. Dazu kommen ein Textkasten und die Knöpfe „Verstanden“ und „Tutorial beenden“.
  - Die Schritte sind Daten: ID, Bildschirm oder Auslöser, Name des Ziel-Knopfs, Text.
  - Jeder Schritt erscheint einmal, beim ersten Erreichen der Stelle.
- **Schritte (etwa 20):**
  - Hauptmenü und Karriere: Schwierigkeit, Maras Mech, Herkunft, Ausbildung.
  - Pfad: Stationen, Risiko, Rate und Schulden, Feldreparatur.
  - Einsatzbesprechung: Gegner, Umgebung, Lanze und Piloten.
  - Gefecht:
    - Einheit wählen, Bewegungsart und Zielfeld, Blickrichtung.
    - Zielwert und Prozent, Waffen wählen, Torsodrehung.
    - Aktionskarten, Bericht, Nahkampf, Hitze, Rückzug.
  - Danach: Bergung mit ◆, Lager, Werkstatt (Reparatur nach Zonen, Umbau), Truppe und XP, Schwarzmarkt.
- **Tests:** Der Rauchtest läuft einmal mit Tutorial an (jeder Schritt erscheint und lässt sich schließen) und einmal mit Tutorial aus. Dazu Screenshots von 4 Schritten.

**F3 · Grafischer Rundenablauf (3.2.0)**

- **Kern:** `Combat` schreibt neben den Textzeilen eine Ereignisliste `events`, ohne UI-Code:
  - Felder: Art, Quelle, Ziel, Waffe, Zone, Schaden, Wurf, Zielwert.
  - Arten: Schuss, Treffer, Fehlschuss, Krit, Zone zerstört, Sturz, Munitionsexplosion, Abschalten, Einheit fällt, Gebäudeschaden.
  - Je Ereignis außerdem die Berichtsseite, zu der es gehört.
- **Oberfläche (`hex_view.gd`, `main.gd`):**
  - Schuss als Linie vom Schützen zum Ziel. Laser rot, Autokanone und MG gelb, Raketen als mehrere kurze Striche. Fehlschüsse enden neben dem Ziel.
  - Schadenszahl schwebt über dem Ziel. Die getroffene Zone blinkt im Zonenschema. Zerstörte Einheit, Sturz und Explosion bekommen ein kurzes Symbol.
  - Abgespielt wird im Takt der Berichtsseiten: Jede Seite spielt ihre Ereignisse auf der Karte ab, die Karte rückt dafür ins Bild. Tippen überspringt.
  - Einstellung „Animationen: An / Schnell / Aus“.
- **Tests:**
  - Die Summe der Schadensereignisse je Einheit ist gleich dem verbuchten Schaden. Jedes Ereignis hat eine gültige Quelle und ein gültiges Ziel.
  - Rauchtest mit Animationen aus und auf „Schnell“.
  - Screenshots mitten im Abspielen.

**F2 · Metaebene über mehrere Karrieren (3.5.0)**

- **Speicherung:** eigene Datei `user://meta.cfg`. Sie ist getrennt vom Karriere-Speicherstand und übersteht Game Over und neue Karrieren.
- **Währung „Ruf“:** nach jedem Lauf, auch nach Game Over.
  - Sie richtet sich nach erreichter Reihe, besiegten Gegnern, Elite- und Bosssiegen und abgeschlossenen Akten.
  - Auf „Leicht“ gibt es weniger Ruf, auf „Hart“ mehr.
- **Freischaltungen (Vorschlag, je einmal kaufbar, in Stufen):**
  - **Start:** +20 Panzerungsschrott und +5 Strukturteile, ein vierter Startmech im Angebot, eine Wunschkarte im Startdeck.
  - **Herkünfte:** zwei neue Herkünfte, z. B. „Söldnerkind“ und „Techniker der Hausgarde“.
  - **Personal:** Jory startet als Regulär. Der erste Techniker kostet keinen Lohn.
  - **Werkstatt:** Feldreparatur kostet das 1,8-fache statt das 2-fache. +10 t Lager.
  - **Legenden:** Gefallene Hauptpiloten werden in einer Ehrenhalle genannt. Jeder bringt der nächsten Karriere einmalig +1 XP.
- **Schwierigkeit:** Die Grundwerte von „Normal“ werden mit 3.5.0 angehoben (Gegnerbudget, Rate). Die Freischaltungen gleichen das aus, ein voll ausgebautes Konto liegt etwas über dem heutigen „Normal“. Die genauen Werte stellt eine Simulation über viele Läufe ein (wie die KI-Tests).
- **Gleiche Version, aus 31.2:** Zeitsprung zwischen Akt 1 und 2 und ein Name für die Truppe.
- **Tests:** `meta.cfg` übersteht Game Over. Freischaltungen wirken beim Karrierestart. Alte Speicherstände laden ohne `meta.cfg`.

### 32.3 Mechbilder ab sofort

- **Entscheidung des Nutzers vom 16.12.2026:** Neue Mechs bekommen kein eigenes Bild mehr von Claude, sondern ein generisches Token. Die richtigen Bilder liefert der Nutzer nach.
- **Umsetzung in 3.0.2:**
  - Neues generisches Token `assets/mechs/_generic.svg`, ein neutraler Mech-Umriss.
  - Neue Funktion `Defs.mech_image(id)` (umgesetzt in 3.0.2): Sie gibt den Pfad `assets/mechs/<id>.svg` zurück, wenn die Datei da ist, sonst das Token. Die Oberfläche lädt das Bild, der Spielkern bleibt ohne Texturen.
  - Alle neun Stellen, die heute Mechbilder direkt laden, nutzen diese Funktion: `hex_view`, `career_ui` und `main`.
  - Danach genügt es, eine Datei `<id>.svg` abzulegen und `--import` laufen zu lassen. Eine Codeänderung ist nicht nötig.
- **Noch im alten, einfachen Stil (24 Mechs):** mongoose, hoplite, ostsol, cyclops, hermes2, vulcan, hornet, crab, merlin, strikermech, hunchback4p, wolverine6k, hammerhands, imp, falcon, sentinel, gladiator, annihilator, flea, hatchetman, granddragon, cataphract, firestarter, longbow.
- **Ebenfalls noch alt:** alle 14 Bilder in `assets/vehicles`.

### 32.4 Versionsplan (ersetzt 31.7)

| Version | Inhalt | Mechs |
|---|---|---|
| 3.0.2 (Patch) | F4; P2–P5; K1, K2; B1–B4; generisches Token (32.3) | keine |
| 3.1.0 | F1 Tutorial; P1 Kampfstand speichern | 4 neue (Token) |
| 3.2.0 | F3 grafischer Rundenablauf | 4 neue (Token) |
| 3.3.0 (umgesetzt) | 37/38: Werkstatt mit Handel (F5), Mechmarkt mit Ruf (F6), kostenloser Umbau (F7) | Stinger 3G, Phoenix Hawk 1K, Thunderbolt 5SE, Marauder 3D (Token) |
| 3.4.0 (umgesetzt) | 33.4/39: Notausstieg, Hitzevorschau, Bonusziele, Chronik, Vibration, Bestätigungen | Commando 1B, Hunchback 4H, Dragon 1C, Atlas RS (Token) |
| 3.5.0 (umgesetzt) | 40: F2 Metaebene (Ehrenhalle) und neue Grundschwierigkeit (B5); Zeitsprung und Truppenname (31.2) | Locust 1E, Centurion AL, Catapult C4, Banshee 3E (Token) |
| 3.5.1 (Patch) | in 3.7.0 aufgegangen: F9, F10, F11 und der Zeitsprung-Text (41) | – |
| 3.6.0 | übersprungen; die geplanten Inhalte stehen jetzt bei 3.8.0 | – |
| 3.7.0 (umgesetzt) | 43: N1 Zug zurücknehmen (Ehrenhalle), N2 Zwangsrückzug, N4 Ehrentaten, N6 Rufnamen und kompakter Bericht; dazu F9–F11 aus 41 | Spider 5K, Trebuchet 5J, Orion 1V, Stalker 3H (Token) |
| 3.8.0 | übersprungen; die Inhalte stehen jetzt bei 3.10.0 | – |
| 3.9.0 (umgesetzt) | 44: N5 Erzfeinde (gut gekennzeichnet, Kopfgeld und Trophäe beim zweiten Sieg), N11 Feuer und Rauch; Feldreparatur entfällt, repariert wird über den Hangar | Javelin 10F, Wolverine 6M, Warhammer 6K, Victor 9A (Token) |
| 3.10.0 (umgesetzt) | 45: Hauptmenü als Büro-Szene (F8); R1 Pilotenmerkmale und Moral mit N3 gezielter Schuss als Pilotenfähigkeit; R2 Verletzungen mit Ausfallzeit; Banshee 3Q statt der doppelten 3E | Panther 8Z, Shadow Hawk 2K, Archer 2K, Charger 1L (Token) |
| 3.10.2 (Hotfix) | Einstellungen scrollbar; lange Menüseiten scrollen automatisch (45.11) | – |
| 3.10.1 (Hotfix) | Bilder des Nutzers für die 32 Varianten mit Token (alle 105 Mechs mit eigenem Bild) | – |
| 3.11.0 | übersprungen; alles aus 47 kam zusammen in 3.12.0 | – |
| 3.12.0 (umgesetzt) | 48: alle Punkte aus 47 (Ehrenbaum, Initiative mit Banner und Zugfolge, Karten für die ganze Lanze, Balancing Akt II, Hangar neu, Umbau jederzeit, Schrott in einem Posten, Zonen sofort gegen Ersatzteile), N9 Mech-Kodex, N10 Wappen | Commando 1D, Centurion AH, Quickdraw 5A, Crusader 3K (Token) |
| 4.0.0 | Akt 3 „Für die Zukunft“ nach 46 (Heimatbasis, Langzeitverträge mit Auswahl auf einer kleinen Sternenkarte, Nachwuchs, Finale gegen den Überfall eines großen Hauses, Ruhestand mit Vermächtnis) | 4 neue (Token) |
| 5.0.0 | Akt 4 nach Beginn der Invasion in Akt III | Auswahl offen |
| 5.5.0 | Akt 5 „Für die Ehre“, Ende und Epilog (31.5) | 4 neue (Token) |

### 32.5 Offene Fragen an den Nutzer

**Entschieden am 16.12.2026:** (1) Der Kampf läuft beim Fortsetzen weiter. (2) Voss repariert den UrbanMech kostenlos. Bau bis einschließlich 3.2.0 freigegeben.

1. **Abbruch mitten im Kampf (P1):**
   - Vorschlag: Der Kampf geht beim Fortsetzen genau an der Stelle weiter.
   - Alternative: Ein abgebrochener Kampf zählt als Rückzug mit dem Schaden, den die Mechs bis dahin hatten.
2. **Kostenloser UrbanMech (B1):** Ist es in Ordnung, dass Voss Jorys UrbanMech nach dem ersten Kampf kostenlos einsatzbereit macht?
3. Die Fragen aus 31.8 bleiben offen, vor allem Nr. 4 (was die Metaebene freischaltet). 32.2 F2 macht dazu einen Vorschlag.

## 33. Verbesserungsvorschläge aus vergleichbaren Spielen (16.12.2026)

Diese Vorschläge sind nicht Teil des Baus bis 3.2.0. Sie sind zur Auswahl für die Versionen danach gedacht.

Zum Vergleich herangezogen:

- **Rundentaktik:** BattleTech (HBS, 2018), MechWarrior 5: Mercenaries, XCOM 2, Into the Breach
- **Roguelikes und Kampagnen:** FTL, Slay the Spire, Hades, Darkest Dungeon, Battle Brothers
- **Brettspiel-Umsetzung:** MegaMek/MekHQ

Aufwand: S = klein, M = mittel, L = groß.

### 33.1 Gefecht

| Nr. | Vorschlag | Vorbild | Warum | Aufwand |
|---|---|---|---|---|
| G1 | **Notausstieg (Eject)** nach Total Warfare. Der Pilot kann aussteigen, wenn Kopf, Cockpit oder Reaktor kritisch sind. Der Mech bleibt als Wrack liegen, der Pilot überlebt verletzt. | TW, BattleTech HBS | Beide Läufe auf „Normal“ endeten mit Pilotentod bzw. Bewusstlosigkeit. Der Ausstieg ist regelgerecht und gibt dem Spieler eine Entscheidung statt Pech. | M |
| G2 | **Bedrohung beim Bewegen:** Beim Zielfeld zeigen, wie viele Gegner es sehen und angreifen können, dazu die Deckung. | BattleTech HBS, XCOM 2 | Weniger Rätselraten, bessere Entscheidungen. Hilft dem Tutorial. | M |
| G3 | **Hitzevorschau:** Beim Waffenwählen den Hitzestand nach dem Feuern und die Abschaltgefahr der nächsten Runde anzeigen. | BattleTech HBS | Hitze ist die häufigste Falle (Lauf A). Ergänzt B4. | S |
| G4 | **Gegnerabsicht zeigen:** Bosse und Elite zeigen ihr nächstes Ziel an. Teilweise vorhanden über die Bosskarten. | Into the Breach | Passt zu Grundprinzip 4 im KONZEPT („Gegner zeigen an, was sie vorhaben“). | M |
| G5 | **Bonusziele** je Auftrag, z. B. „kein Mech verloren +10 %“, „in 6 Runden +15 %“ oder „Gebäude schonen“. | BattleTech HBS, MechWarrior 5 | Mehr Abwechslung ohne neue Regeln, belohnt guten Stil. | S |
| G6 | **Tempo:** Einstellung für schnellere Gegnerzüge und Animationen. Der Bericht lässt sich auf eine Zusammenfassung kürzen. | Häufigster Kritikpunkt an BattleTech HBS | Auf dem Handy zählt jede Minute. | S |
| G7 | **Automatisch berechnen** für Kämpfe mit Risiko ●○○○○, mit Ergebnis nach Simulation (die KI-gegen-KI-Simulation gibt es schon). | MekHQ, Battle Brothers | Spart Zeit bei leichten Kämpfen. | M |

### 33.2 Kampagne und Roguelike

| Nr. | Vorschlag | Vorbild | Warum | Aufwand |
|---|---|---|---|---|
| R1 | **Pilotenmerkmale und Moral:** Jeder Pilot hat 1–2 Merkmale („Draufgänger: +1 Nahkampf, −1 Pilotenprobe“) und eine Moral, die mit Siegen, Löhnen und Verlusten schwankt. | Darkest Dungeon, Battle Brothers, BattleTech HBS | Piloten werden zu Figuren. Gefallene schmerzen, und die Ehrenhalle aus F2 bekommt Gewicht. | M |
| R2 | **Verletzungen mit Ausfallzeit** statt nur Zähler: Verletzte Piloten fallen 1–3 Begegnungen aus, eine Sanitäterin verkürzt das. | XCOM 2, Darkest Dungeon | Mehr Bedeutung für die zweite Reihe der Lanze, weniger „alles oder nichts“. | M |
| R3 | **Aufstiegsstufen:** Nach einem Akt-Sieg wird die nächste Schwierigkeit freigeschaltet, jede mit einer neuen Erschwernis. | Slay the Spire (Ascension), Hades (Hitze) | Lange Motivation, passt zur Metaebene (F2). | M |
| R4 | **Tägliche Herausforderung** mit festem Seed für alle, mit eigener Bestenliste auf dem Gerät. | Slay the Spire, Into the Breach | Seeds gibt es schon, daher fast kostenlos. | S |
| R5 | **Chronik am Ende eines Laufs:** Siege, Schaden, bester Pilot, Todesursache, Pfad. | FTL, Slay the Spire | Abschluss nach Game Over, Lust auf den nächsten Lauf. Das Protokoll liefert die Daten. | S |
| R6 | **Vertragsverhandlung schon in Akt 1**, einfacher als in Akt 2 (Schieber Geld ↔ Bergung). | BattleTech HBS | Hilft gegen Geldnot (B5), mehr Entscheidungen. | S |
| R7 | **Ruf bei Auftraggebern:** bessere Preise und Aufträge bei Häusern, die man unterstützt, schlechtere bei deren Gegnern. | BattleTech HBS, MechWarrior 5 | Grundlage für Akt 3 (Heimatbasis, Langzeitverträge). | M |
| R8 | **Rast-Station** auf dem Pfad: Pilot heilen, Karte verbessern oder Training, eins davon. | Slay the Spire (Lagerfeuer) | Pfadentscheidung mit Abwägung statt nur Kampf, Werkstatt oder Ereignis. | S |

### 33.3 Handy und Atmosphäre

| Nr. | Vorschlag | Vorbild | Warum | Aufwand |
|---|---|---|---|---|
| H1 | **Ton:** Waffengeräusche, Treffer, Explosion, Warnton bei Hitze, leise Musik je Bildschirm. Eigene Einstellung. | alle genannten | Heute ist das Spiel stumm. Ton steigert das Spielgefühl am stärksten. | M |
| H2 | **Vibration** bei Treffer, Krit und Sturz, abschaltbar. | Mobile-Spiele allgemein | In Godot ein Aufruf, sofort spürbar. | S |
| H3 | **Bestätigung** vor teuren oder endgültigen Aktionen: Mech verkaufen, große Reparatur, Sondertilgung. | Mobile-Spiele allgemein | Fehltipps auf dem Handy. | S |
| H4 | **Barrierefreiheit:** Textgröße einstellbar, Farbenblind-Modus für Rot und Grün in Zonenschema und Karte. | XCOM 2, Slay the Spire | Viele Informationen hängen heute an Farbe. | S |

### 33.4 Empfehlung

- **Zuerst, klein und wirksam:** G1 Notausstieg, G3 Hitzevorschau, G5 Bonusziele, R5 Chronik, H2 Vibration, H3 Bestätigung. Das passt gut in 3.3.0.
- **Danach:** R1 und R2, die Piloten als Figuren, zusammen mit der Metaebene in 3.5.0. H1, der Ton, braucht Klangdateien. Die müssten wir gemeinsam aussuchen, z. B. frei lizenzierte Sammlungen.

## 34. Version 3.0.2 (umgesetzt 16.12.2026)

Patch nach den Befunden aus 32.1. Keine neuen Mechs.

| Nr. | Umsetzung |
|---|---|
| F4 | Zieht im neuen Zug ein KI-Gegner zuerst, wartet seine Bewegung, bis der Bericht geschlossen ist (`Combat.hold_for_report`, `release_hold()`). Mit „Berichte aus“ läuft es ohne Pause weiter. |
| P2 | Das Protokoll zählt die Reihe beim Fortsetzen richtig und schreibt „(Kampf läuft)“ dazu. |
| P3 | Eine Karte in der Bewegungsphase behält Bewegungsart, Zielfeld und Blickrichtung. Ist das Zielfeld danach nicht mehr erreichbar, wird nur das Zielfeld verworfen. |
| P4 | „Vollgas“ wählt beim Spielen gleich Laufen. Geht Laufen nicht, nennt das Kartenfenster den Grund, und die Karte ist nicht spielbar. |
| P5 | Das Protokoll nennt die gewählte Belohnungskarte, beim Verzicht das Angebot. |
| K1 | Stellung halten: Die Gegner drängen aufs gelbe Gebiet, je näher die letzte Runde, desto stärker, und beschießen bevorzugt, wer darin steht (Wert × 1,5). |
| K2 | Ursache: Der Pegasus hatte nach 7 Runden keine KSR-Munition mehr. Mit nur dem vorderen ML wog das Gegenfeuer schwerer als der eigene Schaden, er blieb auf Abstand. Neu: Wer 2 Runden in Folge nicht schießt (`Mech.ai_idle`), rückt vor. Das Gegenfeuer zählt dann weniger, die Nähe zum Gegner mehr. |
| B1 | Voss flickt den UrbanMech nach dem Prolog kostenlos (`Mech.field_patch()`): Struktur und Bauteile heil, zerstörte Zonen ohne Panzerung, die übrige Panzerung bleibt, wie sie ist. Jory zieht gleich mit. |
| B2 | Piloten in nicht einsatzbereiten Mechs gelten als frei (`Career.free_pilot()`). Die Einsatzbesprechung schlägt vor: „Jory Kast sitzt im kaputten UrbanMech. In den Commando setzen?“ Ein Tipp setzt ihn um. |
| B3 | Nicht genutzte ◆ werden zum Tauschpreis des Auftrags ausgezahlt (`Career.pay_unused_picks`), auch wenn nichts zu bergen ist. |
| B4 | Mech-Panel: „Reaktor 2/3: +10 Hitze je Runde · stehend ohne Feuer nächster Zug ≈ …“. Steigt die Hitze auch im Stehen oder steht nächsten Zug eine Abschaltprobe an, folgt „Abschalten droht auch im Stehen. Rückzug erwägen.“ Die Hitzezeile der Waffenphase nutzt dieselbe Rechnung wie die Endphase (`Combat.heat_forecast`), also mit Umgebung, Wasser und Kühlmittel. |
| Token | `assets/mechs/_generic.svg` und `Defs.mech_image(id)` (32.3). |
| P1 | Vorgezogen aus 3.1.0, weil es ein Fehler war: Der Kampf läuft nach einem Neustart der App genau dort weiter, wo er war. Nach jeder Eingabe sichert die Oberfläche den Gefechtsstand im Spielstand (`Career.save_combat`, `Career.combat_snap`; `scripts/core/snapshot.gd` speichert alle Variablen von Combat, Karte, Einheiten und Decks samt Würfelstand). „Fortsetzen“ führt zurück ins Gefecht (`Career.resume` → `combat_resume`). Gleiche Eingaben ergeben danach denselben Verlauf. Nach dem Gefecht wird der Stand gelöscht. |

Tests: `_test_v302` und `_test_v302_save` in `tests/run_tests.gd`, `_resume_check` im UI-Rauchtest.

Damit enthält 3.1.0 nur noch F1 (Tutorial) und 4 neue Mechs.

## 35. Version 3.1.0 (umgesetzt 16.12.2026)

### 35.1 Tutorial (F1)

- **Form:** geführte Hinweise im echten Spiel, wie in 32.2 geplant. Neue Datei `scripts/ui/tutorial.gd`.
- **Ablauf:** Beim ersten Start fragt das Spiel „Tutorial anzeigen?“. Jeder Schritt erscheint einmal, wenn seine Stelle zum ersten Mal erreicht wird. Der Bildschirm wird abgedunkelt, ein gelber Rahmen zeigt auf das Bedienelement, der Text steht oben oder unten. Knöpfe: „Verstanden“ und „Tutorial beenden“. Treffen zwei Schritte zusammen, kommen sie nacheinander.
- **Einstellungen:** „Tutorial: An / Aus“ und „Tutorial neu starten“. Gespeichert werden An/Aus, ob schon gefragt wurde und die gesehenen Schritte (`user://settings.cfg`, Abschnitt `tutorial`).
- **19 Schritte:**

| Bereich | Schritte |
|---|---|
| Karriere | Neue Karriere, Maras Mech, Herkunft und Ausbildung, Pfad (Risiko, Rate, Feldreparatur), Einsatzbesprechung |
| Gefecht | Gefecht (Phasen, Karte, Liste), Bewegen, Zielfeld und Blickrichtung, Waffen (Zielwert, Prozent, Hitze), Aktionskarten, Bericht, Nahkampf, Hitze (ab Hitze 5), Rückzug (ab Zug 3) |
| Danach | Bergung, neue Karte, Werkstatt, Piloten und Erfahrung, Markt |

- **Tests:** `_test_v310` (Daten), `_tutorial_check` im UI-Rauchtest (Frage, Schritt erscheint einmal, Gefecht mit Tutorial läuft durch, „beenden“ schaltet ab), vier Screenshots (`t1`–`t4`).

### 35.2 Neue Mechs (generisches Token)

Varianten aus TRO 3025, Daten aus den MegaMek-Dateien (Rules Level 1):

| Mech | Klasse | t | Bewegung | Waffen | WT |
|---|---|---|---|---|---|
| Wasp WSP-1K | leicht | 20 | 6/9/6 | ML, MG | 10 |
| Griffin GRF-1S | mittel | 55 | 5/8/5 | GL, LSR-5, 2 × ML | 16 |
| Crusader CRD-3D | schwer | 65 | 4/6/– | 2 × LSR-15, 2 × KSR-4, 2 × ML | 14 |
| Awesome AWS-8T | überschwer | 80 | 3/5/– | 2 × GL, 2 × LSR-15, KL | 23 |

Bilder fehlen noch. Eine Datei `assets/mechs/<id>.svg` genügt (IDs: `wasp1k`, `griffin1s`, `crusader3d`, `awesome8t`), danach `--import`.

## 36. Version 3.2.0 (umgesetzt 16.12.2026)

### 36.1 Grafischer Rundenablauf (F3)

- **Kern (`combat.gd`):** neue Liste `anim` mit Ereignissen für die Wiedergabe, abgeholt mit `take_anim()`. Arten: `shot` (Angreifer, Ziel, Waffe, Treffer ja/nein), `melee` (Art des Nahkampfs), `dmg` (Ziel, Zone, Schaden), `fall`, `out`. Höchstens 400 Einträge. Der Gefechtsstand (Snapshot) speichert die Liste mit.
- **Karte (`hex_view.gd`):** `play_anim(events, speed)` spielt die Ereignisse nacheinander ab:
  - Laser und PPK als Strahl (rot, PPK hellblau), Raketen als kleiner Schwarm, Autokanonen und MG als gelbe Leuchtspur. Fehlschüsse fliegen am Ziel vorbei.
  - Treffer: Schadenszahl mit Zone („−5 LT“), steigt auf und verblasst, kurzer Ring um das Ziel.
  - Nahkampf als Stoß zum Ziel, „Sturz!“, Ausfall als Explosion.
  - Antippen der Karte überspringt.
- **Ablauf (`main.gd`):** Erst die Wiedergabe, dann Bericht oder Gefechtsende. Der Gegnerzug (3.0.2 F4) wartet auch auf die Wiedergabe.
- **Einstellung:** „Animationen: An / Schnell / Aus“ (`Settings.anim`, Schnell = 2,5-faches Tempo).
- **Abweichung vom Plan 32.2:** Die Wiedergabe läuft vor dem Bericht statt seitenweise mit ihm. So bleibt der Bericht unverändert, und man sieht den ganzen Schusswechsel am Stück.
- **Tests:** `_test_v320` (Summe der Schadensereignisse = abgezogene Panzerung und Struktur, Obergrenze), `_anim_check` im UI-Rauchtest (Wiedergabe läuft, endet, lässt sich überspringen, danach geht es weiter), Screenshot `t5_wiedergabe.png`.

### 36.2 Neue Mechs (generisches Token)

| Mech | Klasse | t | Bewegung | Waffen | WT |
|---|---|---|---|---|---|
| Jenner JR7-F | leicht | 35 | 7/11/5 | 4 × ML | 10 |
| Shadow Hawk SHD-2D | mittel | 55 | 5/8/3 | AK/5, LSR-5, 2 × KSR-2, 2 × ML | 14 |
| Warhammer WHM-6D | schwer | 70 | 4/6/– | 2 × PPK, 2 × ML, 2 × KL | 20 |
| BattleMaster BLR-1D | überschwer | 85 | 4/6/– | PPK, 4 × ML, 2 × MG | 24 |

Der Shadow Hawk SHD-2D trägt laut MegaMek nur 72 Punkte Panzerung (TRO 3025). Das ist kein Fehler.

IDs für Bilder: `jenner7f`, `shadowhawk2d`, `warhammer6d`, `battlemaster1d`.

### 36.3 Stand nach 3.2.0

Nächster Schritt laut 32.4: 3.5.0 mit Metaebene (F2), neuer Grundschwierigkeit (B5), Zeitsprung und Truppenname. Für 3.3.0 bietet sich die Empfehlung aus 33.4 an (Notausstieg, Bonusziele, Chronik, Vibration, Bestätigungen).

## 37. Plan für die neuen Punkte aus `features.md` (16.12.2026)

Die Punkte 1–4 der Datei sind erledigt oder eingeplant: Tutorial (3.1.0, 35.1), Metaebene (3.5.0, 32.2 F2), grafischer Rundenablauf (3.2.0, 36.1), neuer Zug erst nach dem Bericht (3.0.2, 34). Neu sind die Punkte 5–7. Sie kommen in 3.3.0. Die Empfehlung aus 33.4 rückt dafür auf 3.4.0.

### 37.1 Heute

- **Werkstatt:** Reparatur nach Zonen, Umbau, Personal, Pilot ausruhen, Karte entfernen. Feste Werkstätten in Reihe 5 und Reihe 10; die in Reihe 10 hat zusätzlich einen Schwarzmarkt.
- **Schwarzmarkt:** eigene Station auf dem Pfad (Zufallstyp „market“, ca. 5 % der Stationen) oder Teil der Werkstatt in Reihe 10. Er verkauft Munition, Ersatzteile, Schrott und Aktionskarten. Man kann dort Teile, Schrott und Mechs verkaufen. Mechs kaufen kann man nirgends, nur bergen.
- **Umbau:** Jeder Ein- und Ausbau kostet ₡ 2.000 Arbeit (`REFIT_LABOUR`). Neue Wärmetauscher und Munitionsfächer kosten zusätzlich den Teilepreis. Panzerung umverteilen ist schon kostenlos.

### 37.2 F5 · Werkstatt und Schwarzmarkt zusammenlegen

- Jede Werkstatt bietet alles, was heute der Schwarzmarkt bietet: Munition, Ersatzteile, Schrott, Karten, Verkauf. Der Schwarzmarkt verschwindet als eigener Bildschirm.
- Die Werkstatt bekommt Reiter statt einer langen Seite: **Reparatur · Umbau · Handel · Personal**. Der Reiter „Handel“ ist der bisherige Schwarzmarkt.
- In Akt II ist das Landungsschiff schon Werkstatt und Markt zugleich. Das bleibt so, mit denselben Reitern.
- Der fahrende Händler aus dem Ereignis bleibt ein eigener, kleiner Markt.

### 37.3 F6 · Mechmarkt mit Ruf

- **Wo:** Wo heute ein Schwarzmarkt steht, steht künftig ein **Mechmarkt**: als eigene Station (Symbol ⚙) und als Zusatz der Werkstatt in Reihe 10.
- **Angebot:** 3–4 BattleMechs, ausgewürfelt pro Station mit festem Seed. In Akt I bis 55 t (wie die Gegner), in Akt II bis 75 t. Gebraucht mit 70–100 % Zustand, manchmal mit fehlender Kopfpanzerung oder einer leeren Munitionskammer. Ab und zu ein Fahrzeug? (Frage 3)
- **Preis:** Grundpreis aus Tonnage und Bewaffnung, derselbe Wert wie beim Verkauf (`mech_value`), beim Kauf × 2,5. Ein gebrauchter Mech kostet anteilig weniger. Verkaufen bleibt bei 1 × Wert.
- **Kauf:** Der Mech kommt in den Hangar, wenn ein Platz frei ist. Er kann sofort mit einem freien Piloten in die Lanze (Vorschlag aus 3.0.2 B2).
- **Ruf (neu):**
  - Jeder Auftraggeber (`client` der Kontrakte, z. B. „Händlergilde Kessin“, „Siloverband Nord“, in Akt II „Varga-Konsortium“) führt einen Rufwert von −3 bis +5.
  - Sieg im Auftrag +1, Elite-Sieg +2, Rückzug oder gescheiterter Sonderauftrag −1.
  - Jeder Mechhändler gehört zu einem Auftraggeber. Rabatt: je Rufpunkt 5 %, höchstens 25 %. Negativer Ruf macht teurer (je Punkt +5 %).
  - Der Mechmarkt zeigt „Händler der Händlergilde Kessin · Ruf +3 · 15 % Rabatt“.
  - Der Pfad zeigt in der Vorschau eines Kontrakts den Ruf beim Auftraggeber.
  - Später (Akt III, 31.3) trägt der Ruf auch Langzeitverträge und bessere Angebote (33.2 R7).
- **Speicherstand:** neues Feld `rep` (Auftraggeber → Wert). Alte Spielstände starten mit 0.

### 37.4 F7 · Umbau kostenlos

- Ein- und Ausbau kosten keine Arbeit mehr (`REFIT_LABOUR` = 0). Bezahlt wird nur, was neu gekauft wird: neue Wärmetauscher und Munitionsfächer zum Teilepreis.
- Teile aus dem Lager einbauen ist damit kostenlos. Ausbauen legt das Teil wie bisher ins Lager (Platz nötig) oder bringt bei zerstörten Teilen 1 Ersatzteil.
- Panzerung umverteilen bleibt kostenlos. Neue Panzerung kostet wie bisher Material oder Schrott.
- Die Werkstatt bleibt nötig: Umbau gibt es weiter nur dort, nicht unterwegs.

### 37.5 Tests

- F5: Jede Werkstatt hat Reparatur, Umbau, Handel und Personal. Der Pfadgenerator erzeugt keine Station „market“ mehr. Alte Spielstände mit einer offenen Station „market“ öffnen den Mechmarkt.
- F6: Angebot im Tonnagerahmen und gleich bei gleichem Seed. Preis mit Ruf: +3 ergibt −15 %, −2 ergibt +10 %. Kauf ohne Hangarplatz wird abgelehnt. Ruf steigt mit Siegen und fällt beim Rückzug.
- F7: Ein- und Ausbau ändern das Geld nicht. Ein neuer Wärmetauscher kostet genau den Teilepreis.
- Rauchtest: Werkstatt-Reiter durchklicken und einen Mech kaufen.

### 37.6 Offene Fragen an den Nutzer

1. **Mechmarkt:** als eigene Station und zusätzlich in der Werkstatt in Reihe 10, wie vorgeschlagen?
2. **Ruf:** pro Auftraggeber (feiner, passt zu den Kontrakten) oder pro Partei, also Akt I „Hesper“ und Akt II „Varga“ und „Rebellen“ (gröber, übersichtlicher)? Ist 5 % je Punkt, höchstens 25 % Rabatt, richtig?
3. **Fahrzeuge** im Mechmarkt auch kaufbar? Sie kämpfen heute nur auf der Gegnerseite. Eigene Fahrzeuge bräuchten eine Besatzung statt eines Piloten.
4. **Preisniveau:** Kauf zum 2,5-fachen Verkaufswert. Bei Geldnot (32.1 B5) sind Mechs damit ein Ziel für mehrere Kontrakte, kein schneller Kauf.

**Antworten (16.12.2026):** „Mechmarkt eigene Station, Ruf pro Partei, keine Fahrzeuge, bau 3.3.0“. Zum Preis kam keine Antwort; umgesetzt ist 1,5 × statt 2,5 × (Begründung in 38.2).


## 38. Version 3.3.0 (umgesetzt 16.12.2026)

Entscheidungen des Nutzers: Mechmarkt nur als eigene Station, Ruf pro Partei, keine Fahrzeuge zu kaufen.

### 38.1 F5 · Werkstatt mit Handel

- Die Werkstatt hat vier Reiter: **Reparieren · Truppe & Karten · Umbau · Handel**. „Handel“ ist der frühere Schwarzmarkt: Ramsch-Munition, Ersatzteile und Schrott, Aktionskarten, Verkauf von Teilen, Schrott und Mechs. Munitionsvorrat und Personal stehen weiter in „Reparieren“ und „Truppe & Karten“, deshalb nicht doppelt.
- Jede Werkstatt hat ein Kartenangebot (früher nur die mit Schwarzmarkt). Der Knopf „Zum Schwarzmarkt“ ist weg.
- Der Pfadgenerator erzeugt keine Station „market“ mehr. Alte Spielstände mit einer solchen Station öffnen dort den Mechmarkt.
- Der fahrende Händler (Ereignis) bleibt ein eigener kleiner Markt. Das Landungsschiff in Akt II ist eine Werkstatt und hat damit auch den Reiter „Handel“.
- Code: `career_ui.gd` `_market_body()` für Händler und Werkstattreiter.

### 38.2 F6 · Mechmarkt mit Ruf

- **Station:** Mechmarkt (Symbol ⚙) auf dem Pfad, dort wo früher der Schwarzmarkt als Zufallstyp stand (je etwa die Hälfte der Werkstatt-Plätze außerhalb der festen Reihen).
- **Angebot:** 4 verschiedene BattleMechs, fest je Station (eigener Seed aus Karriere-Seed und Stations-ID). Höchstens die Gegner-Tonnage der Reihe + 10 t (Akt II zusätzlich +20 t). Gebraucht: Panzerung um 0–30 % abgenutzt. Keine Fahrzeuge.
- **Preis:** Tonnen × ₡ 6.000 × Zustand × Ruffaktor, auf ₡ 500 gerundet. Verkauf bleibt bei ₡ 4.000 je Tonne × Zustand × Verkaufsfaktor der Einstellungen.
  - **Abweichung vom Plan:** 2,5 × wären ₡ 10.000 je Tonne. Ein 50-t-Mech hätte dann ₡ 500.000 gekostet, mehr als die ganze Schuld von ₡ 300.000. Mit 1,5 × kostet ein 20-t-Mech rund ₡ 110.000, ein 50-t-Mech rund ₡ 280.000. Damit ist der Kauf ein Ziel für mehrere Kontrakte, aber erreichbar.
- **Kauf:** in den Hangar, wenn ein Platz frei ist; sonst abgelehnt. Danach steht das Angebot auf „Verkauft“. Die Seite hat auch einen Verkaufsteil für eigene Mechs.
- **Ruf pro Partei:**
  - Parteien: **Hesper** (alle Auftraggeber in Akt I), **Varga-Konsortium** und **Rebellen von Valdris** (Auftraggeber der beiden Wege in Akt II). Hinterhalte haben keine Partei.
  - Werte −3 bis +5. Sieg im Kontrakt +1, Elite-Sieg +2, Rückzug oder gescheiterter Auftrag −1. Zwischenetappen eines Feldzugs zählen erst mit der letzten Etappe.
  - Preisfaktor 1 − 5 % je Punkt: +5 ergibt 25 % Rabatt, −3 ergibt 15 % Aufschlag.
  - Händler: in Akt I für Hesper, in Akt II für die Partei des gewählten Wegs.
  - Anzeige: Vorschau eines Kontrakts „Auftraggeber: … · Ruf bei Hesper +2“, Vorschau des Mechmarkts mit Ruf und Rabatt, Zeile im Kampfergebnis „Ruf bei Hesper: +1 (jetzt +3)“.
- **Speicherstand:** neues Feld `rep` (Partei → Wert). Alte Spielstände starten mit 0.
- Code: `career.gd` Abschnitt „Ruf und Mechmarkt“ (`party_of`, `rep_change`, `rep_factor`, `mech_offers`, `mech_offer_price`, `buy_mech`), `career_ui.gd` `show_mechmarket()`.

### 38.3 F7 · Umbau kostenlos

- `REFIT_LABOUR` = 0. Ein- und Ausbau kosten nichts. Bezahlt werden nur neue Wärmetauscher und Munitionsfächer zum Teilpreis. Die Knöpfe zeigen „kostenlos“ statt „₡ 0“.

### 38.4 Tutorial

- Schritt „Handel“ (Werkstattreiter) mit neuem Text, neuer Schritt „Mechmarkt“ (Ruf und Rabatt). Jetzt 20 Schritte.

### 38.5 Neue Mechs (generisches Token)

| Mech | Klasse | t | Bewegung | Waffen | WT |
|---|---|---|---|---|---|
| Stinger STG-3G | leicht | 20 | 6/9/6 | 2 × ML | 10 |
| Phoenix Hawk PXH-1K | mittel | 45 | 6/9/– | GL, 2 × ML, KL | 13 |
| Thunderbolt TDR-5SE | schwer | 65 | 4/6/4 | GL, LSR-10, 3 × ML | 17 |
| Marauder MAD-3D | schwer | 75 | 4/6/– | 2 × PPK, GL, 2 × ML | 20 |

IDs für Bilder: `stinger3g`, `phoenixhawk1k`, `thunderbolt5se`, `marauder3d`. Jetzt 85 Mechs. Der Phoenix Hawk 1K (45 t) kommt auch als Maras Mech in Frage; der Startpool hat damit 12 Mechs.

### 38.6 Tests

- `_test_v330`: neue Varianten nach MegaMek; Generator ohne „market“; Parteien der Auftraggeber; Ruf und Preisfaktor (+3 → 0,85, −2 → 1,10, Grenzen), Ruf im Speicherstand; Angebot im Tonnagerahmen, fest je Station; Preis mit Ruf; Kauf ohne Hangarplatz abgelehnt; Kauf bucht ab; alte Station „market“ öffnet den Mechmarkt; Werkstatt hat Kartenangebot; Rufänderung nach Kampf; Umbau ändert das Geld nicht, neuer Wärmetauscher kostet genau den Teilpreis.
- UI-Rauchtest: Reiter „Handel“ in der Werkstatt, Mech im Mechmarkt kaufen; die Karriereläufe kaufen ab und zu einen Mech.
- Screenshots `c10d_werkstatt_handel.png`, `c11d_mechmarkt.png`.

### 38.7 Stand nach 3.3.0

Nächster Schritt laut 32.4: 3.4.0 mit der Empfehlung aus 33.4 (umgesetzt, siehe 39), danach 3.5.0 mit Metaebene (F2).


## 39. Version 3.4.0 (umgesetzt 16.12.2026)

Die Empfehlung aus 33.4: G1, G3, G5, R5, H2, H3.

### 39.1 G1 · Notausstieg

- Total Warfare hat keine Regel dazu, sie steht in Tactical Operations. Umgesetzt vereinfacht und passend zum W20.
- **Wann:** in der Bewegungsphase statt der Bewegung, nur wenn der Mech in Gefahr ist (`Mech.eject_reason()`): Reaktortreffer, Kopf getroffen (Struktur, Cockpit, Lebenserhaltung), Mitteltorso offen, ab 3 Pilotentreffern oder ab Hitze 14.
- **Wie:** über den Knopf „Rückzug“. Das Fenster bietet „Aussteigen: L1 …“ an, auch in Bosskämpfen, in denen es keinen Rückzug gibt. Das Mech-Panel zeigt „Notausstieg möglich (…)“, sobald es geht.
- **Folgen im Gefecht:** Der Mech scheidet aus („Pilot ausgestiegen“) und bleibt stehen. Pilotenprobe für die Landung, misslingt sie, gibt es 1 Pilotentreffer.
- **Folgen in der Karriere:**
  - Gewinnt die Lanze, wird der verlassene Mech geborgen, so beschädigt, wie er ist.
  - Verliert sie, plündern die Gegner ihn: Voss schleppt das Wrack ohne Panzerung, Waffen und Munition zurück (`Mech.strip_wreck()`). Der Mech bleibt im Hangar, damit Pilotenzuordnung und Lanze nicht durcheinanderkommen.
  - Ist der Hauptpilot ausgestiegen und der Kampf verloren, zählt das wie ein Rückzug: kein Game Over (außer Rückzug ist in den Einstellungen aus), keine Belohnung, Ruf −1.
- Die KI steigt nicht aus.

### 39.2 G3 · Hitzevorschau

- Die Hitzezeile der Waffenwahl nennt jetzt die Folgen der Hitze am Zugende: „Abschalten 30 % · Munition 10 % · dann Schüsse +6, Bewegung −4“ (`Defs.heat_risk_text`). Bisher stand dort nur „Abschaltgefahr“ oder „Munitionsgefahr“.

### 39.3 G5 · Bonusziele

- Jeder Kontrakt und Elite-Auftrag hat ein Bonusziel, fest je Station (eigener Würfel, der Pfad bleibt gleich):
  - **Keine Verluste:** kein eigener Mech scheidet aus, +10 %.
  - **Schneller Sieg:** Sieg bis Zug 5 + Gegnerzahl (6–10), +15 %. Nicht bei Aufklärung und Stellung halten.
  - **Unverletzt:** kein Pilot der Lanze wird getroffen, +10 %.
  - **Gebäude schonen:** nur in der Stadt, höchstens 2 Gebäude stürzen ein, +10 %.
- Anzeige in der Vorschau und in der Einsatzbesprechung, Ergebnis im Kampfbericht („Bonusziel „Schneller Sieg“ erfüllt: +₡ 4.500“). Der Zuschlag rechnet auf die Belohnung nach Verhandlung und Akt-II-Anteilen. Bei Feldzügen zählt er erst mit der letzten Etappe.

### 39.4 R5 · Chronik

- Auf „Game Over“, „Akt 1 geschafft“ und „Karriere abgeschlossen“ steht ein Abschnitt CHRONIK: Kämpfe, Siege, Rückzüge, Bonusziele; besiegte Gegner, ausgeteilter und eingesteckter Schaden; verdientes Geld, Restschuld, Mechs; bester Pilot; Gefallene mit Ort; Weg nach Stationsarten; Grund des Endes.
- Neues Feld `chron` im Speicherstand, `Combat.dmg_taken` je Team.

### 39.5 H2 · Vibration

- Kurzes Vibrieren, wenn eine eigene Einheit getroffen wird (je nach Schaden 20–60 ms), bei einem Krit (90 ms), einem Sturz (140 ms) und einem Ausfall (300 ms). Mit Wiedergabe genau im Moment des Treffers, ohne Wiedergabe einmal mit dem stärksten Ereignis. Nicht im Hotseat.
- Einstellung „Vibration: An / Aus“. Die APK hat dafür die Android-Berechtigung VIBRATE.

### 39.6 H3 · Bestätigungen

- Rückfrage vor: Mech kaufen, Mech verkaufen (Mechmarkt und Handel), Pilot entlassen, Reparaturen ab ₡ 30.000 oder mehr als der Hälfte des Geldes. Die Sondertilgung hatte schon ein eigenes Fenster.

### 39.7 Neue Mechs (generisches Token)

| Mech | Klasse | t | Bewegung | Waffen | WT |
|---|---|---|---|---|---|
| Commando COM-1B | leicht | 25 | 6/9/– | GL, KSR-2, ML | 10 |
| Hunchback HBK-4H | mittel | 50 | 4/6/– | AK/10, 4 × ML, KL | 13 |
| Dragon DRG-1C | schwer | 60 | 5/8/– | AK/2, LSR-10, ML, ML im Heck | 10 |
| Atlas AS7-RS | überschwer | 100 | 3/5/– | AK/10, 2 × GL, LSR-15, KSR-4 | 20 |

IDs für Bilder: `commando1b`, `hunchback4h`, `dragon1c`, `atlasrs`. Jetzt 89 Mechs. Der zuerst gewählte Locust LCT-1M trägt laut MegaMek nur 16 Punkte Panzerung und wurde deshalb durch den Commando ersetzt.

### 39.8 Tests

- `_test_v340`: neue Varianten; Notausstieg (nur bei Gefahr, nur in der Bewegungsphase, Mech scheidet aus, höchstens 1 Pilotentreffer); Karriere: verlorener Kampf nach Ausstieg ohne Game Over, Wrack geplündert; Chronik zählt und wird gespeichert; Bonusziele fest und passend zum Auftrag, Erfüllung; eingestürzte Gebäude; Hitzevorschau; Schaden je Team = Schadensereignisse.
- UI-Rauchtest: Notausstieg über das Rückzug-Fenster, Mechkauf mit Rückfrage, Chronik auf jeder Game-Over-Seite der Karriereläufe.
- Screenshots `t6_notausstieg_panel.png`, `t7_notausstieg.png`, `c13_gameover.png` mit Chronik.

### 39.9 Stand nach 3.4.0

Nächster Schritt laut 32.4: 3.5.0 mit Metaebene (F2), neuer Grundschwierigkeit (B5), Zeitsprung und Truppenname (umgesetzt, siehe 40).


## 40. Version 3.5.0 (umgesetzt 16.12.2026)

Umgesetzt nach 32.2 F2, B5 und 31.2. Die offene Frage 31.8 Nr. 4 (was die Metaebene freischaltet) hat der Nutzer nicht beantwortet. Umgesetzt ist der Vorschlag aus 32.2 mit kleinen Änderungen (unten). Die Piloten als Figuren (R1, R2) kommen erst mit 3.6.0, damit diese Version überschaubar bleibt.

### 40.1 Metaebene: Ehre und Ehrenhalle

- **Name der Währung:** „Ehre“, nicht „Ruf“ wie in 32.2. „Ruf“ heißt seit 3.3.0 das Ansehen bei den Parteien.
- **Speicherung:** `user://meta.cfg`, getrennt vom Karriere-Speicherstand (`scripts/core/meta.gd`, Klasse `Meta`). Übersteht Game Over und neue Karrieren.
- **Ehre je Lauf:** wird einmal abgerechnet, wenn die Karriere endet (Game Over oder Akt II geschafft). Je Station 1 (in Akt II zählen die 12 Stationen von Akt I mit), je Sieg 2, je besiegtem Gegner 1, je Elite-Sieg 2 dazu, Akt I geschafft 15, Akt II geschafft 25. Faktor nach Voreinstellung: Leicht × 0,5, Normal × 1, Hart × 1,5, Eigene × 0,75. Ein typischer Lauf auf Normal bis Reihe 7 bringt etwa 20 Ehre.
- **Anzeige:** Abschnitt EHRE auf „Game Over“ und „Karriere abgeschlossen“ mit der Rechnung.
- **Ehrenhalle:** neuer Menüpunkt im Hauptmenü. Freischaltungen kaufen, frühere Läufe ansehen (die letzten 30, mit Datum, Truppe, Voreinstellung, Akt, Stationen, Siegen, Gegnern, Ehre und Ende).
- **Freischaltungen** (zusammen 245 Ehre):

| Freischaltung | Wirkung | Ehre |
|---|---|---|
| Maras Vorräte (3 Stufen) | je Stufe +10 Panzerungsschrott, +3 Strukturteile, +1 Ersatzteil | 10 / 15 / 20 |
| Notgroschen (2 Stufen) | je Stufe +₡ 10.000 Startgeld | 15 / 25 |
| Vierter Startmech | ein viertes Angebot für Maras Mech | 15 |
| Wunschkarte | zum Start eine von drei Aktionskarten ins Deck | 20 |
| Größeres Lager | +10 t Lager | 15 |
| Jory, regulär | Jory Kast kommt als regulärer statt als grüner Pilot | 20 |
| Treuer Techniker | der erste Techniker arbeitet ohne Lohn | 25 |
| Feldwerkzeug | Aufschlag der Feldreparatur 0,2 kleiner (Normal 2,0 → 1,8) | 25 |
| Herkunft: Söldnerkind | neue Herkunft: Taktik +1 (zusätzlich zur Ausbildung) | 20 |
| Herkunft: Techniker der Hausgarde | neue Herkunft: ein Techniker kommt mit | 20 |

- **Legenden:** Stirbt der Hauptpilot, steht er mit ✝ in der Ehrenhalle, und die nächste Karriere beginnt mit +1 XP (höchstens 3 wartende XP).
- **Abweichungen von 32.2:** „Personal: Jory startet als Regulär“ und „erster Techniker ohne Lohn“ sind zwei getrennte Freischaltungen. Dazu kommt „Notgroschen“. „+10 t Lager“ steht allein, nicht zusammen mit der Feldreparatur.
- **Technik:** `Career.apply_meta(bonuses)` direkt nach `new_game`, die Stufen stehen als `meta_bon` im Spielstand. Tests und Simulation rufen `apply_meta` nicht auf und bleiben damit unabhängig vom Konto des Geräts.

### 40.2 Neue Grundschwierigkeit (B5)

- „Normal“: Gegnerstärke 1,0 → 1,1, Zins je Rate 5 % → 6 %. „Hart“: Gegnerstärke 1,2 → 1,3, Zins 7 % → 8 %. „Leicht“ bleibt.
- **Simulation** (40 Karrieren je Variante mit KI-Pilot, Akt I, `scratchpad/sim/sim350.gd`):

| Variante | Ø Stationen | Ø Siege | Akt geschafft |
|---|---|---|---|
| Normal bis 3.4.0 | 4,8 | 2,5 | 1/40 |
| Normal ab 3.5.0 | 3,9 | 1,9 | 0/40 |
| Normal ab 3.5.0 mit Vorräten 3, Notgroschen 2, Lager, Jory, Techniker, Feldwerkzeug | 5,2 | 2,5 | 0/40 |

- Ein voll ausgebautes Konto liegt also etwas über dem alten Normal, wie in 32.2 vorgesehen. Die KI spielt deutlich schwächer als ein Mensch; die Zahlen zeigen nur das Verhältnis.

### 40.3 Zeitsprung und Name der Truppe (31.2)

- Nach Ruks Logbuch folgt die Seite „EINIGE JAHRE SPÄTER“: Hesper IV, 3028, drei Jahre nach Ruks Ende.
- **Folgen:** Alle Verletzungen heilen, Voss erledigt die laufenden Aufträge, jeder Pilot bekommt 1 XP (`Career.time_jump()`, aufgerufen von `start_act2`).
- **Truppenname:** Auf derselben Seite gibt man ihn ein oder wählt einen Vorschlag (Maras Erben, Aschefalken, Hesper-Garde, Voss-Kompanie, Die Bergungsrechtler, Eiserne Ernte). Er steht im Kopf des Pfads, in der Chronik und in der Ehrenhalle.
- Piloten altern nicht (offene Frage 31.8 Nr. 2 bleibt offen).

### 40.4 Neue Mechs (generisches Token)

| Mech | Klasse | t | Bewegung | Waffen | WT |
|---|---|---|---|---|---|
| Locust LCT-1E | leicht | 20 | 8/12/– | 2 × ML, 2 × KL | 10 |
| Centurion CN9-AL | mittel | 50 | 4/6/– | GL, LSR-10, ML, KL, ML im Heck | 16 |
| Catapult CPLT-C4 | schwer | 65 | 4/6/4 | 2 × LSR-20, 2 × KL | 10 |
| Banshee BNC-3E | überschwer | 95 | 4/6/– | AK/5, PPK, KL | 16 |

IDs für Bilder: `locust1e`, `centurional`, `catapultc4`, `banshee3e`. Jetzt 93 Mechs.

### 40.5 Tests

- `_test_v350`: neue Varianten; leeres Konto ohne Datei; Ehre-Rechnung, Faktor für Hart; einmalige Abrechnung, Ehrenhalle, Legende; Freischalten kostet Ehre, Stufen; Datei übersteht Neuladen; jede Freischaltung wirkt beim Start; neue Herkünfte nur freigeschaltet; Wunschkarte; Freischaltungen im Spielstand; Zeitsprung heilt und gibt XP; Truppenname gespeichert und in der Chronik.
- UI-Rauchtest mit eigener Metadatei: Die Karriereläufe verdienen Ehre (Abschnitt EHRE auf jedem Game Over), Freischaltung über die Ehrenhalle.
- Screenshots `0c_ehrenhalle.png`, `c21b_zeitsprung.png`.

### 40.6 Stand nach 3.5.0

Nächster Schritt: 3.6.0 mit R1 (Pilotenmerkmale und Moral) und R2 (Verletzungen mit Ausfallzeit), danach 4.0.0 mit Akt 3.


## 41. Rückmeldungen nach dem Testspiel mit 3.5.0 (16.12.2026)

Aus `features.md`, danach geleert.

### 41.1 F8 · Hauptmenü als Szene im Büro des Lanzenchefs (3.6.0)

**Wunsch:** Statt Knöpfen ein Szenenbild mit antippbaren Teilen. Der erste Tipp hebt hervor und erklärt, erst der zweite startet.

| Bildteil | Funktion |
|---|---|
| Mech hinter dem Fenster zum Hangar | Karriere (Start oder Fortsetzen) |
| Pilotenhelm an der Wand | Scharmützel (wie ein Training) |
| Vitrine mit Pokalen | Ehrenhalle |
| Aktenordner | Protokolle |
| Terminal auf dem Schreibtisch | Einstellungen |

- **Bild:** `assets/ui/menu_office.svg`, Hochformat 720 × 1280. Die Bildteile sind als Flächen in Bildkoordinaten (0–1) hinterlegt, nicht im Bild selbst. Damit kann das Bild später ersetzt werden, ohne Code zu ändern, solange die Teile an derselben Stelle liegen.
- **Bedienung:**
  - Erster Tipp: Das Teil bekommt einen leuchtenden Rahmen. Darunter erscheint ein Kasten mit Name, kurzer Erklärung und „Nochmal tippen zum Starten“.
  - Zweiter Tipp auf dasselbe Teil startet. Ein Tipp daneben hebt die Auswahl auf.
  - Klein und dezent stehen die Namen an den Teilen, damit man nicht suchen muss.
- **Zustand im Bild:**
  - Gibt es einen Spielstand, leuchten die Scheinwerfer im Hangar („Fortsetzen möglich“).
  - In der Vitrine stehen so viele Pokale, wie die Ehrenhalle Läufe hat (höchstens 8), dazu die Zahl der Ehre.
  - Die Versionsnummer steht unten auf dem Schreibtisch.
- **Später:** Dieselbe Szene kann in Akt 3 zur Heimatbasis werden (31.3): Ausbaustufen sind im Büro sichtbar.
- **Barrierefreiheit:** Einstellung „Klassisches Menü“ für die bisherigen Knöpfe.
- **Tutorial:** Der bisherige Schritt beim ersten Start fragt weiter nach dem Tutorial. Der erste Tipp auf ein Bildteil ersetzt dessen Erklärung.
- **Tests:** Rauchtest tippt jedes Teil einmal (Erklärung erscheint, nichts startet), dann zweimal (die Funktion startet). Screenshot mit und ohne Auswahl.

### 41.2 F9 · Vor dem ersten Kampf nicht reparieren und keine XP ausgeben (3.5.1)

- **Befund:** Vor dem Kampf gegen den UrbanMech kann man Maras Mech unterwegs reparieren (Feldreparatur) und Start-XP (z. B. Deserteur +2) ausgeben. Das passt nicht zur Geschichte: Die Aschekrähen greifen gerade an.
- **Lösung:** Neue Prüfung `Career.prologue_lock()`: wahr in Akt I, solange die Startstation noch nicht gekämpft ist.
  - Gesperrt: Feldreparatur, Verbesserungen der Piloten, Sondertilgung. Die Knöpfe sind ausgegraut und nennen den Grund: „Erst nach dem Kampf am Raumhafen.“
  - Weiter möglich: Mech, Hangar, Lager und Deck ansehen.
  - Die XP bleiben erhalten und können nach dem Kampf ausgegeben werden.
- **Tests:** Vor dem ersten Kampf liefern `repair` und `improve_skill` einen Hinweis und ändern nichts. Danach geht beides.

### 41.3 F10 · Ablauf zeitlich staffeln (3.5.1)

- **Befund:** Während die Schüsse auf der Karte laufen, ist die Nahkampfwahl schon antippbar. Dann schiebt sich der Bericht darüber.
- **Lösung:** Feste Reihenfolge **Wiedergabe → Bericht → Eingabe**.
  - Solange die Wiedergabe läuft oder ein Bericht ansteht, ist die Aktionsleiste gesperrt. Statt der Knöpfe steht dort „Ablauf läuft … (Karte antippen überspringt)“.
  - Erst wenn der Bericht geschlossen ist, erscheinen die Knöpfe der nächsten Phase.
  - Mit „Berichte aus“ wird die Leiste direkt nach der Wiedergabe frei.
- **Tests:** Rauchtest prüft, dass während der Wiedergabe und bei offenem Bericht kein Nahkampf- oder Waffenknopf aktiv ist.

### 41.4 F11 · Langsamere Wiedergabe, Tempo-Regler (3.5.1)

- **Befund:** Die Wiedergabe läuft zu schnell, auch auf „An“. Heute dauert ein Schuss 0,42 s, der Abstand zum nächsten 0,26 s.
- **Lösung:**
  - Grundtempo langsamer, etwa × 1,7: Schuss 0,7 s, Abstand 0,45 s, Schadenszahl 1,5 s.
  - In den Einstellungen ein Schieberegler mit 5 Stufen: Sehr langsam (× 0,5), Langsam (× 0,75), Normal (× 1), Schnell (× 1,5), Sehr schnell (× 2,5). Dazu getrennt „Animationen: An / Aus“.
  - Alte Einstellungen werden übernommen: „An“ → Normal, „Schnell“ → Sehr schnell, „Aus“ → Aus.
- **Tests:** Die Dauer einer Wiedergabe skaliert mit der Stufe, die Einstellung wird gespeichert.

### 41.5 Außerdem in 3.5.1

- Der Zeitsprung-Text nennt Jory nur, wenn er noch lebt.

### 41.6 Offene Frage an den Nutzer

- **Bild für das Büro (F8):** Soll ich ein eigenes SVG-Szenenbild zeichnen (im Stil der bisherigen Bilder, später austauschbar), oder lieferst du das Bild, und ich lege nur die antippbaren Flächen an?

## 42. Weitere Ideen aus vergleichbaren Spielen (16.12.2026)

Ergänzt Abschnitt 33. Bereits umgesetzt sind dort G1, G3, G5, R5, R7 (als Ruf je Partei), H2, H3. Offen sind von dort noch G2, G4, G6, G7, R1–R4, R6, R8, H1 und H4.

Aufwand: S = klein, M = mittel, L = groß.

| Nr. | Idee | Vorbild | Warum | Aufwand |
|---|---|---|---|---|
| N1 | **Zug zurücknehmen:** einmal je Gefecht die eigene Bewegung dieses Zugs zurücksetzen, solange noch nicht gewürfelt wurde. | Into the Breach | Fehltipps auf dem Handy. Der Gefechtsstand (Snapshot seit 3.0.2) macht es einfach. | S |
| N2 | **Zwangsrückzug der Gegner** nach Total Warfare (optionale Regel „Forced Withdrawal“): Stark beschädigte Gegner ziehen sich zurück, statt bis zum letzten Punkt zu kämpfen. | Total Warfare, Battle Brothers (Moral) | Kürzere Kämpfe, weniger Zermürbung, mehr Wracks zum Bergen. Regelgerecht. | M |
| N3 | **Gezielter Schuss** auf bewegungsunfähige oder abgeschaltete Ziele (TW: Trefferzone wählen, Zuschlag). | Total Warfare, BattleTech HBS | Belohnt das Ausschalten von Beinen und Reaktoren und gezieltes Bergen. | M |
| N4 | **Ehrentaten** (Erfolge), die einmalig Ehre geben: z. B. ein überschwerer Mech mit einem leichten besiegt, Kampf ohne Schaden, Akt auf Hart. | Hades, Slay the Spire | Mehr Ziele für die Metaebene, ohne neue Regeln. | S |
| N5 | **Nemesis-System:** Gegnerpiloten, die einen Kampf überleben, kommen mit Namen, Groll und besserem Mech wieder (wie Brakk, aber für jeden). | Mittelerde: Mordors Schatten | Eigene Geschichten je Lauf, Gegner mit Gesicht. | M |
| N6 | **Funkrufnamen:** Piloten bekommen nach dem ersten Abschuss einen Rufnamen, im Bericht kurze Funksprüche bei Treffer oder Sturz. | XCOM 2, Darkest Dungeon | Piloten werden lebendig, passt zu R1. | S |
| N7 | **Kampfwiederholung:** ein beendetes Gefecht als Wiedergabe ansehen (Ereignisse und Gefechtsstand gibt es schon). | Frozen Synapse, Into the Breach | Lernen aus Niederlagen, schöne Momente teilen. | M |
| N8 | **Flashpoints:** kurze Nebengeschichten aus 2–3 verbundenen Aufträgen mit Entscheidungen und eigener Belohnung. | BattleTech HBS | Abwechslung auf dem Pfad, Bindung an Figuren. Baut auf Feldzug und Ereignissen auf. | M |
| N9 | **Mech-Kodex:** Einträge zu jedem gesehenen oder geborgenen Mech mit Werten und kurzem Text, freigeschaltet über die Karrieren. | MechWarrior-Spiele, XCOM-Archiv | Sammelanreiz für die 93 Mechs, gehört zur Ehrenhalle. | S |
| N10 | **Lackierung und Wappen der Truppe:** Farbe der eigenen Spielsteine und ein Abzeichen, passend zum Truppennamen. | BattleTech HBS, MechWarrior 5 | Identität der eigenen Truppe, rein kosmetisch. | S |
| N11 | **Feuer und Rauch** nach Total Warfare: Brennende Wälder und Gebäude, Rauch blockiert die Sicht, Flammenwerfer zünden. | Total Warfare | Gelände verändert sich im Kampf, der Flammenwerfer bekommt Sinn. | M |
| N12 | **Sternenkarte mit Reisekosten** für Akt 3: Welten, Sprungzeit und Kosten, Aufträge je Welt. | BattleTech HBS, MechWarrior 5 | Grundlage für Langzeitverträge und Heimatbasis (31.3). | L |

**Empfehlung:**
- **Für 3.7.0, klein und wirksam:** N1 Zug zurücknehmen, N4 Ehrentaten, N6 Funkrufnamen; dazu N2 Zwangsrückzug, wenn Kämpfe sich weiter zu lang anfühlen.
- **Mit Akt 3 (4.0.0):** N8 Flashpoints und N12 Sternenkarte; N10 Lackierung passt zur Heimatbasis.
- **Später:** N3, N5, N7, N9, N11.

### 42.1 Entscheidungen des Nutzers (16.12.2026)

| Nr. | Entscheidung | Wo |
|---|---|---|
| N1 | Zug zurücknehmen als Freischaltung der Ehrenhalle | 3.7.0 |
| N2 | Zwangsrückzug: ja | 3.7.0 |
| N3 | Gezielter Schuss: ja, auch als Fähigkeit eines Piloten, die die Chance erhöht | 3.10.0 mit R1 |
| N4 | Ehrentaten: ja, jede einmal je Lauf | 3.7.0 |
| N5 | Nemesis: ja, aber gut gekennzeichnet, damit der Spieler es mitbekommt. Beim zweiten Sieg gegen denselben Gegner wird ein Bonus frei | 3.9.0 (umgesetzt, 44) |
| N6 | Rufnamen: ja, dafür den Bericht kompakter schreiben | 3.7.0 |
| N7 | Kampfwiederholung: nicht nötig | gestrichen |
| N8 | Flashpoints: gefällt, aber spät; wie sie ins Spiel passen, ist offen | nach Akt 3 |
| N9 | Mech-Kodex: für Sammler, einfügen | 3.11.0 |
| N10 | Lackierung: zunächst nur das Wappen wechselbar | 3.11.0 |
| N11 | Feuer und Rauch: ja | 3.9.0 (umgesetzt, 44) |
| N12 | Sternenkarte: auf der Agenda halten, Akt 3 ist noch nicht gesehen | mit 4.0.0 prüfen |


## 43. Version 3.7.0 (umgesetzt 16.12.2026)

Umgesetzt nach 42.1 (N1, N2, N4, N6) und 41 (F9, F10, F11, Zeitsprung-Text). Der Patch 3.5.1 ist darin aufgegangen. Die für 3.6.0 geplanten Punkte (F8 Büro-Menü, R1, R2) stehen jetzt bei 3.8.0.

### 43.1 Zwangsrückzug (N2, Total Warfare S. 258)

- **Kampfunfähig** (`Mech.crippled()`):
  - Mech: Seitentorso zerstört, 2 Reaktortreffer, Reaktor- und Gyrotreffer, Sensoren ausgefallen, Strukturschaden an 3 Gliedmaßen, 2 Torsozonen mit Strukturschaden ohne Frontpanzerung, 4 Pilotentreffer, keine einsatzfähige Waffe mehr.
  - Fahrzeug: eine Zone ohne Panzerung oder keine Waffe mehr.
  - Infanterie: drei Viertel der Soldaten verloren.
- **Wer sich zurückzieht:** nur Einheiten eines KI-Teams. Nie der Boss, Brakk (der hat seine eigene Flucht seit 3.0.0) und das Ziel eines Attentats. Wer schon kampfunfähig ins Gefecht kommt (etwa ein vorbeschädigtes Fahrzeug ohne Panzerung in einer Zone), ist ausgenommen.
- **Ablauf:**
  - Am Ende jeder Runde wird geprüft. Das Protokoll meldet „⚑ G2 … ist kampfunfähig (Grund) und zieht sich zum Kartenrand zurück“, in der Einheitenliste steht „zieht ab“.
  - Die KI zieht dann so schnell wie möglich zum eigenen Kartenrand (oben) und schießt weiter, wenn sich etwas bietet.
  - Erreicht sie den Rand, verlässt sie das Schlachtfeld und verschwindet von der Karte, ohne Wrack. Das gilt jetzt auch für Brakks Flucht; bisher blieb dort ein Wrack gezeichnet.
  - Eine Einheit, die liegt oder sich nicht bewegen kann, bleibt stehen.
- **Folgen:**
  - Ein Gegner, der sich zurückgezogen hat, zählt als besiegt. Die Erfahrung bekommt, wer ihn zuletzt getroffen hat.
  - Er hinterlässt kein Wrack und keine Bergung. Wer bergen will, muss ihn vorher stellen.
- **Einstellung:** „Zwangsrückzug kampfunfähiger Gegner“ (Gruppe Gegner) ist bei allen Voreinstellungen an. Im ersten Kampf gilt sie nie, denn der UrbanMech gehört zur Geschichte. Im Scharmützel gilt sie für KI-Teams.

### 43.2 Ehrentaten (N4)

Jede Tat zählt einmal je Karriere. Die Ehre kommt fest zur Abrechnung dazu, ohne den Faktor der Voreinstellung. Die Ehrenhalle zählt, wie oft jede Tat schon erreicht wurde.

| Ehrentat | Bedingung | Ehre |
|---|---|---|
| Kopfjäger | einen Gegnermech durch Kopftreffer oder Pilotentreffer ausschalten | 2 |
| Ohne Kratzer | einen Kampf gewinnen, ohne dass die Lanze Schaden nimmt | 3 |
| David gegen Goliath | mit dem eigenen Mech einen Gegner ausschalten, der mindestens 20 t schwerer ist | 3 |
| Zäh wie Leder | einen Kampf gewinnen, obwohl der eigene Mech am Ende unter 30 % heil ist | 3 |
| Ganze Lanze | in einem Kampf 4 oder mehr Gegner besiegen | 3 |
| Siegesserie | 5 Kämpfe hintereinander gewinnen, ohne Rückzug dazwischen | 4 |
| Elitejäger | einen Elite-Kontrakt gewinnen, ohne dass eine eigene Einheit ausfällt | 4 |
| Gut gepolstert | ₡ 250.000 auf einmal in der Kasse | 3 |
| Schuldenfrei | die Schulden ganz tilgen | 8 |
| Unbeugsam | einen Akt auf Hart schaffen | 8 |

- Eine neue Tat erscheint sofort im Kampfergebnis oder bei der Sondertilgung: „★ Ehrentat „…“: +n Ehre am Ende der Karriere“.
- Sie steht in der Chronik und in der Abrechnung, in der Ehrenhalle als eigener Abschnitt EHRENTATEN, in der Liste der früheren Läufe mit ★.

### 43.3 Zug zurücknehmen (N1)

- **Freischaltung** der Ehrenhalle: Stufe 1 für 20 Ehre (einmal je Gefecht), Stufe 2 für 30 Ehre (zweimal). Sie gilt wie alle Freischaltungen ab der nächsten Karriere und im Scharmützel gegen die KI.
- **Bedienung:** Nach einer eigenen Bewegung erscheint oben in der Aktionsleiste „↶ Letzte Bewegung zurücknehmen (noch n×)“. Das geht, solange im selben Zug noch nicht gewürfelt wurde. Danach darf man neu ziehen, die Waffenerklärungen beginnen neu.
- **Technik:** Vor jeder eigenen Bewegung sichert die Oberfläche den Gefechtsstand (Snapshot seit 3.1.0). Sie vergleicht den Zufallsstand: Hat sich etwas geändert (eine Pilotenprobe, ein Sturz der KI, Abhandlung der Waffen), gibt es kein Zurück. So lassen sich keine Würfe neu würfeln.

### 43.4 Rufnamen, Funksprüche und kompakter Bericht (N6)

- **Rufname:** Nach dem ersten Abschuss bekommt ein Pilot einen Rufnamen aus einer festen Liste (Funke, Hagel, Anker, Dachs …), ohne Doppelte: „Erster Abschuss: Die Truppe nennt Jory ab jetzt „Anker“.“ Angezeigt als Jory „Anker“ Kast in der Truppe und in der Chronik.
- **Funksprüche:** Eigene Piloten melden sich im Bericht unter ihrem Rufnamen (vorher mit dem Vornamen), etwa „» Anker: „Der ist erledigt!““.
  - Anlässe: Abschuss, Gegner flieht, Zone verloren, Treffer in die Struktur, Sturz, Pilotentreffer, Abschaltung, Ausstieg, Ausfall.
  - Je Einheit und Bericht höchstens ein Spruch, der wichtigste. Der Text ist fest je Zug und braucht keinen Würfel.
- **Kompakter Bericht** (das Protokoll bleibt ausführlich):
  - Fehlschüsse auf dasselbe Ziel stehen in einer Zeile: „→ G1 Hunchback: daneben · PPK (6/19), ML (3/19)“ (Wurf/Zielwert in Klammern, damit sie sich nicht mit der Zahl am Waffensymbol mischen).
  - Ein Treffer steht mit Raketen und Schaden in einer Zeile: „→ G1 Hunchback: LSR-10 TREFFER (19/13) · 3/10 Raketen · 3 Rechtes Bein, 2 Linker Torso (Heck)“.
  - Hitze kurz: „Hitze 3 → 6 (+15, −12)“. Hitze 0 → 0 entfällt, ebenso leere Abschnitte und Seiten.

### 43.5 Aus dem Testspiel (41: F9, F10, F11)

- **F9:** Vor dem ersten Kampf sind Feldreparatur und Pilotenverbesserung gesperrt (`Career.prologue_lock()`). Der Knopf „Feldreparatur“ ist ausgegraut und erklärt beim Antippen den Grund. Die Truppe kann man ansehen, aber nicht steigern. Die Sondertilgung bleibt erlaubt, weil sie die Geschichte nicht stört.
- **F10:** Solange die Wiedergabe läuft, steht in der Aktionsleiste „Ablauf läuft … Karte antippen überspringt“. Haupt- und Kartenknöpfe sind gesperrt. Danach kommt der Bericht, erst dann die Knöpfe der nächsten Phase.
- **F11:**
  - Das Grundtempo ist langsamer: Schuss 0,7 s statt 0,42 s, Abstand 0,45 s statt 0,26 s, Schadenszahl 1,5 s statt 0,95 s.
  - In den Einstellungen gibt es „An / Aus“ und einen Schieberegler mit fünf Stufen: Sehr langsam × 0,5, Langsam × 0,75, Normal × 1, Schnell × 1,5, Sehr schnell × 2,5.
  - Die alte Einstellung „Schnell“ wird zu „Sehr schnell“.
- **Zeitsprung:** Der Text nennt Jory nur, wenn er lebt (mit Rufnamen). Ist er gefallen: „Jorys Platz am Funkgerät ist leer geblieben“; hat er die Truppe verlassen: „Jory ist längst seiner Wege gegangen“.

### 43.6 Neue Mechs (generisches Token)

| Mech | Klasse | t | Bewegung | Waffen | WT |
|---|---|---|---|---|---|
| Spider SDR-5K | leicht | 30 | 8/12/6 | ML, 2 × MG | 10 |
| Trebuchet TBT-5J | mittel | 50 | 5/8/5 | LSR-15, 3 × ML | 15 |
| Orion ON1-V | schwer | 75 | 4/6/– | AK/10, LSR-15, 2 × KSR-4, 2 × ML | 10 |
| Stalker STK-3H | überschwer | 85 | 3/5/– | 2 × LSR-20, 2 × KSR-6, 4 × ML | 20 |

IDs für Bilder: `spider5k`, `trebuchet5j`, `orion1v`, `stalker3h`. Jetzt 97 Mechs.

### 43.7 Simulation

40 Karrieren je Variante, Normal, KI-Pilot, Akt I (`scratchpad/sim/sim370.gd`):

| Variante | Ø Stationen | Ø Siege | Akt geschafft |
|---|---|---|---|
| 3.7.0 mit Zwangsrückzug | 5,1 | 2,6 | 0/40 |
| 3.7.0 ohne Zwangsrückzug | 4,8 | 2,3 | 0/40 |

Der Rückzug macht die Karriere etwas leichter: Kämpfe enden früher, die eigene Lanze nimmt weniger Schaden. Dafür fehlt die Bergung der Geflohenen. Normal bleibt deshalb unverändert.

### 43.8 Tests

- `_test_v370`, 28 Prüfungen:
  - Sperre vor und nach dem ersten Kampf.
  - Kampfunfähig nach Total Warfare: Seitentorso, Gliedmaßen, Pilot, Fahrzeug.
  - Rückzug: nur die KI, Ausnahmen, Weg zum Rand, Verlassen des Schlachtfelds.
  - Optionen der Karriere: erster Kampf, Kontrakt, Einstellung aus.
  - Abschuss durch Rückzug, Rufname, Name mit Rufnamen.
  - Ehrentaten: einmal je Karriere, fest ohne Faktor, in der Ehrenhalle; Geld und Schulden; Kopfjäger.
  - Freischaltung „Zug zurücknehmen“ in zwei Stufen.
  - Funk: ein Spruch je Einheit, Gegner funken nicht.
  - Kompakter Bericht, Zähler fürs Zurücknehmen, Zeitsprung-Text, Tempo-Stufen, neue Varianten.
- **Ältere Tests:** Sie reparieren und steigern gleich nach `new_game`. Sie schalten die Sperre mit `Career.prologue_lock_off` ab.
- **UI-Rauchtest:**
  - Vor dem ersten Kampf ist das Steigern gesperrt.
  - Während der Wiedergabe ist die Aktionsleiste gesperrt.
  - Zug zurücknehmen über die Oberfläche.
  - Tempo-Regler in den Einstellungen.
  - Ehrentaten und „Zug zurücknehmen“ in der Ehrenhalle.

### 43.9 Stand nach 3.7.0

Nächster Schritt: 3.8.0 mit dem Büro-Menü (F8; die Frage aus 41.6, wer das Bild zeichnet, ist noch offen), R1 Pilotenmerkmale und Moral mit dem gezielten Schuss (N3) und R2 Verletzungen mit Ausfallzeit.

Nachtrag 17.12.2026: 3.8.0 wurde übersprungen. Das Büro-Menü, R1 mit N3 und R2 stehen jetzt bei 3.10.0, N9 und N10 bei 3.11.0.


## 44. Version 3.9.0 (umgesetzt 17.12.2026)

Umgesetzt nach 42.1: N5 Erzfeinde und N11 Feuer und Rauch. Dazu der Wunsch des Nutzers vom 17.12.2026, die Feldreparatur auf dem Entscheidungsbildschirm zu streichen.

### 44.1 Reparieren nur noch über den Hangar

- Der Knopf „Feldreparatur“ auf dem Pfad ist weg. Er reparierte nur den Hauptmech und tat sonst dasselbe wie der Hangar.
- Der Hangar-Knopf zeigt jetzt, wie viele Mechs eine Reparatur brauchen („Hangar 2/4 · Lanze 2“ und darunter „1 Reparatur offen“).
- Im Hangar hat jeder Mech den Knopf „Reparieren“ mit der Zahl offener Schäden. Es gilt der Preis der Feldreparatur; günstiger repariert die Werkstatt in ihrem Reiter „Reparieren“. Vor dem ersten Kampf ist der Knopf gesperrt (F9).
- Das Tutorial nennt den Hangar als Ort für Reparaturen unterwegs.

### 44.2 Feuer und Rauch (N11)

Total Warfare enthält keine Feuerregeln, sie stehen in Tactical Operations. Das Buch liegt nicht vor. Umgesetzt ist eine vereinfachte Fassung nach Tactical Operations, auf W20 umgerechnet:

- **Was brennt:** lichter Wald (3 Runden), dichter Wald (5 Runden) und Gebäude (bis sie einstürzen). Offenes Gelände, Wasser und Geröll brennen nicht.
- **Zünden (Wurf W20 ≥ Zielwert):**
  - Flammenwerfer auf ein Ziel in Wald oder Gebäude: 9 bei Treffer, 13 bei Fehlschuss.
  - Energiewaffe (Laser, PPK) mit einer natürlichen 1 auf ein Ziel im Wald: 13.
  - Zerstörter Mech oder zerstörtes Fahrzeug in Wald oder Gebäude: 11 (brennendes Wrack).
  - Umgebung: Regen und Sturm +4, Eis +6, Sumpf +3, Wüste −3, Vulkan −4.
- **Wind:** Jede Karte hat eine Windrichtung. Sie wird nach der Karte gezogen, die Karte selbst bleibt wie vorher. Wenn es brennt, zeigt die Initiativzeile „Feuer, Wind nach …“.
- **Endphase:**
  - Funkenflug: das Nachbarfeld mit dem Wind fängt mit 14 Feuer, die beiden schrägen Nachbarfelder mit 17.
  - Abbrennen: dichter Wald wird licht, lichter Wald wird offenes Gelände („nur Asche bleibt“).
  - Ein brennendes Gebäude verliert 5 Festigkeit je Runde und stürzt am Ende ein. Einsturzschaden gibt es wie bei Beschuss.
- **Rauch:** dicht im brennenden Feld, licht ein Feld mit dem Wind. Rauch zählt in der Sichtlinie wie Wald: dicht 2, licht 1. Ab 3 (Wald und Rauch zusammen) gibt es keine Sicht. Steht das Ziel im Rauch, zählt das wie Wald im Zielfeld („Ziel im Rauch“).
- **Einheiten im Feuer:** Ein Mech bekommt +5 Hitze in der Hitzephase. Ein Fahrzeug nimmt 2 Schaden vorn. Infanterie verliert 1 bis 5 Soldaten.
- **KI:** Sie meidet brennende Felder. Fahrzeuge und Infanterie meiden sie stärker.
- **Anzeige:** Flammen im Feld, graue Rauchschwaden. Die Feldbeschreibung zeigt „BRENNT (noch n Runden)“ oder „dichter / lichter Rauch“.
- Feuer, Rauch und Wind stehen im gesicherten Gefecht und überstehen das Fortsetzen.

### 44.3 Erzfeinde (N5)

- **Entstehung:**
  - Ein Gegner wird zum Erzfeind, wenn er sich zurückgezogen hat (Zwangsrückzug, Chance 60 %).
  - Nach einem eigenen Rückzug oder einem verlorenen Auftrag wird immer der schwerste überlebende Gegnermech zum Erzfeind.
  - Nur in Kontrakten und Elite-Kontrakten, nie Boss, Brakk, Fahrzeug oder Infanterie.
  - Höchstens 2 lauern gleichzeitig. Zwischen zwei neuen Erzfeinden liegen mindestens 3 Kämpfe.
- **Name:** Vorname, Nachname und Rufname (Schlitzer, Aasgeier, Natter, Kralle, Schakal, Stahlzahn, Bluthund, Hyäne, Viper, Sense). Dazu der Grund („ist dir bei „…“ entkommen“ oder „hat dich bei „…“ vom Feld gejagt“).
- **Rückkehr:**
  - Er lauert auf einer Kampfstation mindestens 2 Reihen voraus, die von der aktuellen Position noch erreichbar ist. Er wählt eine der nächsten drei passenden Reihen, nie Feldzug, Attentat, Boss oder Brakks Elite-Kontrakt.
  - Lässt der Spieler die Station links liegen, sucht er sich eine neue.
  - Er ersetzt den schwersten gewöhnlichen Mech der Station.
  - Bei jeder Rückkehr fährt er einen Mech, der 5 bis 15 t schwerer ist. Sein Pilot wird eine Stufe besser (Grün → Regulär → Veteran); bei der Entstehung wird nur der Mech schwerer.
  - Er wird auch in Akt II weitergeführt.
- **Kennzeichnung:**
  - Roter Totenkopf ☠ an der Station auf dem Pfad. Die Vorschau zeigt „☠ ERZFEIND …“, auch wenn die Station noch verdeckt ist.
  - Die Einsatzbesprechung nennt den Grund und den Lohn.
  - In der Gegnerliste steht „☠ ERZFEIND Name „Rufname“ … · Siege gegen ihn n/2“.
  - Im Kampf: Rufname als Einheitenname, doppelter roter Ring mit ☠ auf der Karte, „☠ ERZFEIND“ im Kader und eine Ankündigung zu Beginn im Protokoll.
  - Er funkt mit „«“ und eigenen Sprüchen; die eigenen Piloten funken mit „»“.
  - Die Truppe listet unter „☠ ERZFEINDE“ alle mit Stand und Ort.
  - Die Chronik nennt alle.
- **Siege:**
  - Ein Sieg zählt, wenn der Kampf gewonnen ist und der Erzfeind ausgeschaltet ist, egal wie (auch Zwangsrückzug).
  - Nach dem ersten Sieg entkommt er immer und kommt stärker zurück.
  - Überlebt er oder verliert der Spieler, wird er ebenfalls stärker.
- **Zweiter Sieg (Bonus):**
  - Kopfgeld ₡ 20.000 + ₡ 1.000 je Tonne seines Mechs.
  - Sein Mech liegt als Trophäe in der Bergung und kostet kein Bergungsrecht (auch nach einem Rückzug; ein zerstörter Mech kommt als Wrack).
  - Neue Ehrentat „Erzfeind bezwungen“ (+5 Ehre).
- **Einstellung:** „Erzfeinde“ in der Gruppe Gegner, an in allen Voreinstellungen.
- **Brakk:** Der wiederkehrende Gegner aus Akt II bleibt davon getrennt.

### 44.4 Neue Mechs (generisches Token)

| Mech | Klasse | t | Bewegung | Waffen | WT |
|---|---|---|---|---|---|
| Javelin JVN-10F „Fire Javelin“ | leicht | 30 | 6/9/6 | 4 × ML | 12 |
| Wolverine WVR-6M | mittel | 55 | 5/8/5 | GL, KSR-6, 2 × ML | 14 |
| Warhammer WHM-6K | schwer | 70 | 4/6/– | 2 × PPK, KSR-6, 2 × ML, 2 × KL | 20 |
| Victor VTR-9A | überschwer | 80 | 4/6/4 | AK/20, KSR-4, 2 × ML, MG, 2 × FW | 15 |

IDs für Bilder: `javelin10f`, `wolverine6m`, `warhammer6k`, `victor9a`. Jetzt 101 Mechs. Der Victor 9A trägt zwei Flammenwerfer und kann damit Wald und Gebäude anzünden.

### 44.5 Simulation

30 Karrieren je Variante, Normal, KI-Pilot mit zufälliger Wegwahl, Akt I (`scratchpad/sim/sim390.gd`, mit `SEEK=1` steuert der KI-Pilot den ☠ an):

| Variante | Ø Stationen | Ø Siege | Erzfeinde | Begegnungen | Siege gegen sie |
|---|---|---|---|---|---|
| 3.9.0 mit Erzfeinden | 4,3 | 2,1 | 10 | 2 | 2 |
| 3.9.0 ohne Erzfeinde | 4,5 | 2,2 | 0 | 0 | 0 |
| 3.9.0, ☠ angesteuert | 4,1 | 2,1 | 10 | 3 | 2 |

- Die KI-Karrieren sind kurz (Ø 4 bis 5 Stationen). Ein Erzfeind entsteht meist nach einem Rückzug, und viele dieser Karrieren enden bald danach. Deshalb gibt es wenige Begegnungen; bezwungen wurde in der Simulation keiner.
- Die erste Fassung legte den Erzfeind auf eine Station, die nur vom aktuellen Standort aus erreichbar war; nach der nächsten Abzweigung sprang er oft weit nach vorn. Jetzt nimmt er die Station, die von den meisten nächsten Wahlmöglichkeiten aus erreichbar ist, und davon die nächste Reihe.
- Der Schwierigkeitsunterschied ist klein (0,2 Stationen). Normal bleibt unverändert.
- Feuer: In 40 KI-Gefechten mit zufälligen Lanzen (jedes vierte mit Victor 9A und Firestarter) brannte es in 18. Darauf wurde der Zielwert für den Streuschuss-Brand von 11 auf 13 erhöht.

### 44.6 Tests

- `_test_v390`, 23 Prüfungen:
  - Feuer: was brennt, Dauer, Rauch im Feld und mit dem Wind, Feldbeschreibung.
  - Rauch in der Sichtlinie: dicht 2, Sperre ab 3, Ziel im Rauch.
  - Feuerphase: Wald brennt herunter, Gebäude verliert Festigkeit und stürzt ein, Fahrzeug und Infanterie nehmen Schaden, Mech +5 Hitze.
  - Zünden mit Wurf, nur auf brennbarem Feld; Umgebung; Initiativzeile; Feuer im gesicherten Gefecht; KI meidet Feuer.
  - Erzfeind: Entstehung nach Rückzug, Platz auf dem Pfad, Kennzeichnung in Vorschau, Einsatzbesprechung und Gegnerliste, Abklingzeit, Spielstand.
  - Erzfeind im Kampf: Rufname, Funk mit „«“, Ankündigung.
  - Erster Sieg: er entkommt schwerer. Zweiter Sieg: Kopfgeld, Trophäe zum Nulltarif, Ehrentat, Chronik.
  - Neue Varianten.
- **UI-Rauchtest:**
  - Reparieren je Mech im Hangar, keine Feldreparatur auf dem Pfad.
  - Erzfeinde in der Truppe.

### 44.7 Stand nach 3.9.0

Nächster Schritt: 3.10.0 mit dem Büro-Menü (F8; die Frage aus 41.6, wer das Bild zeichnet, ist noch offen), R1 Pilotenmerkmale und Moral mit dem gezielten Schuss (N3) und R2 Verletzungen mit Ausfallzeit.

Nachtrag 17.12.2026: Die Frage aus 41.6 ist entschieden. Ich habe das Büro-Bild selbst gezeichnet (`assets/ui/menu_office.svg`, ohne Text, austauschbar), siehe 45.1.

## 45. Version 3.10.0 (umgesetzt 17.12.2026)

Inhalt aus 41 und 42.1: das Hauptmenü als Büro-Szene (F8), Pilotenmerkmale und Moral (R1) mit dem gezielten Schuss (N3), Verletzungen mit Ausfallzeit (R2). Dazu vier neue Mechvarianten und die Korrektur einer doppelten Banshee.

### 45.1 Hauptmenü als Büro (F8)

- Das Bild `assets/ui/menu_office.svg` (720 × 1280) zeigt das Büro des Lanzenchefs. Es enthält keinen Text; Titel, Beschriftungen, Pokale, Ehre und Versionsschild zeichnet das Spiel darüber (`scripts/ui/office_view.gd`).
- Antippbare Bildteile:

  | Bildteil | Startet | Hinweis im Bild |
  |---|---|---|
  | Mech hinter dem Hangarfenster | Karriere (neu oder fortsetzen) | Mit Spielstand gehen die Scheinwerfer an |
  | Pilotenhelm am Haken | Scharmützel | – |
  | Vitrine | Ehrenhalle | Pokale je abgeschlossener Karriere (Gold: Karriere abgeschlossen, Silber: Akt II erreicht, sonst Bronze; höchstens 8) und die Ehre |
  | Aktenordner | Protokolle | – |
  | Terminal | Einstellungen | – |

- Der erste Tipp wählt aus: Der Gegenstand bekommt einen Rahmen, unten erscheinen Erklärung und Startknopf. Der zweite Tipp auf denselben Gegenstand startet. Ein Tipp daneben hebt die Auswahl auf.
- Unter Einstellungen → Hauptmenü lässt sich auf das klassische Menü mit Knöpfen umschalten.

### 45.2 Pilotenmerkmale (R1)

Jeder Pilot hat ein Merkmal. Angeworbene haben mit 35 % zusätzlich ein schlechtes. Ausgewürfelt wird beim ersten Abruf, fest nach Karriere-Seed und Name. Alte Spielstände bekommen so dieselben Merkmale wie bei einem Neustart. Der Hauptpilot hat immer genau ein gutes Merkmal, Jory Kast ist Draufgänger.

| Merkmal | Wirkung |
|---|---|
| Standfest | Pilotenproben −2 |
| Draufgänger | Nahkampf −2, aber Pilotenproben +2 |
| Scharfschütze | Gezielter Schuss sitzt ab W20 9 statt 12; weite Reichweite −1 |
| Kaltblütig | Hitzezuschlag beim Zielen halbiert |
| Springer | Schießen nach einem Sprung −2 |
| Eiserner Schädel | Bewusstseinswurf −3 |
| Genügsam | Halber Lohn |
| Hitzkopf (schlecht) | Hitzezuschlag beim Zielen +1 |
| Wehleidig (schlecht) | Bewusstseinswurf +3 |
| Anspruchsvoll (schlecht) | Lohn × 1,5 |

Merkmale stehen in der Pilotenübersicht, bei der Pilotenwahl in der Einsatzbesprechung und bei den Bewerbern im Personalbüro; dort steht auch der angepasste Lohn.

### 45.3 Moral (R1)

Die Moral reicht von −3 bis +3: Am Ende, Mürrisch, Gedrückt, Ruhig, Zuversichtlich, Begeistert, Unaufhaltsam. Neue Piloten beginnen bei 0.

| Anlass | Moral |
|---|---|
| Sieg | +1 für alle Piloten |
| Rückzug oder Niederlage | −1 für alle |
| Eigener Mech zerstört oder Notausstieg | zusätzlich −1 |
| Gefallene Kameraden | −1 je Gefallenem, höchstens −2, für alle |
| Rate mit Löhnen nicht bezahlt | −1 für alle außer dem Hauptpiloten |
| „Runde ausgeben“ in der Werkstatt | +1 für alle; ₡ 1.500 je Pilot, einmal je Werkstatt |

Wirkung auf die Zielwerte (kleiner ist besser):

| Moral | Schütze | Pilot |
|---|---|---|
| +3 Unaufhaltsam | −2 | −1 |
| +2 Begeistert | −1 | ±0 |
| −2 Mürrisch | +1 | ±0 |
| −3 Am Ende | +2 | +1 |

Ein Pilot (nicht der Hauptpilot), dessen Moral am Ende ist, verweigert den Einsatz. Er fängt sich nach einer Begegnung von selbst auf −2.

### 45.4 Gezielter Schuss (N3, Total Warfare S. 110)

- Nach Total Warfare nur gegen wehrlose Ziele: abgeschaltete Mechs oder Mechs mit bewusstlosem Piloten, nicht gegen Fahrzeuge oder Infanterie. Raketenwerfer zielen nie.
- In der Waffenphase erscheint dann unter den Waffen die Wahl der Zone (Aus, Kopf, Torso M/L/R, Arme, Beine).
- Auf den Kopf: Statt des Bonus von −4 auf unbewegliche Ziele (bei W20: −8) gilt +3 (bei W20: +6).
- Trifft die Waffe, sitzt der Treffer bei W20 ≥ 12 in der gewählten Zone; das entspricht 6–8 auf 2W6. Sonst wird die Zone normal gewürfelt. Als Scharfschütze reicht W20 ≥ 9.
- Die KI zielt gegen wehrlose Mechs auf den Mitteltorso.

### 45.5 Verletzungen mit Ausfallzeit (R2)

- Ein Pilot (nicht der Hauptpilot), der im Kampf neue Verletzungen bekommt, fällt danach aus. Die Dauer richtet sich nach der Gesamtzahl seiner Verletzungen:

  | Verletzungen | Ausfall |
  |---|---|
  | 1–2 | 1 Begegnung |
  | 3–4 | 2 Begegnungen |
  | 5 | 3 Begegnungen |

- Die Sanitäterin verkürzt jeden Ausfall um 1.
- Gezählt wird ab der nächsten Begegnung. Nach jeder weiteren Begegnung sinkt der Ausfall um 1.
- Ausruhen in der Werkstatt (₡ 5.000) heilt wie bisher eine Verletzung und verkürzt zusätzlich den Ausfall um 1.
- Ausgefallene Piloten stehen nicht in der Lanze und lassen sich nicht einteilen. Der Grund steht in der Pilotenübersicht, im Hangar und in der Einsatzbesprechung.
- Der Hauptpilot fällt nie aus, sonst stünde die Karriere still.

### 45.6 Neue Mechs (generisches Token) und doppelte Banshee

| Mech | Klasse | t | Bewegung | Waffen | WT |
|---|---|---|---|---|---|
| Panther PNT-8Z | leicht | 35 | 4/6/4 | GL, KSR-4 | 14 |
| Shadow Hawk SHD-2K | mittel | 55 | 5/8/3 | PPK, LSR-5 | 17 |
| Archer ARC-2K | schwer | 70 | 4/6/– | 2 × GL, 2 × LSR-15 | 12 |
| Charger CGR-1L | überschwer | 80 | 5/8/– | GL, 2 × ML | 10 |

- IDs für Bilder: `panther8z`, `shadowhawk2k`, `archer2k`, `charger1l`.
- Die 3.5.0 eingeführte „Banshee BNC-3E“ war eine Doppelung der Banshee aus 1.2.0: gleiches Modell, gleiche Ausrüstung. Sie wird jetzt durch die **Banshee BNC-3Q** ersetzt (95 t, 4/6/–, AK/20, KL, 12 WT; ID für ein Bild: `banshee3q`).
- Alte Spielstände mit der doppelten Banshee laden weiter; zur Auswahl steht sie nicht mehr.
- Jetzt 105 Mechs.

### 45.7 Simulation

30 Karrieren, Normal, KI-Pilot mit zufälliger Wegwahl, Akt I (`scratchpad/sim/sim3100.gd`):

| Variante | Ø Stationen | Ø Siege |
|---|---|---|
| 3.9.0 (44.5) | 4,3 | 2,1 |
| 3.10.0 mit Merkmalen, Moral, Ausfallzeit und gezieltem Schuss | 4,8 | 2,3 |

- Der Unterschied liegt innerhalb der Streuung: Die Karrierelängen reichen von 1 bis 12 Stationen, bei 30 Läufen entspricht das etwa ±0,6.
- Gute Moral nach Siegen hilft etwas. Ausfälle verletzter Piloten und schlechte Moral nach Niederlagen gleichen das aus, weil die KI-Karrieren meist mit einer Niederlage kippen.
- Normal bleibt unverändert.

### 45.8 Tests

- `_test_v3100`, 21 Prüfungen:
  - Gezielter Schuss: nur gegen wehrlose Mechs, Kopfzuschlag, Raketen ausgenommen, Treffer und Fehlschläge, nach der Erklärung verbraucht, KI zielt auf den Mitteltorso.
  - Merkmale: fest je Seed und Name, Hauptpilot nur gut, Jory Draufgänger, alte Spielstände, Anteil schlechter Merkmale, Lohn, Wirkung im Nahkampf, bei Hitze und in der Pilotenprobe.
  - Moral: Zuschläge, Übernahme in den Kampf, Sieg und Rückzug, „am Ende“ verweigert und fängt sich, Runde ausgeben.
  - Ausfallzeit: nach neuen Verletzungen, Ablauf, Sanitäterin, Ausruhen, Hauptpilot nie.
  - Büro: Bildteile überlappen nicht, erst wählen, dann starten.
  - Neue Mechs und Banshee-Ersatz.
- **UI-Rauchtest:** Büro-Menü (jedes Bildteil antippen, Ehrenhalle über zweiten Tipp, Einstellungen über den Startknopf). Die übrigen Prüfungen laufen mit dem klassischen Menü.

### 45.9 Stand nach 3.10.0

Nächster Schritt: 3.11.0 mit N9 Mech-Kodex und N10 Wappen der Truppe.

### 45.10 Hotfix 3.10.1 (17.12.2026)

Der Nutzer hat Bilder für alle 32 Mechvarianten geliefert, die bisher das generische Token zeigten: `locust1e`, `stinger3g`, `wasp1k`, `commando1b`, `javelin10f`, `spider5k`, `jenner7f`, `panther8z`, `phoenixhawk1k`, `centurional`, `hunchback4h`, `trebuchet5j`, `griffin1s`, `wolverine6m`, `shadowhawk2d`, `shadowhawk2k`, `dragon1c`, `catapultc4`, `thunderbolt5se`, `crusader3d`, `warhammer6d`, `warhammer6k`, `marauder3d`, `orion1v`, `archer2k`, `awesome8t`, `victor9a`, `battlemaster1d`, `stalker3h`, `atlasrs`, `charger1l`, `banshee3q`.

- Die Dateinamen stimmten bereits mit den IDs überein; umbenannt werden musste nichts.
- Alle 105 wählbaren Mechs haben jetzt ein eigenes Bild. Ein Test in `_test_v3100` prüft das.
- Neue Mechs ab 3.11.0 zeigen wieder das Token, bis ihr Bild kommt.

### 45.11 Hotfix 3.10.2 (17.12.2026)

**Fehler aus dem Testspiel:** Die Einstellungen ließen sich nicht scrollen. Mit den neuen Einträgen (Hauptmenü in 3.10.0, Tempo, Vibration, Tutorial) war die Seite länger als der Bildschirm. Der Knopf „Zurück“ lag unter dem Rand, man kam aus den Einstellungen nicht mehr heraus.

- **Einstellungen:** Die Einträge liegen in einem Scrollbereich, Titel und „Zurück“ bleiben stehen. Nach einer Auswahl wird die Seite neu gezeichnet und behält dabei die Scrollposition.
- **Alle Menüseiten:**
  - Zwölf weitere Seiten hatten keinen Scrollbereich: Prolog, Ereignis und Ergebnis, Rückzug, Kartenwahl, Spielende, Aktende, Logbuch, Zeitsprung, Wegwahl, Hinweisseiten wie „Unterwegs“ und „Bergung“, das klassische Hauptmenü und die Scharmützel-Aufstellung.
  - Läuft eine Seite über den sichtbaren Bildschirm hinaus, kommt ihr Inhalt jetzt automatisch in einen Scrollbereich (`main._fit_page`). Die Knöpfe am Ende bleiben unten im Bild.
  - Kurze Seiten bleiben unverändert. Das gilt auch für künftige Seiten.
- **UI-Rauchtest:**
  - Einstellungen: scrollbar, „Zurück“ im Bild, Auswahl behält die Position.
  - Eine Hinweisseite mit 40 Zeilen scrollt, „Weiter“ bleibt im Bild, eine kurze Seite bleibt ohne Scrollbereich.

## 46. Prüfung: Umsetzung von 4.0.0, Akt 3 „Für die Zukunft“ (17.12.2026)

Grundlage: die Skizze des Nutzers (`kampagnen idee.md`), der Vorschlag 31.3, N12 aus 42.1 („mit 4.0.0 prüfen“) und der heutige Code.

### 46.1 Befund

**Was schon trägt:**

- Akt II ist sauber vom Akt I getrennt: eigene Datei `scripts/core/act2.gd` (Welten, Texte, Verhandlung), Übergang über `start_act2()` mit Zeitsprung, Truppenname und neuem Pfad. Akt III kann demselben Muster folgen (`act3.gd`, `start_act3()`).
- Bausteine für die Heimatbasis gibt es schon: Hangar-Ausbau (4 → 8 Plätze), Lager-Ausbau (30 → 60 t), Personal (Techniker, Sanitäterin), Ruf je Partei, Moral, Ausfallzeit.
- Das Büro-Menü (3.10.0) ist als Ort für die Heimatbasis vorbereitet (41.1: „Ausbaustufen sind im Büro sichtbar“).
- Feldzug, Vertragsverhandlung, Erzfeinde und Sonderaufträge lassen sich für Langzeitverträge wiederverwenden.

**Was fehlt oder stört:**

| Nr. | Befund | Folge |
|---|---|---|
| B1 | Nach Brakks Fall wird der Speicherstand gelöscht (`career_ui.gd`, Seite „Karriere abgeschlossen“). | Das Ende von Akt II muss in Akt III übergehen. Bereits abgeschlossene Karrieren lassen sich nicht fortsetzen. |
| B2 | Etwa 48 Abfragen `act == 2` / `act == 1` in `career.gd`, z. B. Verhandlung, VTOL-Anteil, Gegnerstärke, Bankbote, Boss-Texte. | Jede einzeln prüfen: gilt sie ab Akt II (`act >= 2`) oder nur in Akt II? |
| B3 | `career.gd` hat fast 5.000 Zeilen. | Akt III und Basis in eigene Dateien (`act3.gd`, `base.gd`). |
| B4 | Ohne Schulden fehlt in Akt III der wirtschaftliche Druck; die Raten sind nach Akt II erledigt. | Neuer Druck nötig: Unterhalt der Basis und Löhne statt Raten. |
| B5 | KI-Karrieren in der Simulation kommen im Schnitt 4–5 Stationen weit, Akt III erreicht keine. | Für Tests, Simulation und Screenshots braucht es einen Direktstart in Akt III mit erzeugter Veteranentruppe. |
| B6 | Für Akt III ist kein Gegenspieler und kein Finale festgelegt. Die Skizze sagt nur: Zukunft schaffen, am Ende Ruhestand. | Entscheidung des Nutzers nötig (46.4 Frage 1). |
| B7 | Pokale im Büro: Gold = „Karriere abgeschlossen“ (heute Ende Akt II). | Stufen neu: Bronze Akt I, Silber Akt II abgeschlossen, Gold Ruhestand nach Akt III. |
| B8 | Die neue Bildprüfung aus 3.10.1 („alle Mechs haben ein eigenes Bild“) scheitert, sobald neue Mechs mit Token kommen. | Prüfung lockern: nur Mechs bis 3.10.0. |

**Zeit und Hintergrund** · Akt II spielt 3028. Im Verlauf von Akt III beginnt die Clan-Invasion. Für den Übergang in die Jahre 3049/3050 ist ein Zeitsprung einzuplanen. Der genaue Zeitpunkt im Akt ist offen. Die bisherige Beschränkung auf 3030–3035 entfällt.

### 46.2 Vorschlag für 4.0.0

1. **Übergang:**
   - Nach Brakks Fall endet Akt II, nicht die Karriere.
   - Danach folgen eine Seite „Zwei Jahre später“ (3030), Rückkehr nach Hesper IV und der Zeitsprung wie in 3.5.0.
   - Schulden sind getilgt, Hangar, Truppe, Lager und Deck gehen mit.
2. **Heimatbasis** auf Hesper IV, in der Werkstatt Voss. Ausbau mit Geld, 5 Module mit je 3 Stufen:

   | Modul | Wirkung (Vorschlag) |
   |---|---|
   | Hangar | Plätze 6 / 8 / 10 (ersetzt den heutigen Hangar-Ausbau) |
   | Werkstatt | Reparatur −15 % / −30 %, Neuaufbau ohne Wartezeit |
   | Kaserne | Piloten-Höchstzahl, Moral nach Rückkehr +1, Ausfallzeit −1 |
   | Akademie | Nachwuchs: Rekruten bekommen je Vertrag XP |
   | Kommandostand | Ein Vertragsangebot mehr, Vorschau eine Reihe weiter |

   - Die Basis ist im Büro sichtbar, etwa durch Ausbaustufen im Hangarfenster und Schilder an der Wand. Dafür zeichne ich Ebenen ins Büro-Bild.
   - Unterhalt je Vertrag nach Ausbaustufe. Das ist der neue wirtschaftliche Druck (B4).
3. **Langzeitverträge statt Einzelaufträgen:**
   - Akt III hat 12 Reihen in 3 Vertragsperioden zu je 4 Reihen.
   - Vor jeder Periode wählt man einen von 3 Verträgen, angezeigt auf einer **kleinen Sternenkarte mit 3 Welten** (N12 in leichter Form, ohne Reisezeit).
   - Vertragsarten:
     - **Garnison:** feste Welt und Umgebung, Verteidigungsaufträge, Sold je Begegnung.
     - **Schutzvertrag:** Konvoi- und Geleitaufträge.
     - **Überfall:** wenig Sold, viel Bergung.
   - Jeder Vertrag hat einen Auftraggeber (Ruf je Partei). Am Ende gibt es eine Abschlussprämie; ein Vertragsbruch (Rückzug aus Pflichtaufträgen) kostet Ruf und Prämie.
   - Zwischen den Perioden geht es zurück zur Basis: Werkstatt, Ausbau, Anwerben.
4. **Nachwuchs und Nachfolger:**
   - Rekruten sind billig, aber schwach (Schütze 6, Steuern 7) und wachsen über die Akademie.
   - Vor dem Finale bestimmt man einen Nachfolger, der die Truppe nach dem Ruhestand führt. Er ist die Brücke zu Akt 4.
5. **Finale und Ruhestand:**
   - Der Boss-Kampf von Akt III findet auf Hesper IV statt, mit Verteidigung der Basis (Gegner siehe 46.4 Frage 1).
   - Danach kommt die Seite „Ruhestand“ mit Rückblick: Basis, Truppe, Ruf, Gefallene, Nachfolger.
   - Ehre und Gold-Pokal werden vergeben.
   - Der Stand bleibt als **Vermächtnis** gespeichert, damit Akt 4 (5.0.0) daran anknüpfen kann.
6. **Schwierigkeit:**
   - Gegner schwerer als in Akt II (schwerster Gegner etwa +35 t gegenüber Akt I, öfter überschwere Mechs, mehr reguläre und Veteranenpiloten).
   - Mit Simulation über den Direktstart einstellen (B5).
7. **Vier neue Mechvarianten** mit Token, Bildprüfung lockern (B8).
8. **Tests:**
   - Neue Prüfungen: Übergang aus Akt II, alte Akt-II-Spielstände, Basis-Ausbau und Unterhalt, Vertragsperioden, Vertragsbruch, Nachwuchs, Finale und Vermächtnis.
   - Rauchtest und Screenshots über den Direktstart.

**Aufwand:** größer als 3.0.0. Neu sind zwei Systeme (Basis, Verträge), dazu Übergang, Finale, Texte und Balance. Deshalb gehört nur das Nötige in 4.0.0:

| Version | Inhalt |
|---|---|
| 4.0.0 | 46.2 Punkte 1–8: Akt III spielbar bis zum Ruhestand, Sternenkarte nur als Vertragsauswahl |
| 4.1.0 | volle Sternenkarte mit Reisezeit und -kosten (N12), Kommandorecht und Transport in der Verhandlung (KONZEPT 4) |
| später | Flashpoints (N8), wie in 42.1 entschieden |

Nach dem gültigen Versionsplan (32.4) kommt **3.11.0** (Mech-Kodex, Wappen) vor 4.0.0. Beides ist klein und unabhängig von Akt III.

### 46.3 Risiken

- **Spielstände:** Wer gerade in Akt II ist, geht nach Brakk in Akt III über. Wer Akt II schon abgeschlossen hat, hat keinen Stand mehr (B1). Möglicher Ausgleich: ein Direktstart in Akt III als Freischaltung der Ehrenhalle (46.4 Frage 5).
- **Balance:** Ohne Schulden kann Akt III zu leicht werden. Unterhalt und Vertragsbruch müssen das auffangen. Die Simulation ist nur über den Direktstart möglich.
- **Umfang der Abfragen (B2):** Eine übersehene `act == 2`-Abfrage verhält sich in Akt III wie Akt I. Abhilfe: alle Stellen einzeln prüfen und in Tests abdecken.

### 46.4 Offene Fragen an den Nutzer

1. **Gegenspieler und Finale von Akt III:** Wer bedroht die Zukunft der Truppe?
   - Vorschlag: ein Überfall eines großen Hauses auf Hesper IV nach dem Vierten Nachfolgekrieg; das Finale ist die Verteidigung der Basis.
   - Alternativen: eine rivalisierende Söldnertruppe, die Hesper als Garnison übernehmen will, oder die Reste des Varga-Konsortiums.
2. **Nach dem Ruhestand:** Bleibt der Stand als Vermächtnis für Akt 4 gespeichert (Vorschlag), oder endet die Karriere wie heute mit dem Löschen?
3. **Sternenkarte:** In 4.0.0 nur als Auswahl der Verträge, die volle Karte mit Reisen in 4.1.0 (Vorschlag)? Oder gleich vollständig in 4.0.0?
4. **Druck ohne Schulden:** Unterhalt der Basis je Vertrag (Vorschlag). Was passiert bei Pleite: Game Over oder Piloten kündigen und Module verfallen?
5. **Direktstart in Akt III** als Freischaltung der Ehrenhalle, mit erzeugter Veteranentruppe? Er hilft Spielern mit abgeschlossenen Karrieren und wird für Tests ohnehin gebaut.
6. **Reihenfolge:** Erst 3.11.0 (Mech-Kodex, Wappen), dann 4.0.0? Oder 3.11.0 in 4.0.0 aufnehmen?
7. **Altern (31.8 Frage 2):** Vorschlag: In Akt III altert niemand; die Werte des Helden sinken erst zum Beginn von Akt 4.

### 46.5 Entscheidungen des Nutzers (17.12.2026)

| Nr. | Frage | Entscheidung |
|---|---|---|
| 1 | Gegenspieler und Finale | Überfall eines großen Hauses auf Hesper IV, Finale ist die Verteidigung der Basis |
| 2 | Nach dem Ruhestand | Der Stand bleibt als Vermächtnis für Akt 4 gespeichert |
| 3 | Sternenkarte | Vorerst nur als Auswahl der Verträge; die volle Karte mit Reisen bleibt auf der Agenda, ohne feste Version |
| 4 | Pleite in Akt III | Game Over |
| 5 | Direktstart in Akt III | Nein, keine Freischaltung im Spiel. Für Tests, Simulation und Screenshots gibt es nur einen internen Testeinstieg, der im Spiel nicht erreichbar ist. |
| 6 | Reihenfolge | Erst 3.11.0 (Mech-Kodex, Wappen), dann 4.0.0 |
| 7 | Altern | In Akt III altert niemand; die Werte des Helden sinken erst mit Akt 4 |

Damit entfällt der Ausgleich aus 46.3 für Spieler mit abgeschlossenen Karrieren. Ihnen bleiben Ehrenhalle und Freischaltungen; Akt III erreicht man über eine neue Karriere oder einen laufenden Stand in Akt II. Der Plan in 46.2 gilt sonst unverändert; 4.1.0 ist vorerst nicht belegt.

## 47. Rückmeldungen aus dem Testspiel vom 18.12.2026 (Plan, 21.12.2026)

Grundlage: das Protokoll `Protokolle/bergungsrecht_karriere_2026-12-18_19-37-31.txt` (Version 3.10.2, Normal). Der Lauf ging durch Akt I und Akt II bis zum Boss Brakk und endete dort mit Game Over: 16 Kämpfe, 12 Siege, 3 Mechs im Hangar, 102 Ehre.

### 47.1 Befunde

| Nr. | Rückmeldung | Befund aus Protokoll und Code |
|---|---|---|
| 1 | Zu viel Ehre, die Ehrenhalle ist nach 5 Läufen fast leer gekauft | Ehre des Laufs: Stationen 24, Siege 12 × 2 = 24, besiegte Gegner 19, Akt I 15, Ehrentaten 20; zusammen 102. Alle Freischaltungen kosten zusammen 295 Ehre, also etwa 3 gute Läufe. |
| 2 | Jorys UrbanMech kommt fast ohne Munition | Er hat aus dem Prologkampf nur 2 Schuss AK/10 übrig. Voss flickt ihn, lädt aber nicht nach. Im Startvorrat gibt es keine AK/10-Munition. |
| 3 | Akt II zu schwer, die eigene Lanze wächst zu langsam | Gegner in Akt II: Warhammer (Veteran), Orion mit Catapult, Shadow Hawk mit Wolverine und Panzer. Die eigene Lanze blieb den ganzen Akt bei 3 Mechs (Hatchetman, Falcon, Phoenix Hawk). Ruks Phoenix Hawk kam als Wrack ohne Mitteltorso und war erst nach 4 Begegnungen einsatzbereit. Der Clint kam mit 19 % und wurde verkauft. Dana Reyes fiel. Die Gegnerstärke rechnet mit voll reparierten eigenen Mechs. |
| 4 | Der Reparaturbildschirm könnte schöner sein; „Zurück“ soll in den Hangar führen | Bestätigt: Nach „Reparieren“ führt „Zurück“ immer auf den Pfad (Protokoll 08:05:51). Wer alle Mechs prüfen will, muss jedes Mal den Hangar neu öffnen. |
| 5 | Umbau jederzeit | Heute nur in der Werkstatt: „Umbauen geht nur in einer Werkstatt“ (14:11:21). Geborgene Waffen liegen bis dahin im Lager. |
| 6 | Panzerungs- und Strukturschrott als ein Bergungsplatz für höchstens ein ◆ | Heute kostet jeder Posten je Gegner 1 ◆ (z. B. 14:10: dreimal Panzerungsschrott 25 P, einmal Strukturteile 26 P). Strukturteile fehlten oft („Str 0“) und blockierten Reparaturen. |
| 7 | Initiative-Reihenfolge besser zeigen; Gewichtsklassen und Piloten mit Initiative-Wert | Heute würfelt jede Seite W20, die Verliererseite zieht zuerst, abwechselnd je Einheit (TW). Zu sehen ist das nur als Zeile im Bericht („Initiative: Gegner 2, Lanze 12 → Gegner zieht zuerst“). Es gibt keine Boni. |
| 8 | Aktionskarten nicht nur für den Hauptmech | Heute hat nur der Hauptpilot ein Deck. Vorschlag des Nutzers: weiterhin eine Karte je Runde, aber von jedem eigenen Mech spielbar. |

### 47.2 Vorschläge

**1. Ehrenhalle als Fertigkeitsbaum, weniger Ehre je Lauf**

- **Weniger Ehre je Lauf:**
  - Stationen zählen ½, Siege 1, besiegte Gegner 1.
  - Für geschaffte Akte gibt es mehr als heute: Akt I 20 statt 15, Akt II 40 statt 25.
  - Ehrentaten bleiben unverändert.
  - Der Lauf aus dem Protokoll hätte dann 83 statt 102 Ehre gebracht (Stationen 12, Siege 12, Gegner 19, Akt I 20, Ehrentaten 20). Ein Lauf, der früh in Akt I scheitert, bringt etwa ein Drittel weniger als heute; Fortschritt im Akt lohnt sich mehr.
- **Drei Zweige** mit Voraussetzungen. Ein Knoten wird erst kaufbar, wenn der Knoten davor gekauft ist. Tiefere Knoten kosten mehr. Der ganze Baum kostet etwa 1.500 Ehre, das sind 15 bis 25 Läufe.

  | Zweig | Knoten (vom Einstieg zur Spitze) |
  |---|---|
  | **Kommando** | Wunschkarte → Zug zurücknehmen 1 und 2 → Herkunft Söldnerkind → Kartenhand +1 → **Initiative +1** (etwa 150) → **Initiative +2** (etwa 300, Spitze) |
  | **Logistik** | Maras Vorräte 1–3 → Größeres Lager → Feldwerkzeug → Treuer Techniker → Bergung +1 ◆ je Kontrakt → Reparatur −10 % → Landungsschiff: Neuaufbau ohne Wartezeit |
  | **Truppe** | Notgroschen 1–2 → Vierter Startmech → Jory regulär → Herkunft Hausgarde → Rekruten mit gutem Merkmal → Verstärkung zu Akt II (ein einsatzbereiter mittlerer Mech mit Pilot beim Aktwechsel) → Veteran als Hauptpilot (Spitze) |

- Alle heutigen Freischaltungen werden Knoten im Baum. Bereits gekaufte Stufen bleiben erhalten.
- Initiative ist sehr stark. Deshalb steht sie an der Spitze des Kommando-Zweigs und ist entsprechend teuer.
- Die Ehrenhalle zeigt den Baum grafisch: drei Spalten mit Linien zwischen den Knoten. Gekaufte Knoten leuchten, kaufbare sind umrandet, gesperrte grau.

**2. UrbanMech mit Munition**

Voss lädt beim kostenlosen Flicken nach dem Prolog eine volle Tonne AK/10 nach: 10 Schuss.

**3. Balancing von Akt II**

Ziel: Der Sprung von Akt I zu Akt II bleibt spürbar, aber die eigene Lanze wächst mit.

- **Gegnerstärke ansteigend:** Heute gilt in ganz Akt II der Faktor 1,2. Neu: Er steigt über den Akt von 1,0 (Reihe 0) auf 1,3 (Reihe 11).
- **Schwerster Gegner gedeckelt:** höchstens 20 t schwerer als dein schwerster einsatzbereiter Mech; Elite und Boss höchstens 30 t schwerer.
- **Wracks schneller einsatzbereit:** Das Landungsschiff (feste Werkstätten in Akt II) baut zerstörte Zonen sofort neu auf, unterwegs dauert es weiterhin 1 Begegnung.
- **Ehre-Knoten „Verstärkung zu Akt II“** (siehe Punkt 1).
- Prüfung mit der Simulation, die dafür intern direkt in Akt II startet. Das ist kein Direktstart im Spiel.

**4. Hangar und Reparatur**

- „Zurück“ aus der Reparatur führt in den Hangar.
- Im Reparaturbildschirm gibt es „◂ Voriger Mech“ und „Nächster Mech ▸“.
- **Hangar neu gestaltet:** je Mech eine Karte mit Bild, Balken für Panzerung und Struktur, Pilot mit Moral, Zustand (einsatzbereit, Reparatur offen, kaputt) und den Kosten für „alles reparieren“. Oben eine Zeile mit Lager, Schrott und Ersatzteilen.

**5. Umbau jederzeit**

- Umbau geht jederzeit im Hangar, nicht nur in der Werkstatt, und ist sofort fertig.
- Unterwegs nur mit Teilen aus dem eigenen Lager. Neue Teile kaufen geht weiterhin nur in der Werkstatt (Reiter „Handel“).

**6. Schrott in einem Bergungsplatz**

- Aller Panzerungsschrott und alle Strukturteile eines Kampfs werden zu einem Posten zusammengefasst, z. B. „Schrott vom Schlachtfeld: 74 P Panzerung, 26 P Struktur · 6,8 t“.
- Der Posten kostet 1 ◆. Ist das Lager zu klein, nimmt man so viel mit, wie hineinpasst.

**7. Initiative**

- **Bonus auf den Initiativewurf:**
  - Jede Seite würfelt weiter W20 und bekommt dazu einen Bonus. Er ist der Durchschnitt der Initiativewerte ihrer kampffähigen Einheiten, abgerundet.
  - Gewichtsklasse: leicht +3, mittel +2, schwer +1, überschwer 0. Fahrzeuge und VTOL +1, Infanterie 0.
  - Pilot: neuer Wert **Initiative 0–3**. Er wird mit XP verbessert wie Taktik, für alle Piloten.
  - Neues gutes Merkmal „Blitzreflexe“: +1 Initiative.
  - Dazu kommen die Ehre-Knoten aus Punkt 1.
  - Die KI bekommt dieselben Regeln.
- **Anzeige:**
  - Zu Beginn jedes Zugs ein Initiative-Banner mit der Rechnung beider Seiten, z. B. „Lanze 15 (Wurf 11 + Lanze 3 + Ehre 1) · Gegner 9 → Gegner zieht zuerst“.
  - Während der Bewegung eine **Leiste mit der Zugreihenfolge** oben auf der Karte: ein Feld je Zug (G · L · G · L L). Der laufende Zug ist hervorgehoben, erledigte sind grau.
- Total Warfare kennt keine Gewichtsklassen-Boni. Das ist eine bewusste Abweichung zugunsten des Spielgefühls, ähnlich wie im BattleTech-Spiel von HBS.

**8. Aktionskarten für die ganze Lanze**

- Das Deck gehört der Lanze. Je Runde ziehst du 2 Karten und spielst eine davon.
- Die Karte wirkt auf den Mech, der gerade ausgewählt ist, egal welcher es ist.
- Taktik bleibt beim Hauptpiloten als Kommandeur und verstärkt weiter alle Kartenzahlen.
- Karten, die heute ausdrücklich „dein Mech“ sagen, gelten für den ausgewählten Mech.

### 47.3 Versionsvorschlag

| Version | Inhalt | Mechs |
|---|---|---|
| 3.10.3 (Patch) | 2 UrbanMech-Munition, 4 „Zurück“ in den Hangar und Mech-Blättern, 6 Schrott in einem Posten | – |
| 3.11.0 | 1 Ehrenhalle als Baum, 3 Balancing Akt II, 7 Initiative mit Banner und Reihenfolge | 4 neue (Token) |
| 3.12.0 | 4 Hangar neu gestaltet, 5 Umbau jederzeit, 8 Karten für die ganze Lanze, N9 Mech-Kodex, N10 Wappen | 4 neue (Token) |
| 4.0.0 | Akt III nach 46 | 4 neue (Token) |

1, 3 und 7 gehören zusammen: Die Initiative-Boni stecken im Ehrenbaum, und beides verändert die Schwierigkeit. Deshalb kommen sie in eine Version und werden gemeinsam simuliert. Mech-Kodex und Wappen (bisher 3.11.0) rücken nach 3.12.0.

### 47.4 Offene Fragen an den Nutzer

1. **Versionen:** Passt die Aufteilung in 47.3, also zuerst der Patch 3.10.3 und Kodex und Wappen erst in 3.12.0?
2. **Initiative:** Sollen die Werte nur den Wurf der Seite verbessern (Vorschlag)? Oder sollen sie auch die Reihenfolge innerhalb der eigenen Lanze festlegen, also Einheiten mit niedrigem Wert zuerst ziehen müssen? Das wäre taktisch tiefer, aber man könnte dann nicht mehr frei wählen, welcher Mech als Nächstes zieht.
3. **Ehre:** Ist die Kürzung je Lauf (ein Fünftel weniger bei einem Lauf wie diesem, ein Drittel weniger bei frühem Scheitern) und ein Baum für etwa 1.500 Ehre die richtige Größenordnung?
4. **Umbau unterwegs:** Nur mit Teilen aus dem Lager, Kaufen nur in der Werkstatt (Vorschlag)? Oder überall mit Kauf?

### 47.5 Entscheidungen des Nutzers (21.12.2026)

Alles in einer Version 3.12.0. Zerstörte Zonen werden nicht automatisch wieder aufgebaut; es gibt aber eine bezahlte Möglichkeit, sie sofort aufzubauen, und dafür werden Ersatzteile gebraucht. Ersatzteile müssen im Lauf erreichbar sein, nicht nur beim Einkauf, am Start und selten aus Begegnungen. Offene Fragen aus 47.4 nach Vorschlag: Initiative verbessert nur den Wurf der Seite; Ehrenbaum um 1.500–1.800 Ehre; Umbau unterwegs nur mit Teilen aus dem Lager.

## 48. Version 3.12.0 (umgesetzt 21.12.2026)

### 48.1 Ehrenhalle als Baum (47 Punkt 1)

- Drei Zweige mit je einem Einstieg: **Kommando** (Wunschkarte → Zug zurücknehmen / Herkunft Söldnerkind → Volle Hand / Taktiklehrgang → Lagebild → Gefechtsführung), **Logistik** (Maras Vorräte → Größeres Lager / Feldwerkzeug → Treuer Techniker / Ersatzteilkenner → Bergungsexperte / Werkstattrabatt → Schnellbau), **Truppe** (Notgroschen → Vierter Startmech / Jory regulär → Verstärkung zu Akt II / Herkunft Hausgarde → Veteran / Gute Bewerber → Kameradschaft).
- 23 Knoten, zusammen 1.815 Ehre. Ein Knoten lässt sich erst kaufen, wenn der Knoten davor (Linie) mindestens Stufe 1 hat. Bereits gekaufte Freischaltungen bleiben erhalten.
- Neue Knoten: Volle Hand (eine Karte mehr je Runde, 100), Taktiklehrgang (Taktik +1, 80), Lagebild und Gefechtsführung (Initiative der Seite +1 und noch einmal +1, 150 und 250), Ersatzteilkenner (+1 Ersatzteil je Schrottposten, 60), Bergungsexperte (+1 ◆ in Kontrakt-, Elite- und Boss-Kämpfen, 120), Werkstattrabatt (−10 %, 100), Schnellbau (Aufträge eine Begegnung kürzer, 120), Gute Bewerber (kein schlechtes Merkmal, 60), Kameradschaft (Moral +1 zum Start, 80), Verstärkung zu Akt II (ein einsatzbereiter Mech mit 45–55 t und regulärem Pilot, 150), Veteran (Schütze und Steuern je 1 besser, 250).
- Weniger Ehre je Lauf, mehr für geschaffte Akte: Station ½ (vorher 1), Sieg 1 (vorher 2), Akt I 20 (vorher 15), Akt II 40 (vorher 25). Der Lauf aus dem Protokoll hätte 83 statt 102 Ehre gebracht.
- Anzeige: drei Bäume nebeneinander gezeichnet (Tiefe nach rechts, zwei Bahnen); gelb kaufbar, grün gekauft, blau weitere Stufe offen, 🔒 gesperrt. Antippen öffnet die Details mit „Freischalten“ (`scripts/ui/hall_tree.gd`).

### 48.2 Initiative (47 Punkt 7)

> Frühere Seiteninitiative. Ab 3.15.2 gilt die Einzelinitiative aus Abschnitt 52.

- Jede Seite würfelt W20 plus Initiativewert. Der Wert ist der abgerundete Schnitt ihrer kampffähigen Einheiten: leichte Mechs 3, mittlere 2, schwere 1, überschwere 0, Fahrzeuge und VTOL 1, Infanterie 0; dazu der Pilotenwert Initiative (neu, 0–3, steigern mit XP: 2/3/4) und das neue gute Merkmal „Blitzreflexe“ (+1). Dazu kommen fest die Knoten Lagebild/Gefechtsführung. Gegner: Veteranen +1.
- Gleichstand wird neu gewürfelt. Die Werte bestimmen nur den Wurf der Seite, nicht die Reihenfolge innerhalb der Lanze.
- Anzeige: Zu Beginn jeder Runde ein Banner auf der Karte („RUNDE 3 · Lanze B zieht zuerst“ mit der Rechnung beider Seiten). Unter dem Kopf steht die **Zugfolge** als Leiste: ein Kästchen je Zug in der Farbe der Seite, gezogene Einheiten mit Kürzel, der aktuelle Zug hervorgehoben (`Combat.slot_uids`).

### 48.3 Aktionskarten für die ganze Lanze (47 Punkt 8)

- Weiterhin eine Karte je Runde, aber jeder eigene Mech kann sie spielen. Die Kartenleiste zeigt „für A2“: Sie gilt für die gewählte Einheit, sonst für den Kommandanten. Fällt der Kommandant aus, zieht der nächste Mech der Lanze die Karten.
- Taktik bleibt ein Wert des Kommandanten und gilt für alle Karten der Lanze.

### 48.4 Bergung, Schrott und Ersatzteile (47 Punkte 2, 3, 6)

- **Schrott in einem Posten:** Panzerung, Struktur und Ersatzteile aller Wracks liegen in einem Posten „Schrott vom Schlachtfeld“ für 1 ◆. Ersatzteile je Wrack: zerstörte Zonen plus beschädigte Bauteile, höchstens 4; Fahrzeuge 1, wenn zerstört. Was zu einem ganz geborgenen Mech gehört, fällt aus dem Posten.
- **Ersatzteile im Lauf:** neben Schrottposten, Händlern und Ereignissen bringt jedes erfüllte Bonusziel 2 Ersatzteile; der Knoten Ersatzteilkenner +1 je Schrottposten.
- **Zerstörte Zonen sofort aufbauen:** Unterwegs gibt es zusätzlich zum Auftrag mit Dauer den Eintrag „Sofort neu aufbauen“: Struktur voll, 1 Ersatzteil je 4 Strukturpunkte, Arbeit wie Struktur unterwegs. Nur auf Knopfdruck; „Alles reparieren“ baut keine Zone sofort auf.
- **UrbanMech nach dem Prolog:** Voss lädt eine volle Tonne AK/10 (10 Schuss).

### 48.5 Akt II (47 Punkt 3)

- Das Gegnerbudget steigt über den Akt von 1,0 auf 1,3 (vorher fest 1,2); das Finale bleibt bei 1,2.
- Kein Gegner-Mech ist mehr als 20 t schwerer als der schwerste einsatzbereite eigene Mech (Elite 30 t, Finale 30 t).

### 48.6 Hangar, Reparatur und Umbau (47 Punkte 4, 5)

- **Hangar** als Karten: Bild, Name und Tonnage, Zustand (einsatzbereit, in der Lanze, Auftrag läuft, nicht einsatzbereit), Balken für Panzerung und Struktur, Pilot mit Moral, offene Reparaturen mit Preis; Knöpfe Details, Reparieren, Umbau, Pilot. Rahmen gelb für den Kommandanten, grün für die Lanze. Wappen im Kopf.
- **Reparatur:** „Zurück“ führt in den Hangar; mit ‹ und › blättert man zum vorigen oder nächsten Mech.
- **Umbau jederzeit:** über den Hangar oder den Knopf „Umbau“ auf dem Pfad. Unterwegs gibt es nur Ausbauen, Panzerung verteilen und Einbauen aus dem Lager; neue Wärmetauscher und Munitionsfächer nur in der Werkstatt.
- Initiative als Zeile in der Truppe.

### 48.7 Mech-Kodex (N9) und Wappen (N10)

- **Kodex** in der Ehrenhalle, über alle Karrieren gespeichert (`meta.cfg`): je BattleMech gesehen, besiegt, geborgen, geführt. Reiter nach Gewichtsklasse, unbekannte Mechs verdeckt (???). Der Eintrag zeigt Bild und einen Text aus den Daten: Rolle (Späher, Feuerunterstützung, Jäger, Schläger, Linienbrecher, Allrounder), Bewegung, Panzerung, Kühlung, Bewaffnung und Schaden je Salve.
- **Wappen:** acht Wappen (Schild mit Zeichen), wählbar in der Ehrenhalle und beim Truppennamen vor Akt II. Gezeichnet auf den eigenen Einheiten im Gefecht, im Hangar und auf der Brust des Mechs im Büro.

### 48.8 Neue Mechs (generisches Token)

| Mech | t | Bewegung | Bewaffnung | Panzerung |
|---|---|---|---|---|
| Commando COM-1D | 25 | 6/9/– | GL, KSR-6 | 48 |
| Centurion CN9-AH | 50 | 4/6/– | AK/20, LSR-10 | 136 |
| Quickdraw QKD-5A | 60 | 5/8/5 | KSR-4, 4 × ML, 2 × ML im Heck | 128 |
| Crusader CRD-3K | 65 | 4/6/– | 2 × LSR-10, 2 × KSR-6, 2 × ML | 192 |

Der zuerst geplante Locust LCT-1M fiel heraus: Er hat nach der Vorlage nur 16 Punkte Panzerung und wäre im Spiel nutzlos. 109 Mechs wählbar.


### 48.9 Simulation und Tests

KI-Pilot, Normal, 20 Läufe je Variante (`sim3120.gd`, Akt II nach dem Akt-I-Ende weitergespielt):

| Variante | Ø Stationen Akt I | Ø Siege | Akt I geschafft |
|---|---|---|---|
| 3.10.0 (Vergleich) | 4,8 | 2,3 | – |
| 3.12.0 ohne Ehre | 6,3 | 3,5 | 1/20 |
| 3.12.0 voller Ehrenbaum | 6,9 | 3,5 | 0/20 |

Akt I ist etwas leichter geworden (UrbanMech mit Munition, Schrott und Ersatzteile in einem Posten); der volle Baum hilft spürbar, aber nicht übermäßig. Der KI-Pilot scheitert fast immer am Boss Ruk, deshalb sagt die Simulation über Akt II wenig. Das Balancing von Akt II stützt sich auf das Protokoll des Nutzers (48.5).

Tests: `_test_v3120` (27 Prüfungen: Mechs, Baum, Ehre, Initiative, Zugfolge, Lanzenkarten, UrbanMech, Schrottposten, Sofort-Aufbau, Umbau unterwegs, Akt II, Verstärkung, Kodex, Wappen). Angepasst: Ehre-Werte, Kauf im Baum, Zone unterwegs mit zweitem Eintrag, Bildtest ohne die neuen Token-Mechs. UI-Rauchtest: Ehrenhalle als Baum mit Details, Kodex, Hangar-Karten mit Reparatur-Rückweg und Blättern, Umbau unterwegs, Zugfolge, Kartenleiste für den gewählten Mech.

## 49. Roadmap ab 3.12.1

**Stand 4.6.0 · Nachschub und Verträge.** [Änderungen und Tests](#60-version-460) · [Clan-Invasion](#59-version-450) · [MechLab und Gefechtsschäden](#58-version-430) · [Umbauvorschlag aus 4.1.0](#55-version-410)

**[Aktuelle Roadmap ab 4.2](#56-roadmap-ab-42)** · Umbau, Startboni, Aktübersicht, Händler, Nahkampf und Schwierigkeit. Die Planung ist nach Minor-Releases und Unterversionen gegliedert.

**Ziele der Balancekorrekturen ab 3.13.0** Eine angeschlagene Truppe soll durch gute Vorbereitung und taktischen Rückzug wieder handlungsfähig werden. Wer freiwillig einen Auftrag sofort abbricht, soll damit weniger verdienen als bei einem ernsthaften Einsatz.

Diese Planung ergänzt die Versionsfolge aus 32.4 und 47.3. Die Punkte 1 bis 7 sind in 3.15.0 enthalten. Für Punkt 8 fehlen noch vollständige Karrieren und Spieltests mit Menschen. Die Zahlen sind Startwerte für Vergleichstests. Für Akt III gelten weiterhin die Entscheidungen am Ende von Abschnitt 46.

### 49.1 Gegner und Risiko

- [x] **1. Brakks Eskorte an die verfügbare Lanze anpassen.** Die einsatzfähige Truppe mit Piloten vor der freiwilligen Einsatzwahl erfassen. Das Gegnerkontingent für diesen Auftrag speichern. Abwählen eines Mechs und Neuladen dürfen die Eskorte nicht verkleinern. Die folgende Variante mit denselben Spielständen gegen 3.12.1 testen.

  | Verfügbare Mechs | Zu Beginn | Verstärkung in Runde 3 |
  |---:|---|---|
  | 1 | Brakk | keine |
  | 2 | Brakk und ein Begleitmech | keine |
  | 3 | Brakk und zwei Begleitmechs | Panzer |
  | 4 | Brakk und drei Begleitmechs | Panzer und VTOL |

  Bei nur einem einsatzfähigen Mech zusätzlich einen Leihmech mit Pilot gegen einen Beuteanteil erproben. Ruks Eskorte zunächst beibehalten und Sololäufe separat auswerten.
- [x] **2. Brakk ins Elitebudget einrechnen.** In Akt II seine Stärke vor der Auswahl der Begleiter vom Budget abziehen. Testweise ersetzt er den stärksten regulären Gegner. Überschreitet Brakk allein das Budget, diesen Fall protokollieren und eine erreichbare Alternative auf dem Pfad prüfen.
- [x] **3. Risiko verständlich anzeigen.** Im Briefing Startgegner, Reserven mit Ankunftsrunde und Siegbedingung getrennt zeigen. Bei maximaler Risikostufe das geschätzte Kräfteverhältnis ergänzen. Die Anzeige mit der tatsächlichen Aufstellung vergleichen, insbesondere bei Bosskämpfen und „Stellung halten“.

### 49.2 Verträge und Ereignisse

- [x] **4. Sofortrückzüge neu abrechnen.** Ein Drittel des Vorschusses bei Einsatzbeginn zahlen, den Rest nach der ersten umkämpften Runde oder einem Missionsfortschritt. Teilnahme-XP an einen aktiven Beitrag knüpfen. Scannen und Halten zählen auch ohne Schuss. Sofortabbruch, geordneten Rückzug, Sieg und Neuladen prüfen. Vorschüsse dürfen nur einmal ausgezahlt werden. Die Rückzugsregeln von „Hart“ bleiben bestehen.
- [x] **5. Bergungsrecht und Siegprämie ausgleichen.** Grundrechte und Ehrenboni zuerst verbrauchen und zum bisherigen Satz vergüten. Nur zusätzlich verhandelte, ungenutzte Rechte testweise zu 75 % des Tauschpreises auszahlen. Vor Vertragsabschluss die Beträge und Bedingungen anzeigen. Beide Kampagnenwege mit und ohne Restschuld sowie mehrstufige Feldzüge getrennt prüfen.
- [x] **6. „Verletzter Pirat“ korrigieren.** In Akt I entfernt die Gefangennahme weiterhin Ruks Scharfschützenkarte. In Akt II eine wirksame Alternative anbieten, etwa Informationen über die Anflugroute des VTOL. Ohne VTOL muss die Information einen anderen Nutzen haben. Auswahltext, Ergebnis und spätere Bosswirkung für beide Akte testen.

### 49.3 Messungen und Spieltests

- [x] **7. Karten und Geldflüsse protokollieren.** Für jede Karte erfassen, ob sie gezogen, spielbar, gehalten oder eingesetzt wurde und von welchem Piloten. Vorschüsse, Siegprämien, ausgezahlte Bergungsrechte, Material, Reparaturen, Löhne und Schuldendienst getrennt buchen. Die Summe muss die Änderung des Kontostands erklären.
- [ ] **8. Wiederholbare Simulation einrichten.** Mit festen Seeds und je zehn unterschiedlichen Spielständen vor Ruk und Brakk beginnen. Gegenüber 3.12.1 jeweils eine Regel ändern. Nach Schwierigkeit, Lanzengröße und Ehrenbaum auswerten. Karrierebeginn, Bosskontakt und Sieg getrennt zählen. Auffällige Gefechte mit Menschen nachspielen, besonders bei Kartenentscheidungen.

**Ausgangslage für die Tests.** In 3.200 generierten Aufstellungen auf „Normal“ erreichten alle 400 Akt-II-Finalaufstellungen die höchste Risikostufe. Bei Phoenix Hawk, Hatchetman und Falcon mit Schütze 4 und Steuern 5 sank der Median des Verhältnisses von gegnerischer zu eigener Kampfkraft einschließlich Reserven in der Testvariante von 2,33 auf 1,51. Daraus lässt sich keine Siegchance ableiten.

Von 800 generierten Verträgen blieben nach Ausschluss der Feldzüge 347 Einzelaufträge je Weg. Bei getilgter Schuld und ohne Bonusziel brachte ein ungenutzter zusätzlicher Bergungspunkt in 324 Fällen bei Varga und in 250 Fällen bei den Rebellen mehr Geld als der erste Prämienpunkt. Bei 75 % Rückkaufwert wären es vor Rundung 211 bzw. 153 Fälle.

Im einzelnen Testprotokoll aus 3.10.2 entfielen 42 von 61 Karteneinsätzen auf „Ruhige Hand“ und „Maras Lektion“. Seit 3.12.0 nutzt die ganze Lanze die Karten. Erst nach Auswertung der Wahlrate je spielbarer Gelegenheit entscheiden, ob der Genauigkeitsbonus langsamer wachsen soll.

**Vorläufige Zielwerte für menschliche Testläufe**

| Anteil erfolgreicher Versuche | Leicht | Normal | Hart |
|---|---:|---:|---:|
| Prolog | 98 % | 95 % | 85 % |
| Gewöhnlicher Kontrakt | 90 % | 80 % | 70 % |
| Elite-Kontrakt | 80 % | 65 % | 50 % |
| Ruk bei erreichtem Bosskampf | 85 % | 70 % | 55 % |
| Brakk bei erreichtem Bosskampf | 75 % | 55 % | 40 % |
| Gesamte Karriere ab Start bis Ende Akt II | 45–60 % | 20–35 % | 5–15 % |

Die Zielwerte nach den ersten Testreihen überprüfen. Neue und erfahrene Spieler getrennt betrachten. Beide Akte sollen auch ohne Freischaltungen in der Ehrenhalle zu schaffen sein.

### 49.4 Weitere Planung bis Akt III

Die Inhalte für 3.13.0 bis 3.15.0 wurden gemeinsam als 3.15.0 veröffentlicht. Die Zwischenversionen 3.16 bis 3.19 waren Vorschläge. 4.0.0 übernimmt die neuen Missionsziele, Transportlimits, seltene Beute und rufabhängige Verträge. Offen bleiben unter anderem Scharmützel mit Seitenwechsel, einzigartige Mechs mit Geschichte, weitere politische Folgen, Herkünfte und Herausforderungen.

**Einheiten ab 3.15.2** · Jede Version bekommt vier Einheiten aus der Datenbasis von MekBay. Als Standard sind zwei Mechvarianten, ein Fahrzeug und ein Infanteriezug vorgesehen. Vor Aufnahme Einführungsjahr, Technikbasis, Bewaffnung, Panzerung und Mobilität prüfen und die Quelle festhalten. Die Einheiten müssen im Scharmützel und im passenden Karriereangebot spielbar sein.

**Zeitrahmen** · In Akt I und II bleiben alle Aufgebote bei der Inneren Sphäre vor der Invasion. Die Clan-Invasion beginnt in Akt III. Künftige Clan-Einheiten erst ab diesem Handlungspunkt für Angebote und Gegner freischalten. Diese Festlegung ersetzt die früheren Entwürfe aus Abschnitt 31 und 32.

| Version | Schwerpunkt | Geplante Inhalte |
|---|---|---|
| 3.14.0 | Entscheidungen | Ereignisketten, spätere Folgen und Bossvorbereitung durch Sabotage, Informationen oder Reparatur. Die Wirkung getrennt von der kleineren Eskorte testen. |
| 3.15.0 | Piloten und Karten | Spezialisierungen, Beziehungen, missionsbezogene XP und Alternativen zu Genauigkeitskarten wie Deckungsfeuer und Bergungsfenster. |
| 3.15.2 | Kampf und Ausbildung | Einzelinitiative, größere Karte, Eingabeschutz, Ausbildung über Symbole und vier gemischte Einheiten. |
| 3.16.0 | Missionen | Konvoi, Evakuierung, Sabotage und Transportlimits für unterschiedliche Mechklassen. Optional ausgeglichene Scharmützel mit Seitenwechsel testen. |
| 3.17.0 | Bergung | Ausrüstungsqualität, seltene Beute und einzigartige Mechs mit Geschichte. |
| 3.18.0 | Fraktionen | Ruf, politische Konsequenzen und besondere Verträge. |
| 3.19.0 | Langzeitmotivation | Herkünfte mit Vor- und Nachteilen, Legenden und Herausforderungen. |
| 4.0.0 | Akt III „Für die Zukunft“ | Beginn der Clan-Invasion, Heimatbasis, Langzeitverträge, Nachwuchs, Basisverteidigung, Ruhestand und Vermächtnis nach Abschnitt 46. Die Sternenkarte dient zunächst der Vertragsauswahl. |
| 4.1.0 | Werkstatt und Mannschaft | Umgesetzt sind direkter Waffentausch, drei seltene Waffen, Begegnungen, Ausbildung, Porträts und Modellkürzel. |

## 50. Version 3.15.0

### Einsatzbesprechung und Entscheidungen

- Die Staffelung aus 49.1 gilt im Finale von Akt II. Bei Annahme wird die Gegnerliste gespeichert. Auch einsatzbereite Mechs mit verfügbaren, noch nicht zugeteilten Piloten zählen. Wer allein ist, kann einen Falcon mit Leihpilot mitnehmen. Der Pilot behält bei einem Sieg ein Bergungsrecht und nimmt den Mech wieder mit.
- Bei Eliteaufträgen belegt Brakk den ersten Mechplatz. Sein Kampfwert wird vor der Auswahl der Eskorte abgezogen. Neu erzeugte Pfade in Akt II bieten einen Weg an der Elite vorbei. Das Briefing trennt Startgegner, Reserven und Siegbedingung. Bei fünf Risikopunkten zeigt es das geschätzte Kräfteverhältnis.
- Vor beiden Bosskämpfen gilt genau ein Plan. Sabotage kostet den Boss bis zu 6 Punkte Frontpanzerung am Mitteltorso. Lässt du den verletzten Piraten in diesem Akt laufen, zeigt er dir einen Zugang und der Schaden steigt auf 12. Aufklärung gibt der Lanze +1 Initiative. Die Feldreparatur erneuert je eigenem Mech bis zu 8 Punkte Frontpanzerung, nach erfolgreichem Konvoischutz bis zu 16. Du kannst bis zum Start umplanen.
- Gefangennahme des Piraten entzieht Ruk in Akt I „Scharfschütze“. In Akt II verzögert der Funkspruch den VTOL bis Runde 5. Ohne VTOL verliert Brakk „Scharfschütze“. Diese Information gilt zusätzlich zum gewählten Plan.

### Verträge und Piloten

- Ein Drittel des Vorschusses fließt zu Beginn. Nach einer abgeschlossenen Runde mit Angriff, einem Missionsfortschritt oder einem Sieg folgt der Rest bei der Gefechtsabrechnung. Das gilt einmal pro Vertrag, auch im Feldzug. Für verhandelte, ungenutzte Rechte werden 75 % ausgezahlt, für Grundrechte und Ehrenboni 100 %. Der Bericht nennt den Gesamtbetrag vor der Übernahme.
- Unter „Truppe“ kostet eine dauerhafte Spezialisierung 6 XP. Späher erhalten bei Aufklärung und Attentat +2 Initiative. Bollwerk senkt Steuern bei „Stellung halten“ und gegen Bosse um 1. Duellanten senken Schütze in Eliteaufträgen um 1.
- Aktive Teilnahme zählt je Pilot. Ein Missionsbeitrag durch Scan, Datenrückkehr, Halten oder Zielabschuss gibt einmal pro Pilot und Gefecht +1 XP. Nach drei gemeinsamen aktiven Siegen gibt ein Paar bei gemeinsamen Einsätzen +1 Initiative für die Lanze. Mehrere Paare erhöhen diesen Bonus nicht weiter.
- Die beiden neuen Karten kommen über Belohnungen und Handel ins Deck. „Deckungsfeuer“ erhöht die Zielwerte gegnerischer Schüsse gegen andere Lanzenmitglieder für diese Runde um 2 plus Taktik. „Bergungsfenster“ reduziert bei einem Sieg die Kosten für Wracks von 3 auf 2 Rechte. Beide erhöhen den Zielwert eigener Schüsse in der Runde um 2.

### Prüfung und offene Balancefragen

Die [Vergleichsdaten](bossvergleich-3.15.0.csv) stammen aus je zehn festen Aufstellungen pro Boss und Version. Die KI beginnt direkt am Boss, ohne Vorbereitung, Leihpilot oder Kartenauswahl. Der Vergleich isoliert die Änderung der Eskorte. In beiden Versionen gewann sie 9 von 10 Gefechten gegen Ruk und 3 von 10 gegen Brakk. Bei Brakk fiel der Median des geschätzten Kräfteverhältnisses inklusive Reserven von 3,12 auf 1,52 zu 1.

Gegen Brakk gab es in beiden Versionen auf Leicht 2 Siege in 4 Kämpfen, auf Normal 1 in 3 und auf Hart 0 in 3. Solo waren es 0 von 3, mit zwei Mechs 1 von 3, mit drei und vier Mechs jeweils 1 von 2. Alle drei Siege entfielen auf Aufstellungen mit Ehrenboni. Die kleinen Gruppen überschneiden sich. Für Aussagen über Siegchancen fehlen vollständige Karrieren und menschliche Entscheidungen. Als Nächstes sollen Sololäufe mit und ohne Leihpilot sowie die drei Vorbereitungen getrennt getestet werden.

Für reproduzierbare Prüfungen in Linux ein eigenes temporäres Benutzerverzeichnis verwenden. Die Tests speichern dort Spielstände und Protokolle.

```bash
export HOME="$(mktemp -d)"
godot --headless --import
godot --headless -s tests/release_315.gd
godot --headless -s tests/boss_balance.gd -- --fight
```

Ohne `-- --fight` gibt der Vergleich nur die Aufstellungen aus. Für die Referenz das gleiche Vergleichsskript mit dem Projekt aus Tag `v3.12.1` ausführen. Die Spalte `seed` bezeichnet den Index der Testreihe. Für Karriere, Karte und Kampf kommen 50000, 10000 bzw. 30000 hinzu.

## 51. Version 3.15.1

### Kampfbildschirm

„Lagebild“ lässt die Lanze in der nächsten Runde nur eine Karte ziehen. Nach dem Ausspielen hatte die Meldung zur leeren Hand in der horizontalen Leiste zu wenig Platz. Der Umbruch auf einzelne Buchstaben verdrängte die Aktionsliste und den Hauptknopf. Die Meldung erhält jetzt die freie Breite und bleibt einzeilig. Wenn die ausgewählte Einheit ausfällt, zeigt die Leiste die Karten eines verbleibenden Lanzenmitglieds. Ist niemand mehr einsatzfähig, verschwindet sie.

Protokoll, Rückzug und der Hauptbefehl bleiben am unteren Bildschirmrand. Überlange Inhalte darüber lassen sich zusätzlich zur Aktionsliste vertikal verschieben.

### Hangar

- **Verkaufen** zeigt den regulären Verkaufspreis. Der Mech geht mit Ausrüstung und Munition an den Käufer.
- **Zerlegen** zeigt die Ausbeute vor der Bestätigung. Es gibt kein Geld. Erhaltene Zonen liefern ihre restliche Front- und Rückenpanzerung, Struktur und je ein Ersatzteil für fest verbaute Mechanik. Jedes intakte, ausbaubare Ausrüstungsteil kommt einzeln ins Lager, auch baugleiche Waffen. Restmunition landet im Vorrat. Beschädigte Ausrüstung in erhaltenen Zonen bringt je ein weiteres Ersatzteil.
- Bei Überladung bleibt das Material erhalten. Erst wenn wieder Platz frei ist, lässt sich weitere Beute mit Gewicht einlagern. Im Handel kannst du Teile verkaufen.
- Beide Aktionen sind endgültig und erfordern eine Bestätigung. Der Pilot bleibt in der Truppe. Laufende Arbeiten am abgegebenen Mech verfallen. Der Kommandantenmech ist geschützt. Zum Wechseln beim gewünschten anderen Mech „Pilot …“ wählen und den Kommandanten zuweisen.
- **Grünschnabel einsetzen** steht im Hangar und in der Pilotenauswahl der Einsatzbesprechung zur Verfügung. Ein Rekrut übernimmt ein freies Cockpit oder vertritt einen ausgefallenen Piloten. Schütze 5, Steuern 7, keine zufälligen Merkmale, keine Anwerbegebühr, regulärer Sold ab der nächsten Rate. Ausbildung und Bindungen funktionieren wie bei anderen Piloten.

### Hauptmenü und Tests

Das Büro verwendet jetzt `assets/ui/menu_office.png`. Helm, Karte, Schreibtisch, Akten, Terminal, Vitrine und Hangar folgen dem Stil der Mech-Illustrationen. Die fünf bedienbaren Bereiche, das Truppenwappen und die Pokale bleiben erhalten.

Die Tests mit temporärem Benutzerverzeichnis aus Abschnitt 50 um `godot --headless -s tests/release_3151.gd` ergänzen. 109 bisherige und 38 neue Prüfungen bestanden. Das Waffenmenü wurde im Format 576 × 1280 geprüft. Ein Testgefecht mit leerer Hand aus 3.15.0 ließ sich in 3.15.1 fortsetzen.

## 52. Version 3.15.2

### Bedienung auf dem Handy

- In der [Truppe](truppe-3.15.2.png) stehen Symbole für Fertigkeiten, dauerhafte Spezialisierungen und persönliche Merkmale. Ein Tipp zeigt die Wirkung. Erst der Knopf im Detailfenster gibt XP aus. Gold markiert bezahlbare Verbesserungen. Nur die betroffene Zeile wird aktualisiert, die Liste behält ihre Position.
- Die [Kampfkarte](kampf-3.15.2.png) belegt die volle Breite zwischen den Seitenrändern. Auf einem virtuellen Display mit 576 × 1280 Pixeln sind das rund 563 Pixel. Die Zugleiste ersetzt die Seitenliste. W20 zeigt die Rechnungen, das Wettersymbol öffnet die Geländeinfo, ein Einheitensymbol zeigt Details. Die Waffen stehen in zwei Spalten. Die Befehlszeile bleibt fest, die Aktionen lassen sich scrollen.
- Ein Befehl gilt nur für die Einheit, Phase und Auswahl, bei der der Finger aufgesetzt hat. Während der Berechnung werden keine weiteren Befehle übernommen. Die Sperre von 320 ms beginnt nach dem Verarbeiten und Speichern. Direkt wiederholte Waffentipps werden für 160 ms abgefangen.
- Bosskämpfe haben keinen Rückzug. Ein gefährdeter Pilot kann sich per Schleudersitz retten, solange eine weitere eigene Einheit im Gefecht ist. Der Kampf geht weiter. Eine spätere Niederlage bleibt eine Niederlage.

### Initiative

Jede anwesende Einheit würfelt zu Rundenbeginn einen W20. Hinzu kommen Klasse, Pilot, Blitzreflexe und gegebenenfalls gemeinsame Boni. Leicht bringt +3, Mittel +2, Schwer und Fahrzeuge +1, Überschwer und Infanterie +0. Eine niedrige Summe verpflichtet zum frühen Handeln. Bei Gleichstand entscheidet ein Los. Die Reihenfolge gilt für Bewegung, Waffen und Nahkampf. Ausfälle und Einheiten ohne gültige Aktion überspringen ihre jeweilige Phase. Schaden wird weiterhin nach den Erklärungen der Phase abgehandelt.

„Lagebild“ verschiebt die gewählte Einheit ans Ende der Runde. Verstärkungen würfeln bei ihrem Eintreffen. Spielstände speichern Würfe und Reihenfolge. Eine vor 3.15.2 begonnene Runde endet nach den alten Regeln.

### Vier Einheiten der Inneren Sphäre

| Einheit | Einführung | Rolle im Gefecht |
|---|---:|---|
| Catapult CPLT-K2 | 2603 | 65 t, zwei PPK, keine Sprungdüsen |
| Hunchback HBK-4J | 2856 | 50 t, zwei LSR-10 und fünf mittlere Laser |
| Hunter Light Support Tank | 2937 | 35 t, Kettenfahrzeug mit LSR-20 vorn und Flammenwerfer hinten |
| Foot Platoon (Laser) | 2405 | 28 Soldaten mit Lasergewehren, zu Fuß, ohne Sprungausrüstung |

Die Daten stammen aus der von [MekBay](https://github.com/MegaMek/mekbay) verwendeten [MegaMek-Datenbasis](https://github.com/MegaMek/mm-data/tree/8100b7b609f12a6287fcaa74c281bd2065698363/data/mekfiles). Verwendet wurden `meks/3039u/Catapult CPLT-K2.mtf`, `meks/3039u/Hunchback HBK-4J.mtf`, `vehicles/3039u/Hunter Light Support Tank.blk` und `infantry/TW/IS Platoons/Foot Platoon (Laser).blk`.

MegaMek Data © 2025–2026 The MegaMek Team. Die angepassten Einheitsdaten stehen unter [CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0/). Die Umsetzung verwendet die Zonen und Waffen des Spiels, fasst die Rumpfmunition des Hunter im Heck zusammen und setzt für den Laserzug den Spielwert 18 an. Die Mechvarianten nutzen die vorhandenen Chassisbilder und der Laserzug das Fußtruppenbild. Der Hunter hat ein neues Symbol.

### Prüfung

Mit separatem temporären HOME die drei Skripte `tests/release_315.gd`, `tests/release_3151.gd` und `tests/release_3152.gd` über `godot --headless -s` ausführen. Die Skripte schreiben Testspielstände. 109 + 38 + 109 Prüfungen bestanden. Zusätzlich wurden 540 × 960 und 576 × 1280 virtuell geprüft und ein tatsächlich mit 3.15.1 gespeichertes Gefecht bis zur ersten neuen Initiative in 3.15.2 fortgesetzt. Ein Praxistest auf Android steht aus.

## 53. Version 4.0.0

### Akt III „Für die Zukunft“

Nach Brakks Fall geht die laufende Karriere zwei Jahre später in der [Werkstatt Voss](basis-4.0.0.png) weiter. Hangar, Truppe, Lager und Deck bleiben erhalten. Die Schulden sind getilgt. Die Zeit vergeht ohne altersbedingten Werteverlust. Der interne Einstieg mit einer Veteranentruppe steht nur in den Tests zur Verfügung.

| Jahr | Abschnitt | Was sich ändert |
|---|---|---|
| 3030 | Rückkehr | Auf Hesper IV stehen fünf Basismodule mit je drei Stufen bereit. |
| 3042 | Zweiter Vertrag | Der Ruf bei den Auftraggebern beeinflusst die Abschlussprämie. Die Akademie bildet den Nachwuchs zwischen den Verträgen weiter aus. |
| 3050 | Invasion | Beim Erstkontakt begegnet die Truppe einem Locust IIC. Haus Kurita nutzt die Unruhe für einen Angriff auf die Werkstatt. |

Die [Sternenkarte](sternenkarte-4.0.0.png) dient der Vertragsauswahl. Reisezeit und Reisekosten sind seit [4.6.0](#60-version-460) enthalten. Garnison, Schutzvertrag und Überfall unterscheiden sich bei Sold, Bergungsrechten und Aufgaben. Der Kommandostand erweitert die Vorschau, schaltet einen vierten Vertrag frei und erhöht auf Stufe drei die Abschlussprämie um 20 %.

Jede Periode umfasst zwei Einsätze, einen Halt in Feldwerkstatt oder Mechmarkt und ein Abschlussgefecht. Beim zweiten Einsatz begrenzt die Transportkapazität die Tonnage. Geleit erfordert vier gesicherte Etappen, bei der Evakuierung müssen Verletzte bis zum unteren Kartenrand gelangen und bei Sabotage müssen beide Sender fallen. Auch die Ausschaltung aller Gegner zählt als Sieg.

Der Unterhalt beginnt bei 12.000 ₡ je Vertrag. Jede Ausbaustufe kostet zusätzlich 3.000 ₡ pro Abrechnung. Die Löhne kommen dazu. Nach einem Vertragsbruch entfallen der Sold und die Bergung des gescheiterten Einsatzes sowie die Abschlussprämie. Der Ruf sinkt. Wer den Vertrag erfüllt, erhält ein Meisterstück mit 50 % höherem Verkaufswert. Bei vollem Lager wird der Erlös direkt gutgeschrieben. Zahlungsunfähigkeit beendet die Karriere.

Vor dem [Finale](finale-4.0.0.png) bestimmst du die Nachfolge. Wer allein unterwegs ist, kann Voss’ Lehrling ernennen. Fällt die gewählte Person, übernimmt ein weiterer Pilot oder Voss. Zwei ununterbrochene Runden feindlicher Besetzung ohne eigene Einheit im Zielgebiet kosten die Basis. Oberst Lehnert auszuschalten beendet den Angriff. Es gibt keinen Rückzug.

Im Ruhestand erhältst du den Goldpokal und 60 zusätzliche Ehrenpunkte vor Anwendung des Schwierigkeitsfaktors. Die Ehrenhalle zeigt das jüngste Vermächtnis aus `user://vermaechtnis.save`. Zusätzlich gibt es eine Kopie je Karriere-Seed. Das Speicherformat v8 liest die älteren Versionen v1 bis v7. Ein bereits gelöschter alter Abschluss lässt sich nicht rekonstruieren.

### Einheiten

| Modell | Einführung | Umsetzung im Spiel |
|---|---:|---|
| Awesome AWS-8V | 2980 | 80 t mit PPK, schwerem Laser und LSR-15 |
| Rommel Tank | 3027 | 65 t, Kettenfahrzeug mit AK/20, in der Karriere ab Akt II |
| Foot Platoon (SRM) | 2370 | 24 Soldaten zu Fuß mit Kurzstreckenraketen |
| Locust IIC | 2832 | 25 t, acht ER-Kleinlaser und ein mittlerer Pulslaser, in der Karriere ab dem Erstkontakt 3050 |

Alle vier Einheiten sind im Scharmützel frei wählbar. Quelle ist die von [MekBay](https://github.com/MegaMek/mekbay) verwendete [MegaMek-Datenbasis](https://github.com/MegaMek/mm-data/tree/8100b7b609f12a6287fcaa74c281bd2065698363/data/mekfiles). Verwendet wurden `meks/3039u/Awesome AWS-8V.mtf`, `vehicles/3039u/Rommel Tank.blk`, `infantry/TW/IS Platoons/Foot Platoon (SRM).blk` und `meks/Rec Guides ilClan/Vol 16/Locust IIC.mtf`.

MegaMek Data © 2025–2026 The MegaMek Team. Die angepassten Einheitsdaten stehen unter [CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0/). Die Umsetzung vereinfacht kritische Treffer und Einbauplätze. Die zehn doppelten Wärmetauscher des Locust IIC führen 20 Hitze ab. Der Pulslaser erhält −4 auf den W20-Zielwert. Für die Balance zählt der Locust IIC mit Kampfwert 55. Die Mechs und der Fußzug nutzen vorhandene Modellgrafiken. Der Rommel hat eine neue Grafik.

### Prüfung

- Godot 4.7.2, Import und Spielstart. Die vier Tests aus der [README](../README.md#befehle) bestanden mit 109 + 38 + 109 + 170 = 426 Prüfungen. Die Karriereprüfung setzt Kampfausgänge gezielt, prüft die Missionsregeln separat und lädt vor jeder der zwölf Stationen neu.
- Ein mit 3.15.2 erzeugter Spielstand aus Akt II wurde in 4.0.0 geladen. Nach simuliertem Aktabschluss blieb sein Phoenix Hawk erhalten. Die neuen Ansichten wurden virtuell mit 540 × 960 und 576 × 1280 Pixeln geprüft.
- [Zwölf simulierte Endkämpfe](basisverteidigung-4.0.0.csv) mit je einer bis vier Einheiten pro Spielerlanze und KI auf beiden Seiten ergaben sechs erfolgreiche Verteidigungen und sechs Niederlagen. Zweimal besetzte der Gegner die Werkstatt. Die kleine Stichprobe dient als erster Balancetest.
- Android-Code 44, ARM64 und ARMv7, ab Android 7. Die Debug-Signatur stimmt mit 3.15.2 überein. Das APK-Archiv und der erneute GitHub-Download wurden geprüft. Ein Test auf einem Android-Gerät steht aus.

## 54. Änderungen nach 4.0.0

### Kampf und Ausbildung

- Der [Hitzebalken](hitze.png) zeigt links die Kennung und die aktuelle Hitze des ausgewählten Mechs. Der weiße Strich bleibt am aktuellen Wert. Der Pfeil zeigt die Prognose nach Kühlung an. Orange steht für Erwärmung, Blau für Abkühlung. Die Zahl mit Vorzeichen gibt die Nettoänderung an. Ein Tipp auf den Balken öffnet die Rechnung mit Risiken. Die Skala endet bei 30, der Zahlenwert kann höher liegen.
- Bei Bewegung geht die Vorschau von einem erfolgreichen Zug auf das gewählte Feld aus. Bei Sprüngen steht die Distanz erst mit der Zielwahl fest. Die Rechnung berücksichtigt auch Wasser, brennende Felder, Reaktorschäden, Wetter, Kühlmittel, Alpha-Schlag und Überladung. Noch ausstehende Kampfschäden können das Ergebnis ändern.
- Ein weißer Winkel mit schwarzer Kontur zeigt die Front jeder aktiven Einheit. Ein kleinerer orangefarbener Winkel markiert den verdrehten Torso. Abzeichen und Nummer weichen aus.
- In der [Pilotenausbildung](ausbildung.png) steht der Preis für die nächste Stufe direkt unter dem Symbol. Das Detailfenster zeigt den verbleibenden oder fehlenden Betrag. „Max.“ kennzeichnet den Bestwert, „Aktiv“ die gewählte Spezialisierung. Die Kosten selbst bleiben unverändert.

### Kampagnenkarten

| Akt | Hintergrund |
|---|---|
| I | [Bergungsplatz auf Hesper IV](hesper.png) |
| II | [Landungsschiff über dem Gebirge](landung.png) |
| III | [Sternenkarte und Werkstatt Voss](vertragskarte.png) |

Die drei Motive liegen gemeinsam in `assets/ui/campaign.png`. Beim Scrollen bleibt die Route interaktiv. Die Darstellung ändert weder Position noch Auswahlbereich der Stationen.

### Gegnerpiloten

In den ersten beiden Akten steigt ab Station sieben die Wahrscheinlichkeit für erfahrene Piloten in normalen Aufträgen. Auf Normal wächst sie in Akt I von 50 auf 60 Prozent und in Akt II von 70 auf 80 Prozent. Am Ende von Akt II sind davon zehn Prozentpunkte Veteranen. Die Werte einzelner Ausbildungsstufen, das Gegnerbudget und die fest gesetzten Boss-Piloten bleiben bestehen.

In Akt III sind zufällig ausgewählte Gegnerpiloten mindestens regulär. Die Einstellung „Anteil erfahrener Gegner“ steuert hier die Chance auf Veteranen. Beim normalen Schwierigkeitsgrad steigt sie von 15 auf 42,5 Prozent. Für die Eskorte im Finale sind es auf Leicht 25,5 und auf Hart 59,5 Prozent.

### Tests

`tests/campaign_ui.gd` prüft die Anzeige der Preise vor und nach dem Kauf, die drei Bildausschnitte, alle sechs Blickrichtungen, die Hitze bei Bewegung und Waffenwahl, den Zoom und die Erfahrungsverteilung. Für Screenshots mit virtuellem Display `-- --capture` anhängen. Alle Tests mit eigenem temporärem HOME starten.

## 55. Version 4.1.0

### Begegnungen und Zufallsgefechte

Elf neue Ereignisse bieten je zwei Entscheidungen mit sichtbaren Auswirkungen. In beiden frühen Akten kann die Truppe eine Förderkabine öffnen, bei Nacht trainieren, eine spezielle Laserlinse erwerben oder eine Blackbox finden. Zwei weitere Geschichten je Akt greifen lokale Konflikte auf, darunter die Klinikgeneratoren auf Valdris. Für neue Ereignisfelder und Zufallsbegegnungen haben bislang unverwendete Geschichten Vorrang. Bereits gespeicherte Stationen behalten ihre Inhalte.

In Akt III gibt es pro neu unterzeichnetem Vertrag eine [Begegnung](begegnung-4.1.0.png) vor dem Werkstatt- oder Marktbesuch. Welche Station man wählt, bleibt frei. Die Begegnung zählt zum selben Halt. Der Akt hat weiterhin zwölf Stationen. Kosten, Lagerplatz und bereits getroffene Entscheidungen werden vor dem Buchen geprüft.

Ab Reihe 2 (ab null gezählt) mit aktivierten Sonderaufträgen gelten auf Zufallsfeldern 50 % Ereignis, 20 % Händler, 10 % Hinterhalt und 20 % Notruf. Die drei Notrufe nutzen bestehende Gefechtsziele. In „Rauch über der Raffinerie“ müssen zwei Sender zerstört werden, in „Die gestrandete Kolonne“ braucht ein Treck Geleitschutz und in „Verlorene Peilsender“ geht es um Aufklärung. Für diese Aufträge sind 22.000 ₡ und zwei Bergungsrechte angesetzt.

### Direkt tauschen

Im Hangar über **Umbau → Waffentausch** eine Lagerwaffe und das zu ersetzende Bauteil auswählen. Die [Vorschau](tausch-4.1.0.png) zeigt Schaden, Hitze, Reichweiten, Gewicht und die maximale Frontsalve im Stand. Sie geht von vollen Treffern aus, bei Raketen vom ganzen Paket. Heckwaffen und Waffen ohne verfügbare Munition zählen nicht zur Frontsalve. Die tatsächliche Trefferchance hängt von Ziel, Entfernung und Gefechtssituation ab.

Beim Bestätigen geht die alte Waffe ins Lager. Ausrichtung und Zone bleiben erhalten. Nur die endgültige Belegung muss passen. Der Austausch kostet keine Arbeitsgebühr. Wer etwa am Phoenix Hawk einen mittleren Laser durch Glut ersetzt, erhöht den maximalen Frontschaden von 22 auf 23 bei weiterhin 14 Hitze und 45 Tonnen.

| Seltene Waffe | Vorteil bei gleichen Tonnen und Kritplätzen | Zusätzliche Fundstelle |
|---|---|---|
| Glut ★ | Mittlerer Laser mit 6 Schaden statt 5 | Die letzte Form, Akt I und II |
| Frost ★ | Großer Laser mit 7 Hitze statt 8 | Kalter Kern, Akt II |
| Donner ★ | PPK mit Mindestreichweite 2 statt 3 | Das letzte Shuttle, Akt III |

Nach einem bergungsfähigen Sieg mit mindestens einem Abschuss und zwei Bergungsrechten beträgt die Chance auf ein zusätzliches Angebot 8 %, bei Elite- und Bossgegnern 25 %. Prolog und Aufklärung sind ausgenommen. Der Fund kostet zwei Bergungsrechte und bleibt beim Ausbau erhalten. Der Fundwurf hängt vom Spielstand und Einsatz ab. Neuladen ändert ihn nicht. Die drei Varianten sind eigene Entwürfe für Bergungsrecht.

### Piloten und Kampf

Unter **Truppe** öffnet ein Tipp aufs Bild die [Auswahl aus 16 Porträts](portraets-4.1.0.png). Die Wahl wird pro Person gespeichert. Alte Spielstände bekommen automatisch ein Bild. Auf der [Initiativeleiste](initiative-4.1.0.png) und in der Waffenwahl steht neben der Teamnummer das Modell, etwa G1 LCT-1S.

| Spezialausbildung für je 6 XP | Wirkung |
|---|---|
| Nahschütze | −1 auf den Schusszielwert bis einschließlich drei Felder |
| Einsatzretter | +1 Initiative und −1 auf Steuern bei Geleit, Evakuierung und Sabotage |
| Wärmetechniker | Ab 5 Hitze ein zusätzlicher Punkt Kühlung |

Drei neue persönliche Merkmale ergänzen die Ausbildung. Nachtauge verbessert Schüsse bei Nacht oder Sturm um einen Punkt. Ruhige Atmung gibt denselben Vorteil im Stand auf mittlere Reichweite. Bleifuß erhöht den Schusszielwert nach dem Laufen um einen Punkt.

### Einheiten der Inneren Sphäre

Wespe WSP-1W (sechs kleine Laser), Heuschrecke LCT-1S (zwei KSR 2 und ein mittlerer Laser), Hetzer (Radfahrzeug mit AK/20) und ein Fußzug mit tragbaren MG ergänzen die Auswahl. Die frühere Grenze für Clan-Technik in Akt III bleibt bestehen.

Quelle ist die von [MekBay](https://github.com/MegaMek/mekbay) verwendete [MegaMek-Datenbasis](https://github.com/MegaMek/mm-data/tree/8100b7b609f12a6287fcaa74c281bd2065698363/data/mekfiles). Verwendet wurden `meks/3039u/Wasp WSP-1W.mtf`, `meks/3039u/Locust LCT-1S.mtf`, `vehicles/3039u/Hetzer Wheeled Assault Gun.blk` und `infantry/TW/IS Platoons/Foot Platoon (MG).blk`.

MegaMek Data © 2025–2026 The MegaMek Team. Die angepassten Einheitsdaten stehen unter [CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0/). Einbauplätze, Munitionslagerung, MG-Reichweite und Infanterieschaden sind vereinfacht. Der Hetzer hat eine neue Grafik. Die beiden Mechvarianten und der Fußzug verwenden vorhandene Motive.

### Vorschlag für den nächsten Umbau-Schritt

Ein **Planungsmodus** soll mehrere Änderungen gemeinsam berechnen. Bei einem Feuerunterstützer mit Hitzeproblemen könnte man einen großen Laser gegen zwei mittlere Laser und drei Wärmetauscher tauschen. Der Entwurf darf während der Bearbeitung zu schwer sein. Vor dem Einbau prüft die Werkstatt Tonnage, Kritplätze, Panzerungsgrenzen, Lager und Materialkosten zusammen.

Die Vergleichsansicht sollte Schaden auf 3, 6 und 12 Feldern sowie die Hitze nach drei Salven zeigen. So wird beim Beispiel der Verlust an Reichweite sichtbar, bevor der Spieler den Umbau bestätigt. Zusätzlich wären „Alles verwerfen“ und speicherbare Vorlagen je Modell sinnvoll. Das MechLab folgte in 4.3.0, die Reisekarte mit Flugkosten in 4.6.0.

### Prüfung

Sechs Testläufe unter Godot 4.7.2 mit 575 bestandenen Prüfungen, darunter 101 in `tests/release_410.gd`. Die neuen Tests prüfen unter anderem alle 22 Entscheidungen, die drei Notrufziele, Speichern und Laden, den Waffentausch bei vollem Lager sowie die Auswirkungen der Ausbildungen und Merkmale. Die Oberfläche wurde auf virtuellen Displays mit 540 × 960 und 576 × 1280 Pixeln geprüft. Die Android-Debug-APK trägt Versionscode 45 und dieselbe Signatur wie 4.0.0. Ein Test auf einem physischen Android-Gerät steht aus.

## 56. Roadmap ab 4.2

**Veröffentlicht ist [4.6.0](#60-version-460).** Die offenen Punkte der 4.2-Reihe und die Vertragsplanung aus 4.4 sind darin zusammengeführt. Die Beile aus der Planung für 4.2.4 sind bereits enthalten. Die folgenden Unterversionen beschreiben die geplante Reihenfolge. Die älteren Versionsvorschläge in Abschnitt 46 bleiben als Entwurf erhalten.

### 4.2 · Umbau und Kampagnenalltag

| Unterversion | Schwerpunkt | Stand |
|---|---|---|
| 4.2.0 | Werkstatt vor dem Finale, volle Boss-Mechs, Munitionsfächer und freie Kritplätze | Veröffentlicht |
| 4.2.1 | Startboni und korrekte Vorschau | In 4.6.0 enthalten |
| 4.2.2 | Aktübersicht und Hangar | In 4.6.0 enthalten |
| 4.2.3 | Händler nach jedem Gefecht | In 4.6.0 enthalten |
| 4.2.4 | Beil kaufen, bergen und nachrüsten | Vorgezogen auf 4.2.0 |
| 4.2.5 | Getrennte Schwierigkeitsbereiche und Balancetest | In 4.6.0 enthalten |

#### 4.2.0 · Munitionsfächer und freie Kritplätze

- [x] Intakte Fächer beim Ausbau ins Lager legen. Restmunition geht in den Vorrat. Reicht der Lagerplatz für die Munition nicht, bleiben Fach und Ladung im Mech. Leere Lagerfächer beanspruchen keine zusätzliche Tonnage.
- [x] Vorhandene Fächer auch unterwegs kostenlos wieder einbauen. Für eingebaute, intakte Waffen können passende leere Fächer unterwegs und in der Werkstatt gekauft werden. Bereits in 4.1.0 verschwundene Fächer sind im Spielstand nicht erfasst.
- [x] Alle zwölf Munitionsfächer in **0,5 t** für 1.500 ₡ oder **1 t** für 3.000 ₡ anbieten. Beide Größen benötigen je einen Kritplatz. Die kleine Ausführung fasst die halbe Anzahl vollständiger Schüsse oder Salven, abgerundet. Ein halbes MG-Fach fasst 100 Schuss, ein halbes AK/20-Fach zwei. Die Munition kommt beim Nachladen aus dem Vorrat.
- [x] [Freie Plätze pro Zone](umbau-munitionsfach.png) auf der Silhouette anzeigen. Die ausgewählte Zone zeigt freie und gesamte Kritplätze mit einem Balken. Einbauoptionen nennen Gewicht und Platzbedarf. Im selben Bildschirm kann der Spieler leere oder teilweise gefüllte Fächer nachladen.
- [x] Mit `tests/refit_ammo.gd` Ausbau, Lagergrenzen, Wiedereinbau, Kauf, Nachladen, Verbrauch und Spielstände prüfen. Virtuelle Handyansichten mit 540 × 960 und 576 × 1280 Pixeln kontrollieren.

#### 4.2.1 · Startboni am tatsächlichen Bedarf ausrichten

Vor 4.6.0 begann die Truppe mit 20.000 ₡, 40 Panzerpunkten, 10 Strukturteilen, 6 Ersatzteilen und einer Tonne Munition je benötigtem Typ. Die Materialwahl für 40-Tonner gab zusätzlich vier Ersatzteile und eine weitere Tonne je Typ oder bei reinen Energiemechs 16 Panzerpunkte. Der Gegenwert schwankt stark. Gerade bei zwei Munitionsarten füllt der Bonus das Lager, bevor der erste Bedarf bekannt ist.

| Geprüfter Startmech | Wert von Maras Werkzeugkiste zu heutigen Einkaufspreisen |
|---|---:|
| Clint, Whitworth, Hermes II | 11.000 ₡ |
| Vulcan | 12.500 ₡ |
| Cicada | 13.000 ₡ |
| Assassin, Sentinel | 14.000 ₡ |
| Alternative „Maras Notgroschen“ für alle sieben | 10.000 ₡ |

Die Rechnung setzt drei Ersatzteile mit 6.000 ₡ an, 16 Panzerpunkte mit 5.000 ₡ und die Tonne MG-Munition mit 1.500 ₡, andere Munition mit 3.000 ₡. Die Werte beschreiben den Einkaufspreis. Wie viel davon die Truppe wirklich braucht, zeigen die ersten Gefechte.

- [x] **40-Tonnen-Ausgleich** als Wahl zwischen 10.000 ₡ Bargeld und einer flexiblen Werkzeugkiste testen. Vorschlag für die Kiste sind drei Ersatzteile und 5.000 ₡ Materialguthaben. Das Guthaben gilt für Panzerung, Struktur und passende Munition beim Händler. Restbeträge bleiben erhalten, Zuzahlung ist möglich. Der kleine Mehrwert gleicht die Zweckbindung aus.
- [x] **Herkunft und Ausbildung** zusammen mit Ehrenbaum und Startmech prüfen. Der Agro-Mech-Fahrer bringt Material für 5.000 ₡, Maras Techniker für 6.000 ₡ und der Adel 10.000 ₡ in bar. Als ersten Versuch dem Fahrer zusätzlich fünf Strukturteile und dem Techniker acht Panzerpunkte geben. Bis zur ersten Rate verbrauchte und übrig gebliebene Teile, Munitionsmangel, Reparaturkosten und Zahlungsfähigkeit vergleichen. Dabei auch „Selbst schrauben“, die laufenden Löhne der Hausgarde und den Nutzen der XP- und Taktikboni einbeziehen.
- [x] **Vorschau korrigieren.** Aus den tatsächlichen Pilotenwerten nach Freischaltungen und gewählter Herkunft rechnen. Auf Normal mit „Veteran“ muss „Ruhig zielen“ den Wechsel von 3 auf 2 anzeigen. 4.1.0 zeigt 4 auf 3, vergibt aber korrekt 2. Auch Taktik mit Söldnerkind, eigene Startwerte und Lagergrenzen prüfen. Vorschau, eingebuchte Werte und geladener Spielstand müssen übereinstimmen.

#### 4.2.2 · Mehr Platz für die Aktkarte

- [x] Das Menü als kleines Zahnrad oben links mit ausreichend großer Berührungsfläche platzieren. Der Titel bekommt eigenen Platz und darf bei langen Truppen- oder Weltnamen umbrechen.
- [x] Geld, verfügbare Panzerpunkte, Ersatzteile und Strukturteile in einer kompakten Ressourcenzeile zeigen. Kontostand nur einmal anzeigen. Fälligkeit, Löhne und Warnungen bei fehlendem Geld erhalten. Werte nach Reparatur, Handel und Bergung sofort aktualisieren.
- [x] Die Schaltflächen „Mech“ und „Umbau“ sowie die Zeile zum aktiven Mech und Piloten aus der Aktübersicht entfernen. Zustand, Details und Umbau pro Mech im Hangar bündeln. Unterwegs gelten die bisherigen Werkstattgrenzen. Zurück führt zum zuvor gewählten Mech und anschließend zur bisherigen Kartenposition.
- [x] In Akt I und II sowie bei Basis und Aufträgen in Akt III mit 540 × 960 und 576 × 1280 Pixeln prüfen. Auch lange Namen, volle Lager, offene Reparaturen und eine fällige Rate dürfen weder Karte noch Menü verdecken.

#### 4.2.3 · Ein Händler nach jedem Kampf

- [x] Nach der Gefechtsabrechnung und einer möglichen Bergung immer **„Händler“** und **„Weiter“** anbieten, solange die Karriere fortgesetzt werden kann. Das gilt auch nach Prolog, Rückzug, gescheitertem Auftrag, bei Feldzugetappen und vor dem Aktwechsel. Der Besuch ist freiwillig und verbraucht keine weitere Station.
- [x] Jeder Händler führt eine kleine Auswahl an Standardausrüstung für den Umbau und Munition. Bei Munitionswaffen in der Lanze mindestens eine passende Sorte anbieten. Je nach Händler wechseln Waffen, Wärmetauscher, Sprungdüsen, Munitionsfächer, Sorten und Mengen. Panzerung, Struktur und Ersatzteile für frühe Engpässe vorsehen. Seltene Waffen bleiben besondere Funde, Clan-Technik bleibt bis zur Invasion gesperrt.
- [x] Vor dem Kauf Preis, Stückzahl, Gewicht, Lagerplatz und passende Mechs zeigen. Direkt vom Händler in den Hangar zum Umbau und wieder zurück wechseln können. Bestand und Käufe pro Gefecht speichern. Erneutes Öffnen oder Laden darf weder nachfüllen noch doppelt abbuchen. Bei vollem Lager den Kauf ohne Kosten blockieren.

#### 4.2.4 · Beil kaufen, bergen und nachrüsten

- [x] In der Werkstatt unter **Handel → Nahkampfwaffen** und beim fahrenden Händler ein Beil für 12.000 ₡ anbieten. Im Lager beansprucht es 3 t. Fehlt Geld oder Lagerplatz, bleibt der Kauf gesperrt.
- [x] Ein intaktes Beil eines ausgeschalteten Gegners lässt sich für ein Bergungsrecht einzeln auswählen. Ein zerstörter Arm liefert kein Beil. Wer den ganzen Mech nimmt, kann seine Ausrüstung später ausbauen.
- [x] Im **Umbau** den linken oder rechten Arm auswählen und das Beil aus dem Lager einsetzen. Erforderlich sind funktionierende Hand- und Unterarmaktivatoren, drei freie Kritplätze und genug freie Tonnage. Je Arm ist ein Beil zulässig. Die Einbauoption nennt Gewicht und Schaden für den gewählten Mech.
- [x] Kauf, Bergung, Einbau, Speichern, Laden und Angriff mit einem nachgerüsteten Phoenix Hawk in `tests/hatchet.gd` prüfen.

Die bestehenden Nahkampfregeln bleiben erhalten. Ein freier Arm kann weiterhin mit dem Beil zuschlagen und der andere mit der Faust. Beim 45-t-Phoenix-Hawk wiegt das Beil 3 t und verursacht bei einem Treffer gegen einen Mech 9 Schaden.

#### 4.2.5 · Schwierigkeit getrennt einstellen

Die vorhandenen Einzelwerte unter „Eigene“ bleiben zugänglich. Darüber vier unabhängig wählbare Bereiche mit den Stufen Leicht, Normal und Hart anbieten. Wer härtere Gefechte mag, kann beispielsweise Kampf auf Hart setzen und die übrigen Bereiche auf Normal lassen.

| Bereich | Stellschrauben |
|---|---|
| Kampf | Gegnerbudget, Pilotenerfahrung, Vorschaden, Tonnagegrenzen |
| Wirtschaft | Schulden, Zins, Tilgung, Löhne, Verkaufserlöse |
| Versorgung | Händlerbestand, Bergungsrechte, Reparaturpreise und -dauer |
| Entwicklung | XP je Einsatz, Abschuss und Ereignis |

- [x] Bestehende Gesamtprofile als Schnellwahl erhalten. Einzeländerungen als „Eigene“ mit sichtbarem Ehrenfaktor behandeln. Die Werte im Spielstand sichern und laufende Karrieren unverändert fortsetzen.
- [x] **Erster Vergleich auf Normal** ab der zweiten Hälfte von Akt I den maximalen Vorschaden gewöhnlicher Gegner von 25 auf 20 % senken. Damit treten sie etwas intakter an. Prolog, Bosse, Gegnerzahl, Preise und XP für diesen Versuch gleich lassen.
- [x] Mit identischen Startbedingungen erst 4.1.0, dann die neue Versorgung und zuletzt die schwierigere Variante vergleichen. Siegquote, Rückzüge, Reparaturkosten, leere Munitionslager und Pleiten bis zur ersten Rate erfassen. Mit und ohne Ehrenbaum getrennt auswerten. Die [Zielwerte aus Abschnitt 49.3](#493-messungen-und-spieltests) für normale Verträge liegen bei 80 % und für Elite bei 65 % auf Normal. Erst nach Spieltests entscheiden, ob die Erhöhung zum Standard wird.

### 4.3 · MechLab, Baupläne und Waffenvarianten

Die sechs Teilziele aus der Planung sind zusammen in [4.3.0](#58-version-430) erschienen. Die Nummern in der Tabelle zeigen die ursprünglich vorgesehene Aufteilung.

| Unterversion | Ziel |
|---|---|
| 4.3.0 | Mehrere Änderungen an Waffen, Fächern, Kühlung und Panzerung als Entwurf sammeln. Tonnage, Plätze, Lager und Kosten vor der gemeinsamen Freigabe prüfen. |
| 4.3.1 | Aktuellen und geplanten Aufbau auf 3, 6 und 12 Feldern vergleichen. Für drei Salven Schaden, Hitze und Munitionsverbrauch anzeigen. |
| 4.3.2 | Einzelne Änderungen rückgängig machen, Entwurf verwerfen und Baupläne pro Modell speichern. Fehlende Teile vor dem Anwenden anzeigen. |
| 4.3.3 | Weitere Nahkampfwaffen mit unterschiedlichen Einbauwerten und Stärken. |
| 4.3.4 | Seltene Waffen mit veränderten Reichweiten und Wärmeentwicklung. |
| 4.3.5 | Schadensboni, Zonenwirkung, Trefferboni und Balanceprüfung. |

#### 4.3.3 · Nahkampfvarianten

Leichtbeil und Spaltbeil nutzen die Regeln des normalen Beils. Die Einbauoptionen berücksichtigen Tonnage, Plätze sowie Hand und Unterarm. Die zweite Hand bleibt frei.

#### 4.3.4 · Seltene Waffen und Reichweiten

Alle zehn Effekte sind im Spiel. Jede dieser Waffen hat einen Vorteil gegenüber der Standardausführung.

| Verbesserung | Wirkung | Stand |
|---|---|---|
| Mindestreichweite ändern | Den Mindestabstand der Waffe verkürzen. Bei Donner sinkt er von 3 auf 2 Felder. | Donner vorhanden |
| Nahreichweite +1 | Die kurze Reichweite endet ein Feld später. | Funke |
| Mittlere Reichweite +2 | Die mittlere Reichweite endet zwei Felder später. | Bogen |
| Lange Reichweite +4 | Die maximale Reichweite wächst um vier Felder. | Horizont |
| Schaden +1 | Ein zusätzlicher Schadenspunkt. Glut verursacht 6 statt 5. | Glut vorhanden |
| Schaden +2 | Zwei zusätzliche Schadenspunkte. | Brand |
| Schaden +4 gegen bestimmte Zonen | Vier zusätzliche Punkte nur bei tatsächlichem Treffer der angegebenen Zone. | Sehne |
| Wärme −1 | Die Waffe erzeugt pro Schuss einen Punkt weniger Hitze. Frost erzeugt 7 statt 8. | Frost vorhanden |
| Trefferbonus +1 | Der W20-Zielwert sinkt um einen Punkt. | Fokus |
| Trefferbonus +2 | Der W20-Zielwert sinkt um zwei Punkte. | Adler |

Bei einer Standardreichweite von 3/6/9 ergeben sich je nach Variante 4/6/9, 3/8/9 oder 3/6/13. Alle drei Reichweiten müssen in aufsteigender Reihenfolge bleiben. Der Mindestabstand und die Hitze dürfen nicht unter null fallen.

#### 4.3.5 · Schadensboni, Trefferchance und Balance

- [x] Die zusätzlichen Schadens- und Trefferboni aus 4.3.4 umsetzen. Bei Raketen und Streuschaden den Bonus höchstens einmal je erfolgreichem Waffenangriff vergeben. Der Zonenbonus greift erst nach Ermittlung des Trefferorts und nur bei einer passenden Zone.
- [x] Die stärkeren Vorteile +2 Schaden, +2 Trefferbonus und +4 Zonenschaden als seltenere Funde testen. Zunächst mit Rumpf- oder Gliedmaßenzonen beginnen und Kopftreffer gesondert bewerten.
- [x] Im Lager, in der Bergung, vor dem Tausch und in der Schussvorschau dieselben Werte zeigen. Varianten müssen nach Ausbau, Wiedereinbau und Laden eindeutig erhalten bleiben.

### 4.4 · Sternenkarte und Verträge

Beide Teilziele aus Abschnitt 46 sind in [4.6.0](#60-version-460) enthalten.

| Unterversion | Ziel |
|---|---|
| 4.4.0 | Reisezeit und Flugkosten auf der Sternenkarte von Akt III vor der Auswahl anzeigen. |
| 4.4.1 | Transport und Kommandorecht in die Vertragsverhandlung aufnehmen. |

### 4.5 · Beginn der Clan-Invasion

[4.5.0](#59-version-450) erweitert den Vertrag von 3050 um die zweite Welle und die Herausforderung des Sternkommandanten.

### 4.6 · Nachschub und Verträge

[4.6.0](#60-version-460) verbindet Händler, Startboni, Aktübersicht und getrennte Schwierigkeitsbereiche mit der Reiseplanung aus 4.4. Die strengere Vorschadensgrenze bleibt optional.

### 4.7 bis 4.9 und Akt IV

Die Unterpunkte beschreiben die Reihenfolge innerhalb der jeweiligen Ausgabe. Die Änderungen an der Logistik bis 4.7.4 werden zusammen als 4.7.0 ausgeliefert. Wartungsstände bleiben für Korrekturen und Balance offen.

| Stand | Aufgabe und Abnahme |
|---|---|
| 4.7.0 | Lager in Waffen, Munition, Module, Mechkomponenten und sonstige Ausrüstung gliedern. Alphabetische Stapel mit Anzahl, Variante, Zustand, Qualität und freier Kapazität. Einzelverkauf und Einbau erhalten. |
| 4.7.1 | Grundlager, bezahlte Stufen und dauerhafte Ehrenboni unabhängig ausbauen. Alte Käufe übernehmen und seltene Clan-Beute berücksichtigen. |
| 4.7.2 | Bis zwölf Stellplätze, Lanze und Reserve unterscheiden. Pro Mech nach Gewicht abrechnen, Gesamtbetrag und Fälligkeit vorab ausweisen und mit frühen Einnahmen vergleichen. |
| 4.7.3 | Bei der Bergung Chassis und Bestand vergleichen. Zerlegung mit Vorschau auf Waffen, Munition, Material, Ersatzteile, freie Piloten und Lagergrenze bestätigen. Kein Verkaufserlös. Abbruch und doppelte Eingaben sicher behandeln. |
| 4.7.4 | Tausch einschließlich verbesserter Waffen nach Endgewicht, Zone, Kritplätzen und Voraussetzungen prüfen. Bei Fehlern alles erhalten, auch halbe Munitionsfächer. |
| 4.8.0 | Gleichzeitigen Beschuss vorausberechnen. Panzerung, Struktur, Zonenverlust, Krits, Explosionen, Pilotenverletzung, Bewusstlosigkeit, Stürze, Fahrzeuge, Mechs, Gebäude, Token und Protokoll beim zugehörigen Treffer aufdecken. Kumulative Folgen erst nach den nötigen Treffern. Eingaben sperren, Überspringen mit exaktem Endstand. |
| 4.8.1 | W20-Balance vorab prüfen. AK/2 bis AK/20 inklusive Varianten und Clan-Technik bei echten Treffern gewichten. Begrenzter Zuschlag nur auf Schadensproben wegen Beschuss, Protokoll und Rücksetzung je Phase. |
| 4.9.0 | In Akt III Auftraggeber, Einsatz, Fortschritt und verfügbare Lanze für variable Transportgrenzen berücksichtigen. Auch freie Verträge, verschiedene Positionen und Höhen, bezahltes Risiko, feste Konditionen vor Annahme. |
| 4.9.1 | Vergütung, Bergungsrechte, Erfolgsprämien, Bonusziele, Ruf, Teile, Ausrüstung, seltene Waffen, Chassis und Technik nach Fraktion, Auftraggeber, Gegnern, Einsatz, Gefahr, Grenze, Ruf und Fortschritt variieren. Verhandlungen erhalten und mehrere Kampagnen wirtschaftlich vergleichen. |
| 4.9.2 | Bossorte im Code prüfen und Varianten vorschlagen. Kein Rückzug, Werkstatt vor dem Finale, vollständig instand gesetzte Gegner und erzählerische Schauplätze erhalten. |
| 5.0.0 | Akt IV knüpft an das Vermächtnis von Akt III an. |

**Durchgängig** gelten deutsche Hochformat-Ansichten, erreichbare Aktionen, Scrollen mit Positionswiederherstellung, Schutz vor Mehrfachauslösung und Details per Tipp. Die taktische Karte bleibt zentral. Kürzel, sichtbare Ausrichtung, Einzelinitiative, Hitzeänderung, Front, Heck, Struktur, Gebäudeschutz, Stürze und die Trennung von Beil und Faust bleiben Prüfpunkte. Das gilt auch für Porträts, Ausbildung, Eigenschaften, XP, Rekruten, Gegnerentwicklung, Markt, Händlerwechsel, freie Umbauten, Akt-I-Verhandlungen nach dem Prolog und ein bis drei zusätzliche Ein-Punkt-Funde nach der freien Auswahl. Die zehn seltenen Effekte stehen in Abschnitt 4.3.4.

Pro Minor-Release vier zeitlich passende Einheiten mit eigenen Bildern und geprüften Daten. Industrielle Militärillustrationen orientieren sich an den vorhandenen Mechs. Clan-Modelle bleiben dunkel mit je einem kräftigen roten, grünen oder blauen Akzent. Die Invasion beginnt in Akt III. Leichte Mechs, Umbauten und unterschiedliche Karrieren sollen tragfähig bleiben. Gefahren entstehen durch Aufträge, Gegner und Ressourcen, Verluste sollen verkraftbar sein. Weitere Ziele sind einzigartige Maschinen mit Geschichte, Flashpoints, besondere Ausrüstung, Begegnungen und Ereignisse, Spezialausbildungen, Eigenschaften und weitere Clan-Einsätze. Die älteren offenen Punkte aus 49.4 bleiben erhalten.

### Weiterer Ausblick

Einzigartige Mechs und Flashpoints bleiben ohne feste Versionsnummer. **5.0.0** bleibt das langfristige Ziel für Akt IV, der an das Vermächtnis aus Akt III anknüpft. Für neue Einheiten gilt weiterhin die [Planung aus Abschnitt 49.4](#494-weitere-planung-bis-akt-iii).

## 57. Version 4.2.0

### Vor dem Finale

In allen drei Akten liegt die letzte feste Werkstatt auf [Station 11 von 12](plan-4.2.0.png). Danach folgt direkt das Finale. In Akt I und II zieht die zweite feste Werkstatt von Station 10 auf 11 um. Die erste bleibt auf Station 5. In Akt III führt ein Knopf in der [letzten Werkstatt](werkstatt-4.2.0.png) zum Mechmarkt und wieder zurück. Das kostet keine weitere Station. In den ersten beiden Verträgen bleibt die Wahl zwischen Werkstatt und Markt erhalten.

Wenn auf einer gespeicherten Route die Werkstatt direkt vor dem Boss fehlt, öffnet sie sich einmal vor der Einsatzbesprechung. Dieser Besuch zählt keine zusätzliche Station. Bereits laufende Gefechte werden mit dem gespeicherten Zustand fortgesetzt.

Alle gegnerischen Mechs starten im Finale mit voller Panzerung, Struktur und Munition. Das gilt auch für Eskorte und Reserven. Der Schwierigkeitsregler für Vorschäden wirkt weiterhin in normalen Gefechten. Fahrzeuge, VTOL und Infanterie behalten die bisherigen Regeln. Die [Einsatzbesprechung](boss-4.2.0.png) berücksichtigt den vollen Zustand beim Risiko. Wer Funksabotage wählt, senkt die Initiative des Bosses in jeder Runde um 2. Hat der Pirat in diesem Akt geholfen, beträgt der Abzug 4. Aufklärung und Feldreparatur bleiben unverändert.

Der Umbau umfasst die in Abschnitt 56 beschriebenen Munitionsfächer mit 0,5 und 1 t, die Anzeige freier Kritplätze und das ursprünglich für 4.2.4 geplante Beil. Die Regeln für Beil und Faust bleiben gleich.

### Vier Einheiten der Inneren Sphäre

| Einheit | Ausstattung | Quelldatei |
|---|---|---|
| Hunchback HBK-4SP | 50 t, zwei KSR 6, vier mittlere und ein leichter Laser | `meks/3039u/Hunchback HBK-4SP.mtf` |
| UrbanMech UM-R60L | 30 t, AK/20 mit fünf Schuss und ein leichter Laser | `meks/3039u/UrbanMech UM-R60L.mtf` |
| Harasser | 25 t, Luftkissenfahrzeug mit zwei KSR 6 | `vehicles/3039u/Harasser Missile Platform.blk` |
| MG-Sprungzug | 21 Soldaten, drei Felder Sprungweite | `infantry/TW/IS Platoons/Jump Platoon (MG).blk` |

Die Werte stammen aus der von [MekBay](https://github.com/MegaMek/mekbay) verwendeten [MegaMek-Datenbasis](https://github.com/MegaMek/mm-data/tree/8100b7b609f12a6287fcaa74c281bd2065698363/data/mekfiles) (© 2025–2026 The MegaMek Team, [CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0/)). Für das Spiel sind die Platzverteilung, die Munitionslager des Harasser und die Feuerkraft des Infanteriezugs vereinfacht. Die vier Einheiten verwenden vorhandene Grafiken.

### Prüfung

`tests/release_420.gd` prüft die drei Akte mit einer bis vier eigenen Maschinen, alle drei Vorbereitungen, einen älteren Pfad nach Speichern und Laden, den Wechsel zum Mechmarkt und die vier neuen Einheiten. Zusammen mit den acht Testsuiten für 3.15 bis 4.1, Kampagnenoberfläche, Munitionsfächer und Beil liefen 860 Prüfungen ohne Fehler. Die drei Ansichten oben stammen von einem virtuellen Display mit 540 × 960 Pixeln.

Die Android-APK hat Versionscode 46 und dieselbe Debug-Signatur wie 4.1.0. SHA-256 des Downloads ist `785527fe69a45f7cc9a56c080970a91b3014651e13bd3b9a15c0af349ef9db9b`.

## 58. Version 4.3.0

### Schaden und Trefferseite

In den [Kampfdetails](zustand-4.3.0.png) zeigt die Silhouette links Panzerung und Struktur jeder Zone. Rechts stehen die drei Heckpanzerungen. Ein Tipp auf einen Bereich zeigt die genauen Werte der Zone. Arme, Beine und Kopf haben jeweils nur eine Panzerung. Das Heck der drei Torsozonen hat eigene Panzerung, die Struktur ist mit der Vorderseite geteilt.

- Die Ausrichtung der Beine bestimmt die Trefferseite. Eine Torsodrehung ändert den eigenen Feuerbogen. Die Grenzlinien bei 150° und 210° zählen zur rechten bzw. linken Flanke.
- Wenn ein Treffer einen Arm oder ein Bein zerstört, bleibt beim Übertrag in den Torso die ursprüngliche Angriffsseite erhalten. Das Gefechtsprotokoll nennt die Angriffsseite, den weitergeleiteten Schaden und die Zielzone.
- Gebäude schützen pro Treffergruppe um aufgerundete Festigkeit zu Phasenbeginn geteilt durch zehn, höchstens um den Schaden dieser Gruppe. Erst nach allen Angriffen zieht das Spiel die Summe vom Gebäude ab. Treffen Schüsse die von einem einstöckigen Gebäude geschützten Beine, nimmt dieses Haus den ganzen Treffer. Wenn vorgelagertes Gelände die Beine schützt, wird dieser Treffer dem Gebäude am Ziel nicht mehr angerechnet.

Bei der Prüfung des Berichts aus 4.1.0 ergaben 58 protokollierte Abzüge zusammen 150 abgefangene Schadenspunkte. Die folgenden Fälle sind in `tests/release_430.gd` nachgestellt.

| Fall | Abrechnung |
|---|---|
| Catapult K2, 20:01:10 | Festigkeit 33, bis zu 4 pro Gruppe. Die sieben Abzüge 2, 4, 2, 2, 2, 4 und 4 ergeben 20. Es bleiben 13. |
| Ostroc, 20:02:23 | Festigkeit 4. Neun Gruppen verlieren je 1. Das Haus stürzt am Phasenende ein und verursacht 2 Schaden. |
| Brakk, 20:14:48 | Festigkeit 32. Zwei Treffer verlieren je 4, zwei Beintreffer gehen mit 5 und 3 ganz in die Deckung. Es bleiben 16. |

Der Bericht markiert 34 Torso-Treffer am Heck. Die vollständigen Positionen und Ausrichtungen zu jedem Schuss fehlen. Die beiden Fehler bei der Trefferseite und beim Übertrag sind im Programm reproduzierbar. Welche älteren Treffer davon betroffen waren, lässt sich aus dem Bericht allein nicht sicher bestimmen.

### MechLab

**Hangar → Umbau → MechLab** öffnet einen [Entwurf](entwurf-4.3.0.png). Unterwegs gelten die bisherigen Beschränkungen beim Teilekauf. Die Werkbank darf vorübergehend überlastet sein. Die Schaltfläche **Prüfen** öffnet die [Freigabe](freigabe-4.3.0.png). Dort stehen Kosten, Lagerplatz, freie Kritplätze und alle Änderungen. Ein Schritt lässt sich zurücknehmen, der ganze Entwurf verwerfen. Erst die Freigabe ändert Mech, Lager und Konto.

Je Modell und Karriere gibt es drei Bauplanplätze. Sie speichern Bestückung und Panzerungsgrenzen. Beim Laden wird der Entwurf mit vorhandenem Material und den üblichen Kaufoptionen aufgebaut. Fehlt etwas, bleibt der bisherige Entwurf bestehen. Schäden bleiben erhalten. Aufgestockte Panzerung muss weiterhin in der Reparatur aufgefüllt werden.

Der Vergleich simuliert drei stehende Frontsalven auf jeweils 3, 6 und 12 Felder. Er zeigt maximalen Schaden, Resthitze nach drei Kühlphasen und verbrauchte Schüsse. Waffen mit gemeinsamer Munition teilen sich den Vorrat. Würfel, Trefferorte, Bewegung, Abschaltung und Wetter bleiben in dieser Vorschau außen vor.

### Ausrüstung und Einheiten

| Beil | Preis | Kritplätze | Gewicht pro angefangene | 45-t-Mech |
|---|---:|---:|---:|---|
| Leichtbeil | 9.000 ₡ | 2 | 20 t | 3 t, 7 Schaden |
| Beil | 12.000 ₡ | 3 | 15 t | 3 t, 9 Schaden |
| Spaltbeil | 18.000 ₡ | 4 | 12 t | 4 t, 12 Schaden |

Alle drei Beile benötigen Hand und Unterarm. Die zweite Hand bleibt frei. Die beiden neuen Beile sind im Handel, als intakte Teile und gelegentlich im Depot verfügbar. Ein Depotfund hat nach einem bergungsfähigen Abschuss bei mindestens einem Bergungsrecht eine Chance von 6 %.

Die sieben neuen seltenen Waffen aus Abschnitt 56 basieren auf dem mittelschweren Laser. Die Chance auf einen seltenen Waffenfund bleibt 8 % bzw. 25 % bei Elite und Boss. Innerhalb des Angebots sind Brand, Sehne und Adler jeweils nur ein Viertel so häufig wie eine einzelne andere Variante. Sehne wirkt nur bei einem tatsächlichen Treffer auf einen vorhandenen Arm oder ein Bein. Weder Kopf noch Rumpf erhalten den Bonus. Keine der neuen Waffen verteilt einen Bonus auf mehrere Raketengruppen.

[Neue Grafiken im Hangar](modelle-4.3.0.png) für Hunchback HBK-4SP, UrbanMech UM-R60L, Commando COM-3A und Locust LCT-1M. Im Scharmützel kommen vier Einheiten der Inneren Sphäre hinzu.

| Einheit | Ausstattung | Quelldatei |
|---|---|---|
| Commando COM-3A | 25 t, zwei KSR 6, Flammenwerfer, ML | `meks/3039u/Commando COM-3A.mtf` |
| Locust LCT-1M | 20 t, zwei LSR 5, ML | `meks/3039u/Locust LCT-1M.mtf` |
| Scorpion ML | 25 t, zwei ML, MG | `vehicles/3039u/Scorpion Light Tank (ML).blk` |
| Motorisierter MG-Zug | 28 Soldaten, 3 Bewegungspunkte | `infantry/TW/IS Platoons/Motorized Platoon (MG).blk` |

Daten aus der von [MekBay](https://github.com/MegaMek/mekbay) verwendeten [MegaMek-Datenbasis](https://github.com/MegaMek/mm-data/tree/8100b7b609f12a6287fcaa74c281bd2065698363/data/mekfiles) (© 2025–2026 The MegaMek Team, [CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0/)). Die Umsetzung vereinfacht interne Komponenten und Infanteriewerte. Der Panzer und der Zug nutzen vorhandene Illustrationen.

### Karriere

Am Raumhafen zieht das Spiel für neue Karrieren einen vorgeschädigten 30-Tonner aus Spider SDR-5V und SDR-5K, Javelin JVN-10N und JVN-10F, Falcon FLC-4N und Valkyrie VLK-QA. Das Ergebnis ist pro Karriere fest. Nach dem Sieg erhältst du diesen Mech und Jory. Alte Karten behalten ihren gespeicherten Gegner.

Die [Verhandlung](vertrag-4.3.0.png) über Vorschuss, Bergung und Siegprämie gilt auch für bezahlte normale und Eliteverträge in Akt I. Der Überfall am Raumhafen und das Bossfinale sind keine solchen Verträge.

Bei einem bergungsfähigen Sieg mit mindestens einem Abschuss verteilst du alle Bergungspunkte selbst. Die Auszahlung für ungenutzte Rechte bleibt bestehen. Zusätzlich werden nach deiner Auswahl ein bis drei zufällige Posten für je einen Punkt aus der übrigen Beute eingelagert. Möglich sind Bauteile, Gliedmaßen und Munition, soweit sie vollständig ins Lager passen. Gewählte Einzelposten sowie Teile bereits geborgener Maschinen sind ausgeschlossen. Fehlen geeignete Posten oder Lagerplatz, kann der Bonus kleiner ausfallen. Prolog und Aufklärung bleiben ausgenommen.

### Prüfungen

Zehn automatisierte Testsuiten mit 1.111 Prüfungen, darunter 244 in `tests/release_430.gd`. Die Handyansichten wurden auf virtuellen Displays mit 540 × 960 und 576 × 1280 Pixeln geprüft. Die Android-APK trägt Versionscode 47 und die Debug-Signatur von 4.2.0. Ein Test auf einem physischen Android-Gerät steht aus.

## 59. Version 4.5.0

### Beginn der Clan-Invasion

In Akt III zeigt die [Heimatbasis 3050](basis-4.5.0.png) die drei Clan-Mechs mit Namen, Gewicht und Erkennungsmerkmal. Für vor dem Update unterschriebene Verträge bleibt der gespeicherte Einsatzplan bestehen. Wer die neuen Einheiten sofort ausprobieren will, kann sie im Scharmützel wählen.

1. Beim Erstkontakt führt ein Locust IIC die Patrouille an. Auf mehr als sechs Feldern können seine acht ER-Kleinlaser nicht feuern. Der mittlere Pulslaser reicht bis zwölf Felder.
2. In der zweiten Welle rückt eine Nova Prime an. Bei geringer Kampfkraft übernimmt der Locust IIC. Stärke der Lanze, Schwierigkeit und Transportgrenze bestimmen die Begleitung.
3. Im [Briefing](gebot-4.5.0.png) kannst du die Vorhut abfangen oder die Herausforderung annehmen. Der Timber Wolf ersetzt dann ihren Anführer. Eskorte, Transportlimit und Vertragsziel bleiben gleich. Ein Sieg bringt zwei zusätzliche Bergungsrechte. Die Wahl bleibt bis zum Start änderbar.
4. Danach folgen Werkstatt und Markt auf der vorletzten Station sowie die Verteidigung von Voss gegen Oberst Lehnert.

### Modelle und Technik

Der [Centurion CN9-AH](hangar-4.5.0.png) trägt die sandfarbene Lackierung der Inneren Sphäre, eine AK/20 und einen LSR-10-Werfer. Die dunklen Clan-Mechs haben jeweils eine Akzentfarbe. Der Locust IIC trägt Grün, die Nova Blau und der Timber Wolf Rot.

| Neue Einheit | Ausstattung im Spiel | Quelldatei |
|---|---|---|
| Nova Prime (Black Hawk) | 50 t, zwölf ER-Mittellaser, fünf Sprungdüsen, Kühlung 36 | `meks/3050U/Black Hawk (Nova) Prime.mtf` |
| Timber Wolf Prime (Mad Cat) | 75 t, zwei Clan-LSR-20, zwei schwere und zwei mittlere ER-Laser, mittlerer Pulslaser, zwei MG, Kühlung 34 | `meks/3050U/Mad Cat (Timber Wolf) Prime.mtf` |
| Epona Prime | 50 t, Schwebepanzer mit vier mittleren Pulslasern und KSR 4 | `vehicles/3060u/Epona Pursuit Tank Prime.blk` |
| Clan-Fußtrupp | 25 Soldaten mit Lasergewehren | `infantry/TW/Clan Points/Clan Foot Point (Laser).blk` |

Ein Clan-Doppelwärmetauscher belegt zwei Plätze, wiegt eine Tonne und kühlt zwei Punkte. Clan-LSR-20 haben keine Mindestreichweite und nutzen die vorhandenen LSR-20-Fächer. Die Epona verwendet die normale KSR-4-Mechanik für die Streak-KSR. Die Umsetzung vereinfacht interne Komponenten und Infanterieregeln.

Quelle ist die von [MekBay](https://github.com/MegaMek/mekbay) verwendete [MegaMek-Datenbasis](https://github.com/MegaMek/mm-data/tree/8100b7b609f12a6287fcaa74c281bd2065698363/data/mekfiles). MegaMek Data © 2025–2026 The MegaMek Team. Die angepassten Einheitsdaten stehen unter [CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0/).

### Prüfungen

Elf automatisierte Testsuiten mit 1.352 Prüfungen. Die 241 Prüfungen in `tests/release_450.gd` decken unter anderem die Zeitlinie, alle vier Lanzengrößen, die gespeicherte Herausforderung, den Bergungsbonus und gemischte LSR-Munition ab. Hinzu kommen sechs KI-Gefechte und die Ansichten bei 540 × 960 und 576 × 1280 Pixeln. Die APK hat Versionscode 48 und dieselbe Debug-Signatur wie 4.3.0. Ein Test auf einem physischen Android-Gerät steht aus.

## 60. Version 4.6.0

### Nachschub im Feld

Nach der Bergung oder einem überstandenen Rückzug kannst du den [Feldhändler](dealer-4.6.0.png) besuchen oder direkt weiterziehen. Das gilt auch am Raumhafen, nach gescheiterten Aufträgen mit fortgesetzter Karriere, zwischen Feldzugsetappen und vor dem Aktabschluss. Es vergeht keine zusätzliche Station. Im Hangar kannst du sofort umbauen und im Reparaturbildschirm nachladen.

Jede Etappe hat einen eigenen gespeicherten Bestand. Der Händler bietet Material, Standardwaffen, Kühlung oder Sprungdüsen, Munition und ein Munitionsfach an. Bei einer Lanze mit Munitionswaffen führt er mindestens eine passende Sorte. Der Preis gilt je Paket. Leere Fächer belegen erst mit geladener Munition Lagergewicht. Die Anzeige zum Tausch prüft Gewicht und Plätze. Die konkrete Einbauzone prüfst du im MechLab.

### Start, Übersicht und Schwierigkeit

- Bei 40 t wählst du 10.000 ₡ oder drei Ersatzteile und 5.000 ₡ Materialguthaben. Beim Kauf von Panzerung, Struktur und passender Vorratsmunition wird das Guthaben zuerst verbraucht. Der Rest bleibt für spätere Einkäufe.
- Der Agro-Mech-Fahrer bringt 16 Panzerpunkte und fünf Strukturteile mit. Maras Techniker gibt drei Ersatzteile und acht Panzerpunkte. Die Vorschau berücksichtigt Platz, Veteran und Taktikboni.
- Die [Aktübersicht](akt2-4.6.0.png) zeigt Kontostand, Vorräte, Fälligkeit und offene Reparaturen. Über das Zahnrad oben links erreichst du das Menü. Details, Reparatur und Umbau liegen bei den jeweiligen Mechs im Hangar.
- Bei einer [neuen Karriere](setup-4.6.0.png) lassen sich Kampf, Wirtschaft, Versorgung und Entwicklung getrennt einstellen. Die drei Gesamtprofile und alle Einzelwerte bleiben verfügbar. Mischungen gelten als „Eigene“ mit Ehrenfaktor 0,75. Gespeicherte Einzelwerte und der Ehrenfaktor laufender Karrieren bleiben erhalten.

### Flüge und Vertragswahl in Akt III

Auf der [Sternenkarte](route-4.6.0.png) werden Kosten und Reisezeit vor der Unterschrift angezeigt. Die Pauschale für Hin- und Rückflug wird beim Abschluss des Vertrags einmalig abgezogen. Pro sieben Reisetagen sinkt die verbleibende Ausfallzeit verletzter Piloten um eine Station. Bereits unterschriebene Altverträge werden nicht nachberechnet.

| Ziel | Tage | Flugkosten | Kürzere Ausfallzeit |
|---|---:|---:|---:|
| Hesper IV | 0 | 0 ₡ | 0 |
| Valdris | 7 | 6.000 ₡ | 1 |
| Ostara | 14 | 12.000 ₡ | 2 |

**Zusatzfracht** erhöht das Transportlimit der zweiten Mission um 60 t. Dafür sinkt der Grundsold je Sieg um 4.000 ₡. **Eigenes Kommando** vertauscht die ersten beiden Aufträge und kostet ein Bergungsrecht je Einsatz. Beide Optionen lassen sich kombinieren. Die Reihenfolge der Clan-Wellen, die Werkstatt und der Schlusskampf um Voss bleiben erhalten. Für die Schlussverteidigung zahlt der Rat weiterhin 90.000 ₡ Grundsold.

### Vier neue Einheiten

| Einheit | Ausstattung | Quelldatei |
|---|---|---|
| Warhammer WHM-6L | 70 t, zwei PPK, zwei Flammenwerfer, je zwei kleine und mittlere Laser, KSR 6 | `meks/3039u/Warhammer WHM-6L.mtf` |
| Griffin GRF-1E „Sparky“ | 55 t, PPK, fünf mittlere Laser, fünf Sprungdüsen | `meks/3039u/Griffin GRF-1E Sparky.mtf` |
| Vedette AK/2 | 50 t, AK/2, KSR 2 und MG | `vehicles/3039u/Vedette Medium Tank (AC2).blk` |
| Motorisierter Laserzug | 28 Soldaten mit Lasergewehren, drei Bewegungspunkte | `infantry/TW/IS Platoons/Motorized Platoon (Laser).blk` |

Alle vier sind im Scharmützel frei wählbar. Der Griffin stammt aus dem Jahr 3035 und erscheint in der Karriere frühestens in der Periode 3042. [Neue Bilder im Hangar](modelle-4.6.0.png). Quelle ist die von [MekBay](https://github.com/MegaMek/mekbay) verwendete [MegaMek-Datenbasis](https://github.com/MegaMek/mm-data/tree/8100b7b609f12a6287fcaa74c281bd2065698363/data/mekfiles). MegaMek Data © 2025–2026 The MegaMek Team. Die an die Spielregeln angepassten Einheitsdaten stehen unter [CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0/).

### Balancetest und Prüfung

`tests/balance_460.gd` vergleicht vier feste Startfolgen mit Clint, Werkzeugkiste und Ausbildung „Ruhig zielen“, jeweils mit und ohne Veteran und Vorrat auf Stufe 1. Für den Vergleich beginnt jede Folge gegen einen UrbanMech wie in 4.1.0. Es folgen bis zu drei Verträge ohne zusätzliche Werkstatt. Die KI zahlt freie Bergungsrechte aus, kauft bei knappem Vorrat Material und repariert im Feld. Der Vergleich umfasst 63 frühe Gefechte in drei Durchläufen. Die Option für den späteren Vorschaden wirkt erst ab Station 7 und liefert bis zur ersten Rate dieselben Werte wie die neue Versorgung.

| Durchlauf | Ehrenbaum | Siege / Gefechte | Feldreparatur je Start Ø | Nicht ganz nachgeladen | Erste Rate erreicht |
|---|---|---:|---:|---:|---:|
| 4.1.0 | ohne | 7/11 | 51.194 ₡ | 2 | 0/4 |
| 4.1.0 | mit | 6/10 | 37.288 ₡ | 2 | 0/4 |
| 4.6.0 | ohne | 8/11 | 71.488 ₡ | 3 | 1/4 |
| 4.6.0 | mit | 6/10 | 41.319 ₡ | 1 | 0/4 |

Es gab keine Rückzüge und keine registrierten Pleiten. Viele Läufe endeten im Kampf vor der Abrechnung. Die Daten erlauben daher keine verlässliche Aussage zur Zahlungsfähigkeit. Die [Rohdaten](balance-4.6.0.csv) enthalten auch die verbliebenen Materialien. Die historische Version ist Commit `3b5c8b9`. Für die Wiederholung im jeweiligen Projekt das Skript mit einem eigenen temporären HOME und `-- baseline`, `-- supply` oder `-- trial` starten.

In 32 weiteren KI-Gefechten auf Station 8 gewannen die eigenen Einheiten pro Variante sechs von acht normalen und vier von acht Eliteverträgen. Die Begrenzung auf 20 % Vorschaden änderte bei diesen Seeds keinen Ausgang. Die Stichprobe ist klein. Normal bleibt bei maximal 25 %. Unter „Eigene“ kann man die strengere Grenze ab Station 7 in Akt I zuschalten.

Zwölf Testsuiten mit 1.464 Prüfungen, darunter 112 für 4.6.0. Die Handyansichten und die Rückkehr zur vorherigen Scrollposition wurden auf 540 × 960 und 576 × 1280 Pixeln geprüft. Die Android-APK trägt Versionscode 49 und dieselbe Debug-Signatur wie 4.5.0. Ein Test auf einem physischen Android-Gerät steht aus.

## 61. Version 4.7.0

**Hangar, Lager und Logistik.** Das Lager fasst regulär 75 t. Die sechs Schritte um je 25 t kosten 15.000, 25.000, 40.000, 55.000, 75.000 und 100.000 ₡. Dazu kommen unabhängig bis zu dreimal 20 t für 15, 30 und 50 Ehre. So sind 285 t möglich. Alte Karrieren erhalten 45 t mehr Grundraum, bezahlte Stufen werden aus Startwert, bisheriger Größe und Ehrenbonus ermittelt. Erst nach dieser Umrechnung wird die Stufenzahl separat gespeichert. Die gruppierte Ansicht lässt die einzelnen Datensätze unverändert.

Der Hangar wächst in Akt I auf zehn Plätze, ab Akt II auf zwölf. Damit ist noch Platz für die Ehrenverstärkung beim Aktwechsel. Die letzten zwei Plätze kosten 115.000 ₡. Der laufende Unterhalt pro Abrechnung beträgt 10 ₡ je Tonne plus 20 ₡ je Tonne oberhalb von 50. Für 20, 50, 75 und 100 t sind das 200, 500, 1.250 und 2.000 ₡. Vier leichte Maschinen zu 20 t kosten 800 ₡, zwölf Atlas 24.000 ₡. Bei 30.000 ₡ Beispielvergütung kostet das erste Paar aus 40 und 30 t zusammen 2,3 % einer Mission, die zwölf Atlas 80 %. Die Abrechnung erfolgt mit den Raten und Löhnen, in Akt III als Teil des Basisunterhalts. In acht frühen KI-Läufen von `balance_460.gd` gab es keine Insolvenz. Nur zwei Läufe erreichten Station vier. Diese Stichprobe belegt keine allgemeine Erfolgsgarantie.

Bei vollem Hangar zuerst die gewünschten Wracks auswählen. Unter den Angeboten die eigenen Maschinen zum Zerlegen markieren. Erst die letzte Bestätigung übernimmt die gesamte Auswahl. Der Kommandant ist geschützt. Der Ertrag muss einschließlich der gewählten Beute passen. Separates Zerlegen im Hangar erlaubt wie bisher Überladung. Leere Munitionsfächer belegen dort kein Gewicht. Unter **Umbau → Waffentausch** wird die frei werdende Masse der Lagerwaffe sofort gegengerechnet. Entwürfe dürfen bis zur Freigabe überladen sein.

### Schauplätze der Finalkämpfe

| Akt | Finale | Weitere Karten |
|---|---|---|
| I | Ruk auf normalem Gelände | Normal sowie Wüste, Eis, Regen, Sumpf, Nacht, Sturm, Vulkan, Gebirge und Stadt |
| II | Brakk auf Valdris in der Stadt | Ostara mit Wüste, Gebirge, Sturm und Nacht. Valdris mit Stadt, Regen, Sumpf und Nacht. Beide auch normal. |
| III | Lehnert an der Werkstatt Voss, Stadt | Hesper IV mit Stadt, Valdris mit Eis, Ostara mit Wüste |

`Career._random_env` und die Zuweisung beim Erstellen des Bossknotens sowie `Act3.sign_contract` bestimmen die Umgebung. Der Kartenseed variiert das Gelände. Die drei Bossumgebungen sind fest. Künftig könnten Ruks Anmarsch durch Wald, Wüste oder Gebirge, Brakks Raumhafen und Industrieviertel sowie befestigte Militärstellungen um Voss die Deckung variieren. Eis wäre für einen Außenposten auf Valdris geeignet. Die Handlung und Bossregeln bleiben unverändert.

### Fahrzeuge

| Fahrzeug | Bewegung | Quelldatei ohne .blk | Baujahr | Frühester Akt |
|---|---|---|---|---|
| [Goblin](../assets/vehicles/goblin.svg) | 45 t · 4 BP | Goblin Medium Tank  | 2500 | 1 |
| [J. Edgar](../assets/vehicles/edgar.svg) | 25 t · 11 BP | J. Edgar Light Hover Tank  | 2722 | 1 |
| [Condor](../assets/vehicles/condor.svg) | 50 t · 8 BP | Condor Heavy Hover Tank  | 2564 | 2 |
| [Hetzer AK/10](../assets/vehicles/hetzer10.svg) | 40 t · 4 BP | Hetzer Wheeled Assault Gun (AC10) | 2893 | 1 |

Wie bei den weiteren Fahrzeugen aus 4.8 und 4.9 stammen die angepassten Daten aus [MegaMek Data, vehicles/3039u](https://github.com/MegaMek/mm-data/tree/8100b7b609f12a6287fcaa74c281bd2065698363/data/mekfiles/vehicles/3039u), © 2025–2026 The MegaMek Team, [CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0/). Die Fahrzeuge nutzen die vorhandene Fahrzeugkühlung ohne Mech-Hitzeskala und Munitionsfächer im Heck. Die eigenen SVG-Illustrationen folgen der Fahrzeugansicht des Spiels.

13 Testsuiten mit 1.538 Prüfungen. Zusätzlich wurde eine mit 4.6.0 erstellte Karriere mit Lagerausbau, Ehre und Meisterstück geladen, erneut gespeichert und wieder geladen. Die Debug-APK hat Versionscode 50 und dieselbe Signatur wie 4.6.0. Ein Gerätetest steht aus.

## 62. Version 4.8.0

**Waffenfeuer und Erschütterungen.** Die Anzeige startet mit dem Zustand vor der Salve. Für jeden erklärten Angriff übernimmt sie bei Ankunft den bis dahin berechneten Stand mitsamt Treffergruppen, Zonen, Pilot, Fahrzeugen und Protokoll. Absorbierter Schaden erscheint an der Gebäudefestigkeit. Einsturz und kumulative Sturzproben folgen nach den beteiligten Angriffen am Phasenende. Die Regeln verrechnen weiterhin die gleichzeitige Salve. Ein Tipp auf die Karte springt zum vollständigen Ergebnis. Während der Wiedergabe bleiben Befehle gesperrt. Die Karriere speichert den berechneten Stand.

Vor der Änderung wurden alle 20 Würfelergebnisse für Zielwerte 5, 7, 9, 13 und 17 verglichen. Jeder zusätzliche Punkt erhöht die Fehlschlagschance im mittleren Bereich um fünf Prozentpunkte. Bei Zielwert 7 führen +1, +2, +3 und +4 von 30 % auf 35 %, 40 %, 45 % und 50 %. Daher gilt die Grenze +3. AK/2, /5, /10 und /20 liefern je 1, 2, 3 und 4 Impulspunkte bei Schaden am Mech. Bis zu sechs Punkte werden gesammelt und halbiert, aufgerundet. Nur die Probe wegen des Phasenschadens erhält den Zuschlag. Fehlschüsse und komplett absorbierte Treffer zählen nicht. Varianten verwenden die Basiswaffe. Nach der Phase verfällt der Wert auch unterhalb der Schadensschwelle.

| Fahrzeug | Bewegung | Quelle wie in Abschnitt 61 | Baujahr | Frühester Akt |
|---|---|---|---|---|
| [Pike](../assets/vehicles/pike.svg) | 60 t · 3 BP | Pike Support Vehicle  | 2987 | 2 |
| [Partisan](../assets/vehicles/partisan.svg) | 80 t · 3 BP | Partisan Heavy Tank  | 2791 | 2 |
| [AK/2-Träger](../assets/vehicles/accarrier.svg) | 60 t · 3 BP | AC/2 Carrier  | 2520 | 2 |
| [Patton](../assets/vehicles/patton.svg) | 65 t · 4 BP | Patton Tank  | 3027 | 2 |

Die 14 Testsuiten umfassen 1.589 Prüfungen. Die Wiedergabe wird bei Start, im Flug, beim Einschlag und nach Abbruch sowie bei regulärem Ablauf mit der Simulation verglichen. Android-Versionscode 51, gleiche Debug-Signatur, kein physischer Gerätetest.

## 63. Version 4.9.2

**Rollende Versorgung und neue Aufträge.** Diese Ausgabe bündelt 4.9.0 bis 4.9.2. Die [Sternenkarte](vertraege-4.9.2.png) zeigt vor der Unterschrift Flug, Transportgrenze, Aufschlag, Zusatzauftrag und mögliche Sachprämien. Jeder Auftraggeber erhält je Karriere und Vertragsperiode einen eigenen, reproduzierbaren Wurf. Öffnen und Verhandeln verbrauchen keine Zufallszahlen der Karriere. Unterschriebene Altverträge behalten ihre Stationen und Leistungen.

### 4.9.0 · Transport

- Die Begrenzung betrifft höchstens einen Einsatz. In den ersten beiden Verträgen sind erster, zweiter und dritter Kampfeinsatz sowie kein Limit gleich wahrscheinlich. Der dritte Kampf folgt auf den Werkstattbesuch. Im letzten Vertrag kommen nur die ersten beiden Einsätze oder keine Grenze infrage. Die Verteidigung von Voss bleibt frei.
- Der Auftraggeber reserviert anhand seines ursprünglichen Missionsplans, der Periode und der Auftragsart mindestens 100 t. Damit kann jeder einzelne Kommandomech mitfliegen. Engere Grenzen erhöhen die Vergütung des betroffenen Einsatzes um bis zu 13.000 ₡. Die zusätzliche Fracht kostet 4.000 ₡ pro regulärem Sieg und bringt 60 t. Bei freiem Transport ist der Schalter inaktiv.
- Kommandorecht vertauscht die ersten beiden Aufgaben. Die gebuchte Landung bleibt an ihren Termin gebunden. Der Tausch kostet ein Bergungsrecht pro Einsatz und setzt mindestens zwei voraus. Der Gegneretat berücksichtigt das Tonnagelimit wie bisher.

### 4.9.1 · Vergütung und Bonusziele

Grundsold und Abschlussprämie streuen nach Auftraggeber und Periode. Die Anzahl der Bergungsrechte schwankt um bis zu eins, mit gegenläufigem Soldanteil. Der Gegnervergleich kann bis zu 22.500 ₡ Risikozuschlag bringen. Fraktionsruf und Kommandostand wirken auf die Abschlussprämie. Vorschuss, Siegprämie und Bergungsverhandlung der ersten Akte bleiben bestehen.

Ein Zusatzauftrag knüpft an ein bestehendes Bonusziel im ersten oder zweiten Einsatz an. Möglich sind Gebäudeschutz, ein schneller Sieg, keine ausgeschiedene Maschine oder unverletzte Piloten. Bei Erfolg gibt es zusätzlich ein bis vier Ersatzteile, je nach Lage Ruf und gelegentlich Ausrüstung, eine seltene Waffenvariante oder ein Chassis. Der Griffin 1E kommt frühestens 3042, Clan-Technik erst 3050. Ist kein Platz, gibt es den Verkaufswert der Ausrüstung oder 30.000 ₡ für das Chassis. Diese Ersatzleistung gilt ausschließlich für die Sonderprämie. Die [Verschrottung bei der Bergung](bergung-4.9.2.png) bringt kein Geld.

### 4.9.2 · Kartenprüfung und Korrekturen

Das [Ergebnis der Kartenprüfung](#schauplätze-der-finalkämpfe) bleibt gültig. Nur Brakk und Lehnert nutzen Stadtumgebungen. Die vorgeschlagenen Schauplätze sind Optionen für später. Rückzugssperre, Werkstatt und intakte Gegner bleiben bestehen.

In 4.8.0 konnten die Bilder der Wiedergabe die Festigkeit eines Gebäudes mit dem laufenden Gefecht teilen. Jetzt kopiert das Spiel die Kartendaten sowohl beim Sichern als auch beim Laden jedes Bildes. Im Test bleibt das Haus bis zum Treffer auf 40, danach auch bei mehrfacher Wiedergabe auf 36. **Für Gefechte mit Gebäuden auf 4.9.2 aktualisieren.**

Das [Lager](lager-4.9.2.png) zeigt Namen neben den Waffensymbolen. Die Listen in Handel, Werkstatt, Vertragswahl und Umbau merken sich ihre Scrollposition. Bei der Bergung sind veraltete Bestätigungen gesperrt. Alle zwölf [neuen Fahrzeuge](fahrzeuge-4.9.2.png) haben eigene SVGs mit überarbeiteten Laufwerken, Aufbauten und Waffen.

| Fahrzeug | Bewegung | Quelle wie in Abschnitt 61 | Baujahr | Frühester Akt |
|---|---|---|---|---|
| [Drillson](../assets/vehicles/drillson.svg) | 50 t · 9 BP | Drillson Heavy Hover Tank  | 3025 | 2 |
| [Ontos](../assets/vehicles/ontos.svg) | 95 t · 3 BP | Ontos Heavy Tank  | 2832 | 3 |
| [LSR-Träger](../assets/vehicles/lrmcarrier.svg) | 60 t · 3 BP | LRM Carrier  | 2470 | 3 |
| [Harasser Laser](../assets/vehicles/laserharasser.svg) | 25 t · 10 BP | Harasser Laser Platform  | 2957 | 1 |

### Vergleich über drei Akte

[Messdaten](kampagnen-4.9.2.csv) aus `tests/balance_492.gd`. Pro Version vier Startwerte (4920 bis 4923) und drei Auftragsarten (0 Garnison, 1 Schutz, 2 Überfall) über je 36 Stationen. In der Vergleichsversion 4.6.0 wurde nur die dort fehlende Abfrage des Mechunterhalts im Test auf null gesetzt. Der Test verwendet den Clint, die Technikerherkunft und beide Wege durch Akt II. Er bevorzugt Verträge, setzt Siege in Runde neun, überspringt optionale Ereignisentscheidungen und verbucht nach dem Prolog bis zu 22.000 ₡ je Gefecht als Reparaturrücklage. Bis zu zwei Bergungsrechte werden als verwendet gerechnet, übrige werden ausgezahlt. Keine Käufe oder freiwilligen Ausbauten. Dadurch sind die Endstände günstiger als in einer verlustreichen Karriere.

| Mittlerer Nettozuwachs in Akt III | 4.6.0 | 4.9.2 |
|---|---:|---:|
| Garnison | 477.500 ₡ | 546.550 ₡ |
| Schutzvertrag | 583.000 ₡ | 597.875 ₡ |
| Überfall | 680.250 ₡ | 729.650 ₡ |

Alle 24 Läufe erreichten den Abschluss. Der mittlere Kontostand am Ende der Karriere stieg von 2.266.781 auf 2.313.648 ₡ (+2,1 %). Der Mechunterhalt kostete im kleinen Bestand insgesamt 6.300 bis 8.700 ₡. Der Überfall ist bei Auszahlung vieler Rechte weiterhin lukrativ. Ohne diese Auszahlung, bei Reparaturen und mit zwölf schweren Maschinen verändert sich der Vergleich. Die Simulation isoliert die Abrechnung. Siegchancen, Bedienbarkeit und langfristiger Schwierigkeitsgrad brauchen weitere Spieltests.

### Freigabe

Godot 4.7.2, 15 Testsuiten mit 3.709 bestandenen Prüfungen. Hochformat auf virtuellen Displays mit 540 × 960 und 576 × 1280 Pixeln. Zwei mit Tag v4.6.0 erzeugte Spielstände geprüft, darunter ein laufendes Gefecht mit unterschriebenem Schutzvertrag. 225 t, Runde und Zufallszustand blieben erhalten. APK für ARMv7 und ARM64, Versionscode 52, gleiche Debug-Signatur wie 4.6.0. Ein physisches Android-Gerät stand nicht zur Verfügung.
