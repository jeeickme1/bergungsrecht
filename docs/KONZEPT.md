# BERGUNGSRECHT – Spielkonzept (Arbeitstitel)

Rundenbasiertes Roguelite im BattleTech-Universum · Persönliches Projekt · Stand: 10.12.2026 (Version 1.4.0)

---

## 1. Die Idee

Du bist ein MechKrieger ohne Mech. Dir gehören ein altersschwaches Landungsschiff, eine Handvoll Schulden und deine Fähigkeiten. Du nimmst gefährliche Verträge der Großen Häuser an und kämpfst mit Würfeln und Ausrüstungskarten ums Überleben. Mit jedem Run bringst du etwas Bergungsgut nach Hause, bis aus deiner Ein-Personen-Truppe eine echte Söldnereinheit geworden ist.

### Grundprinzipien

1. **Knappheit ist der eigentliche Gegner.** Munition, Ersatzteile, Vorräte und Hitze sind knapp. Fast jede Entscheidung kostet etwas, das später fehlt.
2. **Ein Mech ist ein Schatz.** Einen Mech zu erbeuten ist ein Höhepunkt. Einen zu verlieren tut richtig weh.
3. **Scheitern bringt dich weiter.** Jeder Run bringt der Einheit etwas, auch ein gescheiterter.
4. **Schwer, aber nachvollziehbar.** Gegner zeigen an, was sie vorhaben. Eine Niederlage soll sich wie ein eigener Fehler anfühlen, nicht wie Würfelpech.

---

## 2. Setting

- **Zeit:** um 3025, im Dritten Nachfolgekrieg. Die Technologie verfällt, Mechs werden über Generationen vererbt, und Technik aus der Zeit des Sternenbunds („LosTech“) ist fast legendär. Dass Mechs selten sind, ergibt sich also direkt aus dem Setting.
- **Fraktionen:** Die Häuser Davion, Steiner, Kurita, Liao und Marik treten als Auftraggeber und als Gegner auf. Piraten aus der Peripherie und Banditen sind neutrale Gegner.
- **Ausgangslage:** Die Spielfigur hat ihren Mech verloren. Ihr bleibt ein altes Landungsschiff der Leopard-Klasse mit kaum Crew und einem laufenden Kredit.
- **Story:** Im freien Spiel gibt es keine Handlung, die Atmosphäre entsteht über Gegner, Welten und Ereignistexte. Der Modus **Karriere** bekommt eine kurze Geschichte (Entwurf für Akt 1: `KARRIERE.md`).

---

## 3. Spielablauf im Überblick

```
   LANDUNGSSCHIFF (Meta)                      RUN (ca. 60 min)
 ┌───────────────────────┐   Vertrag    ┌─────────────────────────────────┐
 │ Abteilungen ausbauen  │ ───────────▶ │ Etappe 1 → Etappe 2 → Etappe 3  │
 │ Crew anheuern         │              │ Karte mit Abzweigungen          │
 │ Pilot trainieren      │ ◀─────────── │ Kämpfe, Bergung, Ereignisse     │
 │ Hangar bestücken      │    Ertrag    │ Boss am Ende jeder Etappe       │
 └───────────────────────┘ (auch bei    └─────────────────────────────────┘
                            Scheitern)
```

---

## 4. Vertragsverhandlung (Kernmechanik)

Vor jedem Run liegen **3 Vertragsangebote** auf dem Tisch. Jedes Angebot legt fest:

- den **Auftraggeber**, also das Haus, für das du arbeitest,
- den **Gegner**, also ein anderes Haus oder Piraten,
- die **Welt** mit ihren Umweltbedingungen,
- die **Schwierigkeit** und die **Belohnung**.

Danach verhandelst du. Du verteilst **Verhandlungspunkte** auf vier Bereiche. Wie viele Punkte du hast, hängt von deiner Einheitsbewertung und deiner Crew ab.

| Bereich | Wirkung |
|---|---|
| **Vorschuss** | C-Bills zu Beginn des Runs |
| **Versorgung** | Munition, Ersatzteile und Vorräte zum Start |
| **Bergungsrechte** | Wie viele erbeutete Gegenstände du am Ende behalten darfst |
| **Erfolgsprämie** | C-Bills für das Schiff, aber nur wenn der Vertrag erfüllt wird |

Damit triffst du vor jedem Run die Grundsatzentscheidung: Willst du diesen Run sicherer überleben, oder setzt du auf langfristigen Gewinn für die Einheit?

---

## 5. Die Spielfigur: Pilot und Plattform

Die Spielfigur besteht aus zwei Teilen.

- **Pilot = Würfelpool.** Das sind deine Fähigkeiten. Sie bleiben dauerhaft erhalten und wachsen über die Meta-Progression.
- **Plattform = Deck, Panzerung und Systeme.** Die Plattform kann sich innerhalb eines Runs ändern.

| Plattform | Handgröße | Besonderheiten |
|---|---|---|
| **Zu Fuß** | 3 | Kaum Panzerung, keine Hitze. Kann sich verstecken und Kämpfen ausweichen. Hat die Spezialaktion **Kapern**. |
| **Fahrzeug** (Schwebe- oder Kettenpanzer) | 4 | Keine Hitze. Billig zu reparieren, aber anfällig für Antriebstreffer, die es bewegungsunfähig machen. |
| **Mech** (leicht bis überschwer) | 5 | Hat Hitze, Trefferzonen, Sprungdüsen und Nahkampf. Teuer im Unterhalt. Schwere Mechs haben mehr Tonnage und Panzerung, leichte weichen besser aus. |

Ein starker Pilot in einer schwachen Plattform kann nicht alle Würfel sinnvoll einsetzen, weil ihm die passenden Karten fehlen. Das Wechselspiel zwischen Pilot und Plattform braucht also keine Zusatzregel.

**Plattform wechseln innerhalb eines Runs:**

- **Kapern:** Du übernimmst zu Fuß ein bewegungsunfähiges Fahrzeug oder einen Mech mit verletztem Pilot. Du erhältst die Plattform samt ihren Schäden.
- **Bergen und instand setzen:** In einer Feldwerkstatt baust du ein erbeutetes Wrack mit Ersatzteilen wieder auf.
- **Schleudersitz:** Wird dein Mech zerstört, steigst du aus. Das kostet 1 Verletzung, danach geht es zu Fuß weiter. Der Mech wird zum Wrack.
- **Tod des Piloten:** Nach 6 Verletzungen endet der Run.

---

## 6. Kampfsystem

> **Regelgrundlage:** Classic BattleTech (Total Warfare) in der Umrechnung der *Classic BattleTech Miniatures Rules* (`../references/CBTMiniRules_Final.pdf`). Zoll werden halbiert zu Feldern: 2 Zoll = 1 Feld.

> **Stand des Prototyps (v1.0.0, 09.12.2026):** Zuschläge mit Faktor 2 statt 3 (6.0), Spielerstart Schütze 4 / Steuern 5. In der Karriere eine **Lanze** mit bis zu 4 Mechs und Piloten (Aktionskarten nur für den Hauptpiloten), Personal mit Löhnen, Hangar ausbaubar, **Umbau** nach Brettspielregeln, **Umgebungen** auf der Gefechtskarte (7.2), kürzere Berichte, Bewegungsradius der Gegner beim Antippen, klarere Anzeige bei mehreren Zielen. 12 neue Mechs (33 insgesamt). Einzelheiten in `KARRIERE.md` 21.
>
> **Stand v0.8.0 (08.12.2026):** Neu in 0.8: Reparatur nach Zonen mit Panzerungsschrott und Strukturteilen aus der Bergung, Pilotenübersicht mit Erfahrungspunkten, Teamnamen „Lanze“ und „Gegner“ statt Blau und Rot, dazu Panther, Centurion, Rifleman und Awesome.
>
> **Stand v0.7.0:** Die **Karriere, Akt 1** ist spielbar (Konzept und Umsetzungsstand in `KARRIERE.md`), mit **Aktionskarten** im Gefecht (Startdeck 8 + „Erinnerung an Mara“, 2 ziehen, 1 spielen). Neu sind Commando, UrbanMech, Stinger und Phoenix Hawk sowie AK/10 und Großer Laser. Das Scharmützel bleibt wie in v0.6.0, ohne Karten.
>
> **Stand v0.6.0:** Gekämpft wird nach dem **Grundspiel** der Regelvorlage, aber **alle Würfe sind W20** (siehe 6.0). Die W10-Würfel mit Zuweisung (6.1), die Pflichtplätze (6.2) und die Karten (6.3) sind **verworfen**: Es gibt keine vorgewürfelten Werte mehr, die man Waffen zuweist. Die Karten kehren später als **Sonderaktionen** zurück (6.0b). Zwei Teams zu je 1–4 Mechs, jedes Team vom Spieler oder von der KI gesteuert. Ein Zug läuft wie im Brettspiel: Initiative (W20 je Team, der Verlierer zieht zuerst), Bewegung abwechselnd, Waffenangriffe erklären und gleichzeitig abhandeln, Nahkampf, Hitzephase, Endphase. Das Spiel startet mit einem Hauptmenü: **Karriere** (ausgegraut, kommt mit dem Roguelite-Teil), **Scharmützel** (freies Gefecht wie oben) und **Einstellungen**. Die Abschnitte 6.4 bis 6.8 gelten weiter, soweit sie keine W10-Schwellen, Pflichtplätze oder Karten nennen.

