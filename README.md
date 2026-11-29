# Cool Rope Mod for Mineclonia

**Interner Modname:** `cool_rope`  
**Namespace:** `cool_rope`  
**Ziel:** aktuelle stabile Luanti-Version + aktuelle Mineclonia-Version

## Installation

1. ZIP entpacken.
2. Den Ordner `cool_rope` in den Luanti-Modordner der Mineclonia-Welt kopieren.
3. In der Weltverwaltung den Mod aktivieren oder in `world.mt` `load_mod_cool_rope = true` setzen.
4. Welt neu starten.

Der Mod benötigt keine zusätzlichen Mod-Abhängigkeiten. Mineclonia-Endblöcke werden nur verwendet, wenn `mcl_end:purpur_block` registriert ist.

## Steuerung

- **Netzschuss:** Main Hand muss vollständig leer sein. Rechtsklick auf PC bzw. die von der Engine gemeldete `place`-Eingabe auf Touch-Geräten löst beim Übergang von nicht gedrückt zu gedrückt genau einen Schuss aus.
- **Halten:** Die Verbindung bleibt bestehen, solange `place` gedrückt bleibt.
- **Loslassen:** Verbindung wird getrennt; die aktuelle Geschwindigkeit bleibt erhalten.
- **Wand-/Deckenklettern:** `Aux1` halten und mit der normalen Bewegungssteuerung laufen. Springen stößt von der Fläche ab.
- **Testspinne:** `/cool_rope_test_spider` (Server-Privileg erforderlich).

## Enthaltene Funktionen

- Radioaktive Entity mit Leuchteffekt und einmaliger Kräftevergabe.
- Seltene Spawnversuche an Purpurblöcken im tiefen End-Bereich (Y zwischen -20000 und -31000), passend zu Mineclonias vertikal angeordnetem End.
- Persistente Kräfte- und Biss-Metadaten.
- Netzprojektil mit serverseitigem Raycast, begrenzter Reichweite/Flugzeit und Partikelspur.
- Sichtbarer Netzfaden während Flug und Ankerphase.
- Ankergebundene Seil-/Pendel-Näherung mit Schwerkraft und Erhalt der Geschwindigkeit beim Loslassen.
- 30-Block-Reichweitenlimit.
- Netzfesselung mehrerer Mobs mit automatischer Freigabe nach etwa 6,5 Sekunden.
- 90-%-Ausweichversuch mit Prüfung der kompletten Spieler-Kollisionsbox links und rechts.
- 80-%-Schadensreduktion und vollständiger Fallschutz über den HP-Änderungsmodifier.
- 4-fache Bewegungsgeschwindigkeit, 10-facher Sprungfaktor, verbesserte Luftkontrolle und automatische Regeneration.
- Wand-, Seiten- und Deckenhaftung über temporäre Null-Gravitation.
- Supersinn-Suche im 20-Block-Radius mit Richtungshinweis und Warnsound-Aufruf.
- Besitzergebundener Wiederherstellungsblock mit Besitzer-Metadaten, auch beim Ablegen und Aufheben.
- Grün-schwarzes Super-Sense-/Netzstatus-HUD mit eigener Spinnen-Icon-Textur.

## Technische Grenzen, die nicht verschleiert werden