### 6.0 Würfelsystem: W20 mit eigenen Zuschlägen (Entscheidung 08.12.2026)

Jede Probe ist **W20 ≥ Zielwert**. Eine **natürliche 20 gelingt immer, eine natürliche 1 misslingt immer**, jede Probe liegt also zwischen 5 % und 95 %. Die Zuschläge sind eigene W20-Werte, ungefähr das **Dreifache** der Brettspielwerte (ein Punkt = 5 %).

| Baustein | Brettspiel (2W6) | W20 |
|---|---|---|
| Schütze 4 / Steuern 5 | 4 / 5 | Grundwert 0 / 3 (3 × Wert − 12) |
| Reichweite kurz / mittel / weit | 0 / +2 / +4 | 0 / +6 / +12 |
| Eigene Bewegung Gehen / Laufen / Springen | +1 / +2 / +3 | +3 / +6 / +9 |
| Ziel bewegt 3–4 / 5–6 / 7–9 / 10–17 / 18–24 / 25+ Felder, Sprung | +1 … +6, +1 | +3 … +18, +3 |
| Hitze ab 8 / 13 / 17 / 24 | +1 / +2 / +3 / +4 | +3 / +6 / +9 / +12 |
| Wald je Punkt, Teildeckung | +1, +1 | +3, +3 |
| Ziel bewegungsunfähig | −4 | −12 |
| Tritt / Stoßen (auf Steuern) | −2 / −1 | −6 / −3 |
| Abschalten vermeiden ab Hitze 14 / 18 / 22 / 26 | 4 / 6 / 8 / 10 | 0 / 6 / 12 / 18 |
| Bewusstsein nach 1–5 Treffern | 3 / 5 / 7 / 10 / 11 | −3 / 3 / 9 / 18 / 21 |

Mit Grundwert 0 für Schütze 4 liegen die Chancen in der Mitte nah am Brettspiel (Zielwert 7 → W20 ≥ 9 = 60 % statt 58 %, Zielwert 8 → ≥ 12 = 45 % statt 42 %). An den Rändern weicht es ab: Ein leichter Schuss wird nie sicherer als 95 %, und ein Schuss, der im Brettspiel unmöglich wäre (Zielwert 13+), trifft noch mit einer natürlichen 20 (5 %). Die KI plant solche Schüsse nicht ein, und „Alle möglichen“ wählt sie nicht mit an.

Tabellen, bei denen die Augenzahl zählt, haben eigene W20-Bereiche:
- **Trefferzonen** (von vorn): Mitteltorso 1 und 10–11, rechter Arm 2–4, rechtes Bein 5–6, rechter Torso 7–9, linker Torso 12–14, linkes Bein 15–16, linker Arm 17–19, 20 = **Kopf nur mit Bestätigung** (zweiter W20 ≥ 11, sonst Mitteltorso). Damit Kopf 2,5 % statt 2,8 %. Eine 1 gibt wie die 2 im Brettspiel eine Krit-Chance durch intakte Panzerung. Seiten entsprechend.
- **Krits:** 1–12 keiner, 13–17 einer, 18–19 zwei, 20 drei (Gliedmaße oder Kopf abgerissen).
- **Cluster:** neun Bereiche (1–2, 3–4, 5–6, 7–9, 10–12, 13–15, 16–17, 18–19, 20). Eine LSR-20 bringt im Mittel 12,3 Raketen ins Ziel (Brettspiel 12,7).
- **Faustschlag, Tritt, Sturzrichtung:** die W6-Tabellen auf W20-Bereiche verteilt.

Pilotenwerte bleiben in Brettspiel-Zahlen (kleiner = besser) und werden über 3 × Wert − 12 umgerechnet. In den Einstellungen lassen sich die Piloten der Spieler und der KI getrennt wählen: Grün (5/6), Regulär (4/5), Veteran (3/4), Elite (2/3).

**Seit 1.0.0 (aus 0.10.0) gilt Faktor 2 statt 3:** Ein Brettspielpunkt ist 2 W20-Punkte (`Defs.STEP`), verankert bei Zielwert 7 ≈ W20 9. Reichweite 0/+4/+8, eigene Bewegung +2/+4/+6, Ziel bewegt +2 … +12 (Sprung +2), Hitze +2 … +8, Wald und Teildeckung je +2, bewegungsunfähig −8, Tritt −4, Stoßen −2; Abschalten vermeiden ab 14/18/22/26 mit 3/7/11/15, Bewusstsein nach 1–5 Treffern 1/5/9/15/17. Pilotenwerte = 2 × Brettspielwert − 5: Spielerstart 4/5 (Brettspiel ≈ 4,5/5), Grün 5/7, Regulär 3/5, Veteran 1/3, Elite −1/1. Mit Faktor 2 wiegen Schütze, Reichweite und Bewegung so viel wie im Brettspiel, nur die Ränder (5 % / 95 %) bleiben. Alte Speicherstände werden umgerechnet.

**Von 0.9.0 bis 0.9.x** waren die Pilotenwerte direkt W20-Punkte, die zum Zielwert addiert werden (kleiner = besser): Grün 6/6 (Startwert in der Karriere), Regulär 3/3, Veteran 0/0, Elite −3/−3. Der Schütze ist damit gegenüber der alten Umrechnung um 3 Punkte schwerer (ein grüner Pilot trifft 15 % seltener), Steuern bleibt gleich. Die Gegner nutzen dieselbe Skala. Ein Aufstieg senkt den Wert um 1 (Kosten in KARRIERE.md 19). Alte Speicherstände werden umgerechnet.

### 6.0b Sonderaktionen (Entwurf, ersetzt die Karten)

> **Weiterentwickelt (08.12.2026):** Die Sonderaktionen sind jetzt **Aktionskarten** mit Vor- und Nachteil, Startdeck 8 Karten, 2 ziehen pro Runde. Ausgearbeitet in `KARRIERE.md`, Abschnitt 8. Der Rest dieses Abschnitts ist die erste Ideensammlung.

Die Karten werden zu **Sonderaktionen**: **einmal pro Runde und Pilot** darf eine besondere Aktion ausgeführt werden, die dem Spieler einen Vorteil bringt. Kosten sind noch offen. Mögliche Kostenarten zum Abwägen: Hitze, ein Vorrat pro Gefecht (z. B. Fokuspunkte), Abklingzeit in Runden, oder eine Bindung an Komponenten (Aktion nur, solange das passende Teil intakt ist). Ideen, die zu den Regeln passen:
- **Gezielter Schuss:** ein Schuss mit +6, dafür Trefferzone aus zwei Würfen wählen.
- **Salve konzentrieren:** alle Treffer einer Salve auf dieselbe Zone wie der erste Treffer.
- **Kühlschub:** sofort −5 Hitze, dafür in dieser Runde nicht laufen.
- **Ausweichschritt:** Zielbewegung zählt +3 höher, dafür −3 auf eigene Schüsse.
- **Stabilisieren:** eine Pilotenprobe in dieser Runde mit −6.
- **Wiederholungswurf:** einen eigenen Wurf neu würfeln (der zweite zählt).

Die alten Abschnitte 6.1 bis 6.3 bleiben als Entwurfsgeschichte stehen.

### 6.1 Würfel = Fähigkeiten

Alle Würfel sind **W10**. Die zehn Seiten erlauben feine Abstufungen: Ein Modifikator von ±1 verschiebt nur 10 % der Spanne, und die Schadenswerte aus BattleTech (5, 10 …) lassen sich fast direkt übernehmen.

Es gibt vier Würfelarten:

| Würfel | Wofür |
|---|---|
| **Schießen** (rot) | Waffen |
| **Steuern** (blau) | Nahkampf, Ausweichmanöver, Aufstehen, Gleichgewicht halten |
| **Technik** (gelb) | Kühlung, Notreparatur, Elektronik, Reaktor unter Kontrolle halten |
| **Neutral** (weiß) | Passt in jeden Platz, zählt aber −2 |

- Zu Beginn jedes Zuges wird der ganze Pool geworfen. Der Pool ist die Energie, die dir in diesem Zug zur Verfügung steht.
- Der Start-Pool hat 3 Würfel, je einen Schießen-, Steuern- und Technik-Würfel.
- Würfel, die du nicht einsetzt, kühlen jeweils um 1 Hitze ab. So ist kein Wurf ganz verloren.

### 6.2 Proben als Pflichtplätze

Im Brettspiel gibt es viele Proben, etwa gegen Abschalten, Stürzen oder Bewusstlosigkeit. Hier gibt es dafür **keinen eigenen Wurf**. Stattdessen erscheint ein **Pflichtplatz**: ein Würfelplatz mit einer Bedingung, der zu Beginn deines Zuges neben deinen Karten liegt. Füllst du ihn mit einem passenden Würfel, ist die Probe bestanden. Bleibt er leer oder reicht der Würfel nicht, tritt die Folge ein.

| Probe | Pflichtplatz | Folge bei Misserfolg |
|---|---|---|
| Abschalten (Hitze ab 14) | Technik ≥ 4, steigt mit der Hitze | Der Mech schaltet ab: ein Zug ohne Aktionen, keine Verteidigung |
| Munitionsexplosion (Hitze ab 19) | Beliebiger Würfel ≥ 5, steigt mit der Hitze | Ein zufälliger Munitionsvorrat explodiert |
| Sturz (siehe 6.7) | Steuern ≥ 5 | Der Mech stürzt |
| Bewusstsein (ab der 3. Verletzung) | Beliebiger Würfel ≥ 3 + Zahl der Verletzungen | Der Pilot ist einen Zug bewusstlos |

Proben kosten also gute Würfel, die dann für Waffen fehlen. Der Zufall bleibt dabei „vorn“: Du kennst deinen Wurf, bevor du entscheidest, ob du die Probe bestehst oder die Folge in Kauf nimmst.

### 6.3 Karten = Ausrüstung

Das Deck ist die Bewaffnung und Ausstattung deiner Plattform. Jede Karte hat diese Angaben:

- einen **Würfelplatz** (Würfelart und Bedingung, z. B. „Schießen ≥ 4“),
- einen **Effekt**,
- **Kosten** (Hitze und Munition),
- eine **Reichweite**,
- ein **Gewicht** in Tonnen und eine Zahl von **Kritplätzen**,
- die **Zone**, in der die Ausrüstung montiert ist (siehe 6.5).

**Waffenwerte wie im Brettspiel.** Schaden, Hitze und Reichweite einer Waffe sind fest. Der Schießen-Würfel ist der **Trefferwurf**. Wie im Brettspiel wird zuerst ein **Zielwert auf 2W6** zusammengezählt:

| Baustein | Zuschlag |
|---|---|
| Schütze (Grundwert) | 4 |
| Reichweite | kurz +0, mittel +2, weit +4 |
| Mindestreichweite | Minimum − Distanz + 1, wenn das Ziel zu nah steht |
| Eigene Bewegung | Stehen +0, Gehen +1, Laufen +2, Springen +3 |
| Bewegung des Ziels | nach gezogenen Feldern: 3–4 +1, 5–6 +2, 7–9 +3, 10–17 +4, ab 18 +5; gesprungen +1 |
| Eigene Hitze | ab 8: +1, ab 13: +2, ab 17: +3, ab 24: +4 |
| Schäden | Sensoren +2, Schulter +4, Ober- oder Unterarm +1 (nur Waffen in diesem Arm) |
| Liegen | Schütze liegt +2. Ziel liegt: auf 1 Feld −2, sonst +1 |
| Ziel bewegungsunfähig oder abgeschaltet | −4 |

Der Zielwert wird in eine **W10-Schwelle** übertragen, die fast dieselbe Chance hat:

| Zielwert (2W6) | 2–3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 | 11–12 | ab 13 |
|---|---|---|---|---|---|---|---|---|---|---|
| **W10 ≥** | 1 | 2 | 3 | 4 | 5 | 7 | 8 | 9 | 10 | unmöglich |
| Chance W10 | 100 % | 90 % | 80 % | 70 % | 60 % | 40 % | 30 % | 20 % | 10 % | 0 % |
| Chance 2W6 | 100/97 % | 92 % | 83 % | 72 % | 58 % | 42 % | 28 % | 17 % | 8/3 % | 0 % |

Weil du deinen Wurf vorher kennst, entscheidest du selbst, welcher Würfel auf welche Waffe kommt. Eine Waffe, auf der ein ausreichender Würfel liegt, trifft. Die Karte zeigt die Schwelle jeder Waffe live an; tippst du sie ohne Würfel an, siehst du die ganze Rechnung. Ein Würfel weit über der Schwelle bringt bei Raketen mehr Treffer und bei einer 10 einen gezielten Schuss.

Die drei Waffengattungen spielen sich unterschiedlich:

| Gattung | Eigenschaften |
|---|---|
| **Energiewaffen** (Laser, PPK) | Keine Munition, aber viel Hitze. **Drosselbar**: Du darfst weniger Schaden machen als den vollen Wert, wichtig für die saubere Bergung. |
| **Ballistische Waffen** (Autokanonen, MG) | Fester Schaden in eine Zone, wenig Hitze, verbrauchen Munition |
| **Raketen** (KSR, LSR) | Mehrere Raketen in Gruppen, jede Gruppe trifft eine eigene Zone. Es treffen 40 % der Raketen plus 10 % je Punkt, den der Würfel über der Schwelle liegt (ersetzt die Clustertabelle). Verbrauchen Munition. |

**Waffenwerte (Brettspiel, Reichweiten in Feldern):**

| Waffe | Schaden | Hitze | kurz / mittel / weit | Minimum | Munition pro Tonne |
|---|---|---|---|---|---|
| Kleiner Laser (KL) | 3 | 1 | 1 / 2 / 3 | – | – |
| Mittelschwerer Laser (ML) | 5 | 3 | 3 / 6 / 9 | – | – |
| PPK | 10 | 10 | 6 / 12 / 18 | 3 | – |
| AK/20 | 20 | 7 | 3 / 6 / 9 | – | 5 Schuss |
| Maschinengewehr (MG) | 2 | 0 | 1 / 2 / 3 | – | 200 Schuss |
| KSR-2 | 2 × 2 | 2 | 3 / 6 / 9 | – | 50 Schuss |
| KSR-6 | 6 × 2 | 4 | 3 / 6 / 9 | – | 15 Schuss |
| LSR-20 | 20 × 1 in 5er-Gruppen | 6 | 7 / 14 / 21 | 6 | 6 Schuss |

**Waffenkarten sind Zonen.** Jede Zone mit Waffen ergibt eine Karte, zum Beispiel „Waffen Rechter Torso“ mit ML, KL, MG und KSR-6. Ein Schießen-Würfel feuert alle Waffen der Zone, deren Schwelle er erreicht, wie eine Waffengruppe im Brettspiel. Du kannst auch nur eine davon abfeuern, um Hitze zu sparen. Wird eine Waffe zerstört, verschwindet sie von der Karte. Ist keine mehr übrig, wird die Karte zur Wrackkarte.

**Weitere Ausrüstungskarten:**

| Karte | Würfelplatz | Effekt | Kosten |
|---|---|---|---|
| Kühlkörper-Notbetrieb | Technik ≥ 1 | Hitze sinkt um den Würfelwert | – |
| Faustschlag | Steuern, Zielwert Pilot 5 + Bewegung | Gewicht ÷ 10 Schaden in eine zufällige obere Zone, nur auf 1 Feld. Halbiert bei Treffer an Ober- oder Unterarm | – |
| Tritt | Steuern, Zielwert Pilot 5 − 2 + Bewegung | Gewicht ÷ 5 Schaden in ein Bein, der Gegner muss eine Sturzprobe bestehen, nur auf 1 Feld | – |
| Sprengladung (zu Fuß) | Technik ≥ 8 | 15 Schaden an einem Bein | wird verbraucht |

**Grundkarten** wiegen nichts und sind immer im Deck:

| Grundkarte | Würfelplatz | Effekt |
|---|---|---|
| Ausweichmanöver | Steuern ≥ 5 | Nur nach Laufen oder Springen: Zielwert des Gegners +1 |
| Zielen | Beliebiger Würfel | Einen *anderen* Würfel neu werfen |

**Gewichtsgrenze:** Die Karten eines Decks dürfen zusammen nicht mehr wiegen als die Tonnage der Plattform abzüglich der Panzerung. Mehr Waffen bedeuten also weniger Panzerung und umgekehrt. Die Aufteilung legst du in der Feldwerkstatt fest. Die Grenze verhindert außerdem, dass das Deck unkontrolliert aufbläht.

**Beschädigte Ausrüstung bleibt im Deck.** Wird eine Komponente durch einen kritischen Treffer zerstört, bleibt ihre Karte als *Wrackkarte* im Deck. Wenn du sie ziehst, belegt sie einen Platz auf der Hand und kann nicht gespielt werden. Ein angeschossener Mech wird also spürbar schwerfälliger, bis er repariert ist.

### 6.4 Hexkarte und Bewegung

Gekämpft wird auf einer **Hexkarte mit 15 × 17 Feldern** (Spaltenversatz, flache Oberkante). Du startest unten in der Mitte mit Blick nach Norden, der Gegner oben mit Blick nach Süden: 16 Felder Abstand. Jede Karte wird zufällig erzeugt. Die Oberfläche hat zwei Reiter: **KARTE** (Bewegung, Ausrichtung, Torso) und **KAMPF** (Würfel, Karten, Protokoll).