1. **PC-Rechtsklick vs. Mobile-Long-Touch:** Ein normaler Server-Mod sieht den Engine-Steuerungszustand `place`/`RMB`, nicht die rohe Eingabegeste. Der Mod erkennt den Beginn und das Loslassen dieses Zustands, kann aber nicht beweisen, ob ein Touch-Client ihn durch Long-Touch oder eine andere UI-Geste ausgelöst hat. Beide Plattformen nutzen denselben Engine-Zustand.
2. **Zielauswahl:** Ein Server-Mod erhält nicht direkt den clientseitigen Crosshair-Zielpunkt. Der Mod führt einen eigenen Raycast in Blickrichtung durch und prüft die Handreichweite anhand von `mcl_hand_range`, falls gesetzt, ansonsten `cool_rope_hand_range`.
3. **Schadensreihenfolge:** `register_on_player_hpchange` ist der verfügbare Engine-HP-Modifier. Mineclonia-interne Rüstungsberechnung kann davor stattfinden. Eine Garantie „vor Rüstung“ ist ohne Eingriff in Mineclonias Schadenscode nicht möglich.
4. **Super-Stärke:** Die 10-fache Faustschaden-Erhöhung ist über den allgemeinen Spieler-gegen-Spieler-Punch-Callback umgesetzt. Mineclonia stellt keinen einheitlichen globalen Punch-Hook für sämtliche Mob-Implementierungen bereit; deshalb ist 10-facher Schaden gegen alle Mobs nicht garantiert.
5. **Ausdauer:** Mineclonias Hunger-/Nahrungssystem wird nicht global überschrieben. Es gibt keine sichere generische Engine-API, um alle Hunger- und Ausdaueränderungen sämtlicher Mods zu unterbinden.
6. **Schwingphysik:** Die Seilbewegung ist eine serverseitige Beschleunigungs-/Radialgeschwindigkeits-Näherung, keine mathematisch perfekte Constraint-Simulation. Sie vermeidet Positions-Teleports und erhält beim Lösen die Geschwindigkeit.
7. **Wandklettern:** Die Haftung wird über nahe walkable Nodes und Null-Gravitation simuliert. Komplexe Formen, bewegliche Nodes und Mod-abhängige Kollisionen können abweichen.
8. **Sounds:** Der Mod ruft `cool_rope_spider_bite` und `cool_rope_super_hero_sense` auf. Eigene Sounddateien sind nicht enthalten; ohne passende OGG-Dateien bleiben diese Effekte stumm.
9. **HUD:** Das HUD ist funktional und mobil skalierbar gehalten, aber kein clientseitiges Custom-GUI. Eine exakte Spider-Man-Maske als animiertes HUD-Element benötigt zusätzliche Texturen/Client-Unterstützung.

## Tests

1. `/cool_rope_test_spider` ausführen und die Spinne rechtsklicken oder schlagen.
2. Mit leerer Main Hand in Richtung eines Blocks schauen, der weiter als die normale Handreichweite entfernt ist; `place` drücken und halten.
3. Prüfen, ob Netzfaden und Anker sichtbar sind; Taste loslassen und prüfen, ob die Bewegung erhalten bleibt.
4. Mit einem Gegenstand in der Main Hand wiederholen: Es darf kein Netzprojektil entstehen.
5. Mobs mit einem Netzprojektil treffen und die automatische Freigabe nach etwa 6,5 Sekunden prüfen.
6. Mit `Aux1` eine Wand und eine Decke berühren, bewegen und abspringen.
7. Schaden/Fallschaden, Tod, Respawn, Wiederherstellungsblock und Relog testen.
8. Für den End-Spawn Purpurstrukturen im tiefen End-Bereich aufsuchen; Spawnversuche erfolgen per ABM und sind absichtlich selten.

## Dateistruktur

```text
cool_rope/
├── mod.conf
├── settingtypes.txt
├── init.lua
├── entities/
│   ├── radioactive_spider.lua
│   ├── web_projectile.lua
│   ├── web_anchor.lua
│   └── web_knot.lua
├── player/
│   ├── abilities.lua
│   ├── combat.lua
│   ├── damage.lua
│   ├── dodge.lua
│   ├── persistence.lua
│   ├── spider_sense.lua
│   ├── wall_crawling.lua
│   ├── web_fetter.lua
│   └── web_swinging.lua
├── items/
│   └── spiderman_restore.lua
├── hud/
│   └── spider_hud.lua
├── effects/
│   └── particles.lua
└── textures/
    └── cool_rope_hud_spider.png
```