**Gelände** (Werte aus der Regelvorlage):

| Gelände | Betreten | Sichtlinie | Sonstiges |
|---|---|---|---|
| Offen | 1 MP | frei | – |
| Leichter Wald | 2 MP | +1 je Feld dazwischen, +1 wenn das Ziel darin steht | – |
| Schwerer Wald | 3 MP | +2 je Feld dazwischen, +2 wenn das Ziel darin steht | – |
| Wasser (Tiefe 1) | 2 MP | Ziel im Wasser hat Teildeckung | nicht beim Laufen; Pilotenprobe −1 beim Betreten; +2 Kühlung pro Zug |
| Höhenstufe | +1 MP je Stufe Unterschied | Hügel höher als beide Mechs blockiert | Teildeckung, wenn das Feld vor dem Ziel eine Stufe höher ist |

- **Sichtlinie:** blockiert durch einen Hügel, der höher ist als beide Mechs (Mech = Feldhöhe + 1), oder durch 3 oder mehr Waldpunkte dazwischen. Teildeckung gibt +1 auf den Zielwert, und Beintreffer gehen in die Deckung.
- **Ausrichtung:** Jeder Mech schaut in eine von 6 Richtungen. Eine Drehung um eine Hexseite kostet 1 MP. Gehen darf rückwärts, Laufen nicht.
- **Springen:** bis zur Sprungweite in Feldern, Ausrichtung frei wählbar, Hitze 1 je Feld (mindestens 3).
- **Aufstehen** kostet 2 MP.

| Bewegung | Eigener Schuss | Gegner auf dich | Hitze |
|---|---|---|---|
| Stehen | +0 | +0 | 0 |
| Gehen | +1 | nach gezogenen Feldern (siehe 6.3) | +1 |
| Laufen | +2 | nach gezogenen Feldern | +2 |
| Springen | +3 | nach Feldern +1 | 1 je Feld, mindestens 3 |

- **Ablauf:** Der Gegner verliert die Initiative. Er bewegt sich zuerst. Du siehst seine Absicht live: welche Waffen, aus welcher Richtung, mit welcher Chance. Dann wählst du Bewegungsart, Zielfeld und Blickrichtung; die Vorschau zeigt Hitze, Bewegungsmodifikator, Distanz, Sichtlinie und aus welcher Richtung ihr euch trefft. Nach dem ersten Angriff ist keine Bewegung mehr möglich.
- Für den Modifikator zählen die tatsächlich betretenen Felder.
- **Feuerbögen:** Torsowaffen und Kopf schießen in den vorderen Bogen (120°). Armwaffen decken zusätzlich die eigene Seite ab. Heckwaffen schießen nach hinten.
- **Torsodrehung** ist eine kostenlose Aktion vor dem ersten Angriff: eine Hexseite nach links oder rechts. Sie dreht den Feuerbogen der Torso- und Armwaffen mit, die Beine (Tritt) bleiben in Laufrichtung.
- **Trefferseite:** Aus welcher Richtung ein Angriff kommt, hängt von der Lage des Angreifers zur Torso-Ausrichtung des Ziels ab: vorn, links, rechts oder hinten. Treffer von hinten gehen auf die **Heckpanzerung** der Torsozonen. Eine Flanke oder der Rücken des Gegners lohnt sich also.
- Hitze (je 5 Punkte −1), Beinschäden und Hüfttreffer senken die Bewegung.

### 6.5 Aufbau eines Mechs

Wie im Brettspiel besteht ein Mech aus **8 Zonen**:

```
                  [ Kopf ]
 [ linker Arm ][ linker  ][ mittlerer ][ rechter ][ rechter Arm ]
               [  Torso  ][   Torso   ][  Torso  ]
                    [ linkes Bein ]  [ rechtes Bein ]
```

- Jede Zone hat außen **Panzerung** und innen **interne Struktur**.
- Die Struktur hängt nur von der Tonnage ab. Die Werte sind die aus dem Brettspiel.
- Die Panzerung verteilst du in der Feldwerkstatt selbst. Sie kostet Tonnage.
- Jede Zone hat **Kritplätze**: 6 im Kopf und in den Beinen, 12 in Armen und Torsozonen. Darin sitzen die Komponenten. Große Komponenten belegen mehrere Plätze, zum Beispiel der Reaktor 6 und das Gyroskop 4.

**Beispiel: Datenblatt einer Wespe (leichter Mech, 20 t, vereinfacht)**

| Zone | Panzerung | Struktur | Komponenten |
|---|---|---|---|
| Kopf | 6 | 3 | Cockpit, Sensoren, Lebenserhaltung |
| Mittlerer Torso | 8 | 6 | Reaktor, Gyroskop, Sprungdüse |
| Linker Torso | 6 | 5 | KSR-2, KSR-Munition, Wärmetauscher |
| Rechter Torso | 6 | 5 | Wärmetauscher |
| Linker Arm | 4 | 3 | Schulter, Oberarm, Unterarm, Hand |
| Rechter Arm | 4 | 3 | Schulter, Oberarm, Unterarm, Mittelschwerer Laser |
| Linkes Bein | 6 | 4 | Hüfte, Oberschenkel, Unterschenkel, Fuß, Sprungdüse |
| Rechtes Bein | 6 | 4 | Hüfte, Oberschenkel, Unterschenkel, Fuß, Sprungdüse |

**Kühlung:** Jeder Reaktor kühlt **10 pro Zug**, jeder zusätzlich verbaute Wärmetauscher **+1**. Nur Zusatz-Wärmetauscher belegen Kritplätze und können kritisch getroffen werden. Die Wespe hat keine, also Kühlung 10. Wie im Brettspiel spielt Hitze für leichte Mechs mit wenigen Waffen kaum eine Rolle. Druck entsteht bei hitzeintensiven Waffen wie der PPK oder nach Reaktorschäden (+5 Hitze pro Zug und Treffer).

### 6.6 Hitze

Waffen, Bewegung und Reaktorschäden erzeugen Hitze. Am Ende jedes Zuges sinkt sie um den Kühlungswert. Die Schwellen folgen der Hitzeskala des Brettspiels:

| Hitze | Folge |
|---|---|
| je 5 Punkte | −1 Bewegung (Gehen; Laufen entsprechend) |
| 8 oder mehr | Zielwert deiner Schüsse +1 (ab 13: +2, ab 17: +3, ab 24: +4) |
| 14 oder mehr | Abschaltprobe: Pflichtplatz Technik, Zielwert 4 → W10 ≥ 2 (ab 18: ≥ 4, ab 22: ≥ 7, ab 26: ≥ 9) |
| 19 oder mehr | Munitionsprobe: Pflichtplatz beliebiger Würfel ≥ 2 (ab 23: ≥ 4, ab 28: ≥ 7) |
| 30 | Der Mech schaltet automatisch ab |

Hohe Hitze ist ein bewusstes Werkzeug: Du kannst jetzt alles abfeuern und dafür im nächsten Zug leiden.

### 6.7 Treffer und Schadensverlauf

**Getroffen wird über den Zielwert** (siehe 6.3). Dein Schießen-Würfel ist der Trefferwurf, du kennst ihn also vorher. Gegner würfeln mit denselben Zielwerten; ihre Trefferchance steht in der angekündigten Absicht und ändert sich live, wenn du dich bewegst. Zufällig ist außerdem, *wo* der Treffer landet. Die Verteilung entspricht der Trefferzonentabelle des Brettspiels (2W6). Die Tabelle hängt von der Trefferseite ab (vorn, links, rechts, hinten); von der Seite trifft man vor allem den zugewandten Torso, Arm und Bein, von hinten die Heckpanzerung. Verteilung von vorn:

| Zone | Wahrscheinlichkeit |
|---|---|
| Mittlerer Torso | 19 % |
| Linker oder rechter Torso | je 14 % |
| Linker oder rechter Arm | je 14 % |
| Linkes oder rechtes Bein | je 11 % |
| Kopf | 3 % |

**Gezielte Schüsse:** Die Zone wählst du selbst, wenn
- der Würfel auf der Waffe eine **10** zeigt,
- der Gegner **bewegungsunfähig oder abgeschaltet** ist,
- oder eine Karte es erlaubt, etwa ein erbeuteter Zielcomputer.

**Angriffe des Gegners:** Die Absicht zeigt Waffe, Schaden, Trefferseite und Chance. Die Zone wird erst beim Treffer ausgewürfelt. Mit Stellung und Torsodrehung bestimmst du, welche Seite du ihm zeigst.

**Schadensverlauf:**

1. Schaden geht zuerst auf die Panzerung, dann auf die Struktur der Zone.
2. Fällt die Struktur auf 0, ist die Zone **zerstört**. Alle Komponenten darin sind verloren.
3. Überschüssiger Schaden wandert nach innen: von Arm oder Bein in den Seitentorso, vom Seitentorso in den mittleren Torso.
4. Wird ein Seitentorso zerstört, fällt der Arm auf dieser Seite mit ab.

**Der Mech ist zerstört**, wenn der mittlere Torso oder der Kopf zerstört wird oder der Reaktor drei kritische Treffer abbekommt.

**Sturz:** Eine Sturzprobe (Steuern, Zielwert Pilot 5 plus Schäden an Gyroskop, Hüfte und Beinen) wird fällig bei 20 oder mehr Schaden in einem Zug (+1), bei Treffern an Gyroskop, Hüfte oder Beinaktuatoren, nach einem Tritt, nach einem verfehlten eigenen Tritt, beim Laufen mit beschädigter Hüfte oder beschädigtem Gyroskop, beim Springen mit Schäden an Beinen oder Gyroskop und beim Abschalten des Reaktors (+3). Ein **zerstörtes Bein oder Gyroskop** bedeutet einen automatischen Sturz. Bei einem Sturz gilt:
- Der Mech nimmt Schaden in einer zufälligen Zone, und der Pilot erleidet 1 Verletzung.
- Ein liegender Mech kann sich nicht bewegen. Seine Schüsse bekommen Zielwert +2. Angreifer auf 1 Feld bekommen −2, weiter entfernte +1.
- Zum Aufstehen braucht er im nächsten Zug einen Steuern-Pflichtplatz (Pilotenprobe).

### 6.8 Kritische Treffer und Komponenten

Sobald Schaden die **Struktur** einer Zone erreicht, kann ein kritischer Treffer entstehen. Die Wahrscheinlichkeiten stammen aus dem Brettspiel:

| Ergebnis | Wahrscheinlichkeit |
|---|---|
| Kein kritischer Treffer | 58 % |
| 1 kritischer Treffer | 25 % |
| 2 kritische Treffer | 14 % |
| 3 kritische Treffer, bei Arm, Bein oder Kopf wird die Gliedmaße abgerissen | 3 % |

Ein kritischer Treffer trifft einen zufälligen belegten Kritplatz der Zone. Große Komponenten werden also häufiger getroffen.

| Komponente | Zone | Wirkung eines kritischen Treffers |
|---|---|---|
| **Cockpit** | Kopf | Der Pilot stirbt, der Run endet |
| **Sensoren** | Kopf | 1. Treffer: Zielwert +2. 2. Treffer: keine Fernkampfwaffen mehr |
| **Lebenserhaltung** | Kopf | Ab Hitze 15 erleidet der Pilot jeden Zug 1 Verletzung |
| **Reaktor** | Mittlerer Torso | Pro Treffer +5 Hitze in jedem Zug. 3. Treffer: Mech zerstört |
| **Gyroskop** | Mittlerer Torso | 1. Treffer: Pilotenproben +3 und Sturzprobe. 2. Treffer: Der Mech fällt und kann nicht mehr aufstehen |
| **Schulter** | Arm | Waffen in diesem Arm: Zielwert +4 (ersetzt die übrigen Armaktuatoren). Kein Faustschlag mit diesem Arm |
| **Ober- oder Unterarm** | Arm | Waffen in diesem Arm: Zielwert +1. Faustschlag macht nur halben Schaden |
| **Hand** | Arm | Faustschlag −2 |
| **Hüfte** | Bein | Bewegung halbiert (beide Hüften: bewegungsunfähig), Pilotenproben +2 (übrige Treffer am Bein zählen dann nicht mehr), kein Tritt, Sturzprobe |
| **Ober-, Unterschenkel oder Fuß** | Bein | −1 Bewegung, Pilotenproben +1, Sturzprobe. Tritt mit diesem Bein: Schenkel +2 und halber Schaden, Fuß +1 |
| **Wärmetauscher** | beliebig | Kühlung sinkt |
| **Sprungdüse** | Beine oder Torso | Sprungweite −1. Sind alle zerstört, ist kein Springen mehr möglich |
| **Munition** | beliebig | Explosion: Schaden = verbleibende Schuss × Schaden pro Schuss (z. B. AK/20: 20 je Schuss), direkt auf die Struktur der Zone. Der Pilot erleidet 2 Verletzungen |
| **Waffe** | beliebig | Die Waffe fällt aus der Zonenkarte; ohne Waffen wird die Karte zur Wrackkarte |

Zusätzlich gilt wie im Brettspiel: **Jeder Treffer am Kopf verursacht 1 Verletzung beim Piloten.**

### 6.9 Fahrzeuge und Kampf zu Fuß

- **Fahrzeuge** haben 5 Zonen: Front, links, rechts, Heck und Turm. Sie kennen keine Hitze. Statt Komponenten gibt es **Antriebsschäden**: Antrieb beschädigt (Bewegung halbiert), Antrieb zerstört (bewegungsunfähig), Besatzung betäubt (einen Zug aussetzen) oder Turm blockiert (nur Waffen in der Front).
> **Umgesetzt in 1.3.0** (Panzer, Regeln nach MegaMek/Total Warfare, auf W20 umgerechnet):
> - Zonen Vorn, Linke Seite, Rechte Seite, Heck und Turm (nicht jedes Fahrzeug hat einen). Struktur je Zone = Tonnage ÷ 10, aufgerundet. Ist eine Zone außer dem Turm zerstört, ist das Fahrzeug zerstört.
> - Antrieb Kette, Räder oder Luftkissen. Marsch = Gehen, Vollgas = 1,5 × Marsch. Höchstens 1 Höhenstufe je Feld, Berge lassen sich also hinauffahren. Räder: kein Wald, kein Wasser. Kette: kein Wasser. Luftkissen: kein Wald, fährt über Wasser.
> - Keine Hitze, keine Pilotenproben, kein Nahkampf. Sichthöhe 0 (ein Mech ist 1 Stufe hoch).
> - Eigene Trefferzonentabelle je Seite. Manche Ergebnisse lösen einen Antriebswurf aus (Bewegung −1, halbiert oder bewegungsunfähig) oder eine Krit-Chance (Besatzung betäubt, Turm blockiert, Waffe klemmt, Sensoren, Kommandant, Motor, Munition).
> - Mechs gegen Fahrzeuge: Nahkampfschaden × 2. Faustschlag nur, wenn das Fahrzeug eine Stufe höher steht, sonst Tritt. Stoßen geht nicht.
> - Bergung aus Fahrzeugen: Waffen, Munition und Panzerungsschrott, kein Chassis.
> - Infanterie, Battle Armor, Luft- und Raumjäger sowie VTOL gibt es in MegaMek ebenfalls. Sie sind Kandidaten für spätere Versionen.

- **Zu Fuß** gibt es keine Zonen. Jeder Treffer verursacht eine Verletzung, ab 10 Schaden zwei. Dafür bist du ein kleines Ziel: Deckung und Infanterie-Zuschläge erhöhen den Zielwert des Gegners deutlich.

### 6.10 Der Pilot

- Der Pilot hält **6 Verletzungen** aus. Mit der 6. stirbt er, und der Run endet.
- Jede Verletzung senkt einen zufälligen Würfel des Pools um −1, bis sie geheilt ist.
- Ab der 3. Verletzung folgt nach jeder weiteren eine **Bewusstseinsprobe**.
- Verletzungen entstehen durch Kopftreffer, Stürze, Munitionsexplosionen, Hitze bei beschädigter Lebenserhaltung, den Schleudersitz, Ereignisse und Hunger.
- **Schaden und Verletzungen bleiben den ganzen Run über bestehen.** In der Feldwerkstatt reparierst du Panzerung, Struktur und Komponenten einzeln, jeweils gegen Ersatzteile.

### 6.11 Gegner

- Gegner nutzen **dasselbe Zonenmodell** wie du. Gegnerische Mechs haben Datenblätter, Fahrzeuge und Infanterie die vereinfachten Regeln aus 6.9.
- Jeder Gegner zeigt seine **Absicht** für den nächsten Zug an, einschließlich Trefferseite und Trefferchance, zum Beispiel „PPK: 10 → von vorn (40 %)“. Seine Bewegung siehst du auf der Karte. Die Chance wird live neu berechnet, wenn du dich bewegst. Schäden an Sensoren (+2) und Armaktuatoren (Schulter +4, sonst +1) erhöhen den Zielwert des Gegners.
- Die Gegner-KI bewertet jedes erreichbare Feld mit jeder Ausrichtung: erwarteter eigener Schaden minus erwarteter Schaden durch dich (Treffer in Flanke und Rücken zählen stärker), Hitze und Sturzrisiko. Ihre Torsodrehung wählt sie erst beim Schießen.
- **Gegnertypen:** Infanterie, Fahrzeuge und Mechs. Artillerie und Luftschläge kommen als Ereignisse im Kampf vor.
- Jedes Haus kämpft mit einem eigenen **Stil**:

| Gegner | Kampfstil |
|---|---|
| **Davion** | Verbundene Waffen: Mechs mit Fahrzeugunterstützung und Artillerie |
| **Steiner** | Schwere und überschwere Mechs, viel Panzerung, langsam. Lange Kämpfe, die die Munition aufbrauchen. |
| **Kurita** | Elitepiloten. Sie bieten ein **Ehrenduell** an: Nimmst du an, gibt es mehr Bergung. Lehnst du ab, greifen alle Gegner gleichzeitig an. |
| **Liao** | Hinterhalte und elektronische Kriegsführung: Störsender verschlechtern deine Würfel und verbergen gegnerische Absichten. |
| **Marik** | Zersplitterte Milizen: viele schwache Gegner, unberechenbar, Absichten wechseln mitten im Zug. |
| **Piraten** | Zahlreich und leicht. Fliehen bei Verlusten und stehlen Vorräte. |

### 6.12 Saubere Bergung

Geborgen wird, was vom Gegner übrig ist:

- Jede **intakte Komponente** kann als Ausrüstung geborgen werden.
- Beschädigte Komponenten und zerstörte Zonen bringen nur **Ersatzteile**.
- Den **ganzen Mech** bekommst du nur, wenn der mittlere Torso und der Reaktor intakt sind. Ein zerstörter Kopf lässt sich ersetzen.

Daraus ergeben sich die „sauberen“ Siege:

- **Kopftreffer:** gezielt mit einer gewürfelten 10. Das Cockpit fällt, der Rest bleibt fast unversehrt.
- **Beine zerstören:** Ein bewegungsunfähiger Mech kapituliert oder sein Pilot steigt aus.
- **Gyroskop zerstören:** Der Mech liegt fest und kann danach gezielt ausgeschaltet werden.

Mit drosselbaren Energiewaffen vermeidest du unnötige Zerstörung. Eine gegnerische Munitionsexplosion vernichtet dagegen den Großteil der Beute.

### 6.13 Rückzug

Du kannst aus jedem Kampf fliehen. Die Bergung aus diesem Kampf ist verloren. Manchmal ist Überleben wichtiger als Beute.

- **Prototyp:** Stehst du zu Beginn deiner Bewegung in der untersten Kartenreihe und kannst dich bewegen, kannst du die Karte verlassen. Ein schneller Mech erreicht den Rand eher als ein langsamer.
- Später kostet die Flucht zusätzlich Vorräte.

### 6.14 Mech-Auswahl im Prototyp

Im Scharmützel stellt jedes Team bis zu 4 Mechs aus der Liste auf. Die Werte folgen den Datenblättern von 3025, einschließlich Heckpanzerung der drei Torsozonen. **Mit jeder neuen Version kommen 4 Mechvarianten dazu**, bis keine mehr übrig sind. Nur Innere-Sphäre-Technik bis 3025; Clan-Technik und spätere Technik der Inneren Sphäre sind als Erweiterungen geplant (siehe 12).

| Mech | seit | Klasse | Tonnen | Bewegung | Bewaffnung | Kühlung |
|---|---|---|---|---|---|---|
| Heuschrecke LCT-1V | bis 0.5 | leicht | 20 | 8/12/– | ML, 2× MG | 10 |
| Stinger STG-3R | 0.7 | leicht | 20 | 6/9/6 | ML, 2× MG | 10 |
| Wespe WSP-1A | bis 0.5 | leicht | 20 | 6/9/6 | ML, KSR-2 | 10 |
| Commando COM-2D | 0.7 | leicht | 25 | 6/9/– | ML, KSR-4, KSR-6 | 10 |
| UrbanMech UM-R60 | 0.7 | leicht | 30 | 2/3/2 | AK/10, KL | 11 |
| Jenner JR7-D | 0.6 | leicht | 35 | 7/11/5 | 4× ML, KSR-4 | 10 |
| Panther PNT-9R | 0.8 | leicht | 35 | 4/6/4 | PPK, KSR-4 | 13 |
| Phoenix Hawk PXH-1 | 0.7 | mittel | 45 | 6/9/6 | GL, 2× ML, 2× MG | 10 |
| Centurion CN9-A | 0.8 | mittel | 50 | 4/6/– | AK/10, LSR-10, ML, ML im Heck | 10 |
| Hunchback HBK-4G | bis 0.5 | mittel | 50 | 4/6/– | AK/20, 2× ML, KL | 13 |
| Griffin GRF-1N | 0.6 | mittel | 55 | 5/8/5 | PPK, LSR-10 | 12 |
| Rifleman RFL-3N | 0.8 | schwer | 60 | 4/6/– | 2× GL, 2× AK/5, 2× ML | 10 |
| Catapult CPLT-C1 | 0.6 | schwer | 65 | 4/6/4 | 2× LSR-15, 4× ML | 15 |
| Warhammer WHM-6R | bis 0.5 | schwer | 70 | 4/6/– | 2× PPK, 2× ML, 2× KL, 2× MG, KSR-6 | 18 |
| Marauder MAD-3R | 0.6 | schwer | 75 | 4/6/– | 2× PPK, 2× ML, AK/5 | 16 |
| Spider SDR-5V | 0.9 | leicht | 30 | 8/12/8 | 2× ML | 10 |
| Wolverine WVR-6R | 0.9 | mittel | 55 | 5/8/5 | AK/5, KSR-6, ML | 12 |
| Thunderbolt TDR-5S | 0.9 | schwer | 65 | 4/6/– | GL, LSR-15, 3× ML, KSR-2, 2× MG | 15 |
| Awesome AWS-8Q | 0.8 | überschwer | 80 | 3/5/– | 3× PPK, KL | 28 |
| BattleMaster BLR-1G | 0.9 | überschwer | 85 | 4/6/– | PPK, 6× ML (2 im Heck), KSR-6, 2× MG | 18 |
| Atlas AS7-D | bis 0.5 | überschwer | 100 | 3/5/– | AK/20, LSR-20, KSR-6, 2× ML, 2× ML im Heck | 20 |
| Valkyrie VLK-QA | 0.10 | leicht | 30 | 5/8/5 | LSR-10, ML | 11 |
| Enforcer ENF-4R | 0.10 | mittel | 50 | 4/6/4 | AK/10, GL, KL | 12 |
| Dragon DRG-1N | 0.10 | schwer | 60 | 5/8/– | AK/5, LSR-10, ML, ML im Heck | 10 |
| Archer ARC-2R | 0.10 | schwer | 70 | 4/6/– | 2 × LSR-20, 2 × ML, 2 × ML im Heck | 10 |
| Cicada CDA-2A | 0.11 | mittel | 40 | 8/12/– | 2 × ML, KL | 10 |
| Shadow Hawk SHD-2H | 0.11 | mittel | 55 | 5/8/3 | AK/5, LSR-5, KSR-2, ML | 12 |
| Crusader CRD-3R | 0.11 | schwer | 65 | 4/6/– | 2 × LSR-15, 2 × KSR-6, 2 × ML, 2 × MG | 10 |
| Victor VTR-9B | 0.11 | überschwer | 80 | 4/6/4 | AK/20, KSR-4, 2 × ML | 15 |
| Clint CLNT-2-3T | 1.0 | mittel | 40 | 6/9/6 | AK/5, 2 × ML | 10 |
| Trebuchet TBT-5N | 1.0 | mittel | 50 | 5/8/– | 2 × LSR-15, 3 × ML | 10 |
| Zeus ZEU-6S | 1.0 | überschwer | 80 | 4/6/– | AK/5, GL, LSR-15, ML, ML im Heck | 17 |
| King Crab KGC-0000 | 1.0 | überschwer | 100 | 3/5/– | 2 × AK/20, GL, LSR-15 | 15 |
| Javelin JVN-10N | 1.1 | leicht | 30 | 6/9/6 | 2 × KSR-6 | 10 |
| Assassin ASN-21 | 1.1 | mittel | 40 | 7/11/7 | LSR-5, KSR-2, ML | 10 |
| Quickdraw QKD-4G | 1.1 | schwer | 60 | 5/8/5 | LSR-10, KSR-4, 2 × ML, 2 × ML im Heck | 13 |
| Stalker STK-3F | 1.1 | überschwer | 85 | 3/5/– | 2 × GL, 2 × LSR-10, 2 × KSR-6, 4 × ML | 20 |
| Ostscout OTT-7J | 1.2 | leicht | 35 | 8/12/8 | ML | 10 |
| Vindicator VND-1R | 1.2 | mittel | 45 | 4/6/4 | PPK, LSR-5, ML, KL | 16 |
| Grasshopper GHR-5H | 1.2 | schwer | 70 | 4/6/4 | GL, LSR-5, 4 × ML | 22 |
| Banshee BNC-3E | 1.2 | überschwer | 95 | 4/6/– | AK/5, PPK, KL | 16 |
| Whitworth WTH-1 | 1.3 | mittel | 40 | 4/6/4 | 2 × LSR-10, 3 × ML | 10 |
| Blackjack BJ-1 | 1.3 | mittel | 45 | 4/6/4 | 2 × AK/2, 4 × ML | 11 |
| JagerMech JM6-S | 1.3 | schwer | 65 | 4/6/– | 2 × AK/5, 2 × AK/2, 2 × ML | 10 |
| Orion ON1-K | 1.3 | schwer | 75 | 4/6/– | AK/10, LSR-15, KSR-4, 2 × ML | 10 |
| Kintaro KTO-18 | 1.4 | mittel | 55 | 5/8/– | LSR-5, 3 × KSR-6, 2 × ML | 10 |
| Dervish DV-6M | 1.4 | mittel | 55 | 5/8/5 | 2 × LSR-10, 2 × KSR-2, 2 × ML | 10 |
| Ostroc OSR-2C | 1.4 | schwer | 60 | 5/8/– | 2 × GL, KSR-4, 2 × ML | 15 |
| Charger CGR-1A1 | 1.4 | überschwer | 80 | 5/8/– | 5 × KL | 10 |

Der Prototyp hat 49 Mechs.

**Fahrzeuge (seit 1.3.0)**, ebenfalls aus den MegaMek-Daten (TRO 3039, Stand 3025). Sie sind im Scharmützel wählbar und begleiten in der Karriere die Gegner:

| Name | Antrieb | Tonnen | Bewegung (Fahren/Vollgas) | Bewaffnung | Panzerung vorn/seiten/hinten/Turm |
|---|---|---|---|---|---|
| Scorpion Leichter Panzer | Ketten | 25 | 4/6 | MG, AK/5 | 16/11/10/16 |
| Galleon Leichter Panzer | Ketten | 30 | 6/9 | 2× KL, ML | 11/10/11/14 |
| Striker Leichter Panzer | Räder | 35 | 5/8 | LSR-10, KSR-6 | 24/20/18/22 |
| Pegasus Schwebepanzer | Schweber | 35 | 8/12 | ML, 2× KSR-6 | 26/19/19/21 |
| Saladin Schwebepanzer | Schweber | 35 | 8/12 | AK/20 | 17/5/5/– |
| Vedette Mittelschwerer Panzer | Ketten | 50 | 5/8 | MG, AK/5 | 20/18/20/20 |
| Bulldog Mittelschwerer Panzer | Ketten | 60 | 4/6 | MG, 2× KSR-4, GL | 24/20/20/20 |
| Manticore Schwerer Panzer | Ketten | 60 | 4/6 | ML, LSR-10, KSR-6, PPK | 42/33/26/42 |
| Demolisher Schwerer Panzer | Ketten | 80 | 3/5 | 2× AK/20 | 40/30/20/40 |

Alle Datenblätter stammen exakt aus den MegaMek-Dateien hinter Flechs Sheets (sheets.flechs.net, Quelle TRO 3039 mit den Werten von 3025): Panzerung je Zone, Ausrüstung je Zone und Lage der Wärmetauscher. Wärmetauscher im Reaktor sind sicher, alle anderen können durch Krits ausfallen.


---

## 7. Aufbau eines Runs

- Ein Run besteht aus **3 Etappen von je etwa 20 Minuten**. Jede Etappe spielt in einer Region mit eigenen Umweltbedingungen.
- Jede Etappe hat eine **Karte mit Abzweigungen** aus etwa 6 bis 8 Stationen. Am Ende wartet ein **Boss**, zum Beispiel ein Lanzenführer oder ein Ass-Pilot.

### 7.1 Stationen

| Station | Inhalt |
|---|---|
| **Kampf** | Normaler Gegner |
| **Elite-Kampf** | Härter, dafür bessere Bergung |
| **Boss** | Ein Gegenstand ist garantiert, oft ein seltener (LosTech) |
| **Bergungsfeld** | Ein altes Schlachtfeld durchsuchen. Kostet Vorräte, die Funde sind Glückssache, und es kann ein Hinterhalt warten. |
| **Schwarzmarkt** | Munition, Teile und Ausrüstung kaufen, Bergungsgut verkaufen |
| **Feldwerkstatt** | Panzerung, Struktur und Komponenten reparieren, Panzerung umverteilen, Deck umbauen, Karten entfernen, Wracks instand setzen |
| **Feldlager** | Entweder den Piloten heilen oder trainieren (bis zum Ende des Runs +2 auf eine Würfelseite) |
| **Ereignis** | Eine Textsituation mit riskanten Entscheidungen |
| **Aufklärung** | Deckt Stationen auf der Karte und gegnerische Absichten auf, so dass du Kämpfen ausweichen kannst |
| **Abtransport** | Bergungsgut zum Landungsschiff schicken (siehe 7.4) |

### 7.2 Umweltbedingungen

| Welt | Effekt |
|---|---|
| **Wüste** | Kühlung −2 pro Zug, Vorräte werden schneller verbraucht |
| **Eis** | Kühlung +2 pro Zug, jede Station kostet zusätzlich 1 Vorrat |
| **Dschungel oder Sumpf** | Die Stufe Weit entfällt, Steuern-Würfel zählen −2 |
| **Vulkan** | Zufällige Hitzeschübe, aber reiche Bergungsfelder |
| **Ruinen des Sternenbunds** | Mehr LosTech, aber auch automatische Verteidigungssysteme |

> **Umgesetzt in 1.0.0** (Gefechtskarte, Karriere ab Reihe 2 zufällig, im Scharmützel wählbar): Wüste (+2 Hitze je Runde, wenig Wald, kein Wasser), Eiswüste (2 Kühlung mehr, Laufen verlangt eine Pilotenprobe „Glatteis“), Starkregen (Fernkampf +2, mehr Wald), Sumpf (+1 BP je Feld, viel Wasser), Nacht (Fernkampf +2, auf mittlere und weite Reichweite noch einmal +2), Sturm (Raketen +2, kein Springen), Vulkangebiet (+4 Hitze je Runde, kein Wasser). Der Boss kämpft ohne Umgebung.

> **Seit 1.3.0: Gebirge und Krater.** Im Gebirge stehen mehr Hügel, einzelne Berge bis Stufe 3, dazu wenig Wald und Wasser. Auf jeder Karte können Krater liegen, Stufe −1 bis −2. Für sie gilt dieselbe Logik wie für Hügel: Höhenunterschied kostet Bewegung, eine tiefere Einheit hat Deckung oder keine Sicht. Fahrzeuge kommen nur Stufe für Stufe voran.
>
> **Seit 1.0.1** steht das Symbol der Umgebung oben links auf der Gefechtskarte (antippen erklärt die Wirkung). Ein leichtes Wetterbild liegt über der Karte: Regen, Sturm, Schnee, Sand, Glut, Nebel oder Nacht. In Kontraktbeschreibungen steht das Symbol vor der Umgebung.

### 7.3 Ressourcen während eines Runs

| Ressource | Wofür | Wenn sie ausgeht |
|---|---|---|
| **C-Bills** | Kaufen, Reparieren, Bestechen | Kein Handel mehr möglich |
| **Munition** | Ballistische Waffen und Raketenwerfer | Diese Karten sind nutzlos |
| **Ersatzteile** | Reparaturen, Umbauten, Wracks instand setzen | Schäden bleiben bestehen |
| **Vorräte** | Jede Station kostet 1 Vorrat | Pro Station 1 Verletzung |
| **Pilotengesundheit** | 6 Verletzungen | Der Run endet |

### 7.4 Abtransport: Beute sichern

An einer Abtransport-Station schickst du Bergungsgut zum Schiff. Was dort ankommt, ist **sicher, auch wenn der Run scheitert**. Dafür fehlt es dir für den Rest des Runs. Das Ergebnis ist eine ständige Abwägung: Baust du den erbeuteten Laser jetzt ein, oder sicherst du ihn für die Zukunft?

### 7.5 Ende des Runs

- **Erfolg:** Du erhältst die volle Erfolgsprämie und Bergung im Umfang deiner Bergungsrechte.
- **Scheitern:** Du behältst die abtransportierten Gegenstände und die volle Erfahrung. Dazu gibt es einen kleinen Teil der C-Bills.

---

## 8. Meta-Progression: das Landungsschiff

### 8.1 Pilotenakte (Erfahrung)

Erfahrung gibt es für jeden Kampf, auch in gescheiterten Runs. Du gibst sie hier aus:

- **Würfelseite verbessern**, zum Beispiel aus einer 1 eine 5 machen. Das ist billig und bringt die vielen kleinen Fortschritte nach jedem Run. Weil ein W10 zehn Seiten hat, hebt eine einzelne Verbesserung den Durchschnitt nur leicht an. Der Fortschritt kommt also in vielen kleinen Schritten.
- **Spezialseiten** freischalten, zum Beispiel *Kritischer Treffer* oder *Doppelt*.
- Einen **neuen Würfel** kaufen. Das ist teuer und ein großer Meilenstein.
- **Zähigkeit:** Die erste Verletzung pro Run wird ignoriert.
- **Neuwurf:** Einmal pro Kampf darfst du einen Würfel neu werfen.

### 8.2 Abteilungen des Schiffs

| Abteilung | Wirkung pro Ausbaustufe |
|---|---|
| **Hangar** | Mehr Lagerplätze für Plattformen und Gegenstände. Mechs können erst ab Stufe 2 gelagert werden. |
| **Werkstatt** | Wracks wiederherstellen, mehr Ersatzteile zum Start, billigere Feldreparaturen |
| **Krankenstation** | Bessere Heilung im Feldlager, schnellere Erholung nach einem Run |
| **Simulator** | Mehr Erfahrung pro Kampf, billigere Würfelverbesserungen |
| **Nachrichtenzentrale** | Mehr Vertragsangebote, größere Sichtweite auf der Etappenkarte |
| **Frachtraum** | Mehr Bergungsrechte, günstigerer Abtransport |
| **Quartiere** | Platz für mehr Crew |

### 8.3 Crew

Crewmitglieder heuerst du mit C-Bills an. Jedes Mitglied hat einen passiven Bonus, manche haben zusätzlich eine Fähigkeit, die einmal pro Run nutzbar ist.

| Crewmitglied | Bonus |
|---|---|
| Cheftechniker/in | Reparaturen in der Feldwerkstatt kosten 1 Ersatzteil weniger |
| Sanitäter/in | Das Feldlager heilt 1 Verletzung zusätzlich |
| Quartiermeister/in | Startvorräte +2 |
| Schmuggler/in | Rabatt auf dem Schwarzmarkt und Zugang zu LosTech-Angeboten |
| Verhandlungsführer/in | +1 Verhandlungspunkt |
| Aufklärer/in | Gegnerische Absichten sind zwei Züge im Voraus sichtbar |
| Artillerieoffizier/in | Einmal pro Etappe ein Artillerieschlag im Kampf |

### 8.4 Hangar und Bergungsgut

- Gegenstände, die du nach Hause bringst, kommen in den **Hangar**. Von dort kannst du sie zu Beginn eines Runs einbauen, solange der Platz reicht.
- Außerdem werden sie **dauerhaft in den Kartenpool aufgenommen** und können ab dann in Runs auftauchen.
- **Verlorene Mechs** werden zu Wracks. Die Werkstatt kann sie für C-Bills und Ersatzteile wiederherstellen. Ein Mech ist also nicht sofort für immer weg, aber der Verlust ist teuer.

### 8.5 Einheitsbewertung (Schwierigkeitsleiter)

- Die Einheit hat eine Bewertung von **F bis A**, an der Spitze steht **A\***.
- Ein erfüllter Vertrag schaltet die nächste Stufe frei.
- Jede Stufe macht das Spiel schwerer, etwa durch stärkere Gegner, weniger Versorgung oder neue Boss-Fähigkeiten. Dafür gibt es mehr Verhandlungspunkte und seltenere Verträge.
- **Langfristiges Ziel:** Bewertung A\* erreichen und den Kredit für das Schiff abbezahlen.

---

## 9. Beispielhafter Fortschritt über viele Runs

| Phase | Plattform beim Start | Typische Ziele |
|---|---|---|
| Runs 1–5 | Zu Fuß | Einen Panzer kapern, erste Würfelverbesserungen, Hangar Stufe 1 |
| Runs 5–15 | Leichtes Fahrzeug | Den ersten leichten Mech nach Hause bringen, die ersten Crewmitglieder |
| Runs 15–30 | Leichter oder mittelschwerer Mech | 3–4 Crewmitglieder, Bewertung C |
| Danach | Schwere Mechs | LosTech, Bewertung A, Kredit abbezahlt |

---

## 10. Beispielzug

**Ausgangslage:**

- Du steuerst einen **Warhammer** (Bewegung 4/6, Kühlung 18, Hitze 0). Seine beiden PPK sitzen in den Armen, also auf zwei Karten: „Waffen Linker Arm“ und „Waffen Rechter Arm“.
- Der Gegner, ein **Hunchback**, ist 6 Felder auf dich zugelaufen und steht 8 Felder entfernt, freie Sicht. Seine Absicht: **AK/20: 20 → von vorn (20 %)**. Die AK/20 reicht nur 9 Felder weit, auf 8 ist das weite Reichweite.
- Dein Wurf: Schießen **8**, Schießen **7**, Steuern **4**, Technik **3**.

**Drei Möglichkeiten:**

| Bewegung | Distanz | Zielwert deiner PPK | Schwelle | AK/20 auf dich |
|---|---|---|---|---|
| Stehen | 8 | 4 + mittel 2 + Ziel lief 6 Felder 2 = 8 | W10 ≥ 7 | 20 % |
| Gehen 4 | 12 | 4 + 2 + Gehen 1 + 2 = 9 | W10 ≥ 8 | außer Reichweite |
| Laufen 6 | 14 | 4 + weit 4 + Laufen 2 + 2 = 12 | W10 ≥ 10 | außer Reichweite |

1. **Stehen:** Beide Würfel (8 und 7) erreichen die 7. Beide PPK treffen: 20 Schaden in zwei Zonen. Dafür trifft dich die AK/20 mit 20 % für 20 Schaden, vielleicht ins Bein.
2. **Gehen auf 12:** Nur die 8 trifft, also eine PPK, 10 Schaden. Die AK/20 kann nicht feuern. Hitze +1.
3. **Laufen** lohnt nicht: Deine eigene Bewegung und die weite Reichweite machen fast jeden Schuss unmöglich.
4. **Hinter den Hügel:** Ein Feld hinter einer Höhenstufe 2 blockiert die Sicht. Weder du noch er können schießen, aber du kühlst ab und zwingst ihn, näher zu kommen.

**Ergebnis bei Stehen:** Die Hitze steigt auf 0 + 10 + 10 = 20. Steuern 4 und Technik 3 bleiben ungenutzt und kühlen je 1, dann kühlt der Reaktor 18 ab. Übrig bleibt 0. Mit zwei PPK ist der Warhammer genau an seiner Grenze: ein Zug mit Laufen und beiden PPK, und die Abschaltprobe droht.

Genau solche Abwägungen zwischen Position, Geschwindigkeit, Zielwert, Munition und Hitze soll jeder Zug bieten.

---

## 11. Schwierigkeit und Fairness

- **Erst würfeln, dann entscheiden.** Die Würfel fallen vor deiner Entscheidung, dein Schießen-Würfel ist zugleich der Trefferwurf. Danach ist nur noch zufällig, *welche Zone* getroffen wird und welche Komponente kritisch beschädigt wird, wie im Brettspiel.
- **Proben sind Pflichtplätze.** Ob du Abschalten oder Stürzen verhinderst, entscheidest du selbst mit deinen Würfeln.
- **Absichten sind sichtbar**, einschließlich Trefferzone und Trefferchance. Du kannst also planen statt zu raten.
- **Würfel lassen sich beeinflussen**, zum Beispiel durch Neuwurf, +1 oder Umdrehen. So gleichst du Pech aus.
- **Jeder Run zählt.** Erfahrung und abtransportierte Beute machen auch eine Niederlage zu einem Schritt nach vorn.

---

## 12. Offene Punkte und nächste Schritte

1. **Zahlen festlegen:** Größe des Start-Pools, Kosten der Würfelverbesserungen, Hitzeschwellen, Tonnagen.
2. **Gegner pro Kampf:** Ich schlage höchstens 3 gleichzeitig vor, damit die Übersicht erhalten bleibt.
3. **Verhältnis der Meta-Progression:** Wie viel davon soll reine Stärke sein, und wie viel neue Möglichkeiten?
4. **Fahrzeuge und Kampf zu Fuß:** Die Regeln in 6.9 sind nur ein Entwurf.
5. **Datenblätter:** Der Prototyp hat 21 Mechs (siehe 6.14), pro Version kommen 4 dazu, Daten jeweils aus Flechs Sheets.
6. **Sonderaktionen:** als Aktionskarten umgesetzt (v0.7.0, `KARRIERE.md` Abschnitt 8). Offen: ob das Scharmützel auch Karten bekommt.
7. **Rechte:** BattleTech und die Namen der Häuser und Mechs sind geschützte Marken. Für ein privates Projekt spielt das kaum eine Rolle. Bei einer Veröffentlichung müssten Namen und Setting ersetzt werden, und die Systeme sind so gebaut, dass das ohne Umbau möglich ist.
8. **Erweiterungen (Addons):** Clan-Technik sowie Technik der Inneren Sphäre nach 3025 (Doppelwärmetauscher, ER-Waffen, Ultra-AK usw.) kommen als eigene Erweiterungen, nicht ins Grundspiel.
9. **Karriere:** Akt 1 ist seit v0.7.0 spielbar (`KARRIERE.md`). Die Zahlen (Belohnungen, Preise, Gegnerstärke) sind erste Werte und werden nach Proberunden angepasst.
