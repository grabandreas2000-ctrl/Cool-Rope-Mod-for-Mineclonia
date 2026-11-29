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

- **Netzschuss:** Mit Rechtsklick bzw. `place` in Blickrichtung auf einen Block außerhalb der normalen Handreichweite schießen. Die Hand muss nicht leer sein.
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
- 80-%-Schadensreduktion und Schutz vor normalem Fallschaden; Void-Fall kann weiterhin tödlich sein.
- 4-fache Bewegungsgeschwindigkeit und 2-facher Sprungfaktor.
- Wand-, Seiten- und Deckenhaftung über temporäre Null-Gravitation.
- Supersinn-Suche im 20-Block-Radius mit Richtungshinweis und Warnsound-Aufruf.
- Besitzergebundener Wiederherstellungsblock mit Besitzer-Metadaten, auch beim Ablegen und Aufheben.
- Grün-schwarzes Super-Sense-/Netzstatus-HUD mit eigener Spinnen-Icon-Textur.

## Tests

1. `/cool_rope_test_spider` ausführen und die Spinne rechtsklicken oder schlagen.
2. Mit Kräften in Richtung eines Blocks schauen, der weiter als die normale Handreichweite entfernt ist; `place` drücken und halten.
3. Prüfen, ob Netzfaden und Anker sichtbar sind; Taste loslassen und prüfen, ob die Bewegung erhalten bleibt.
4. Mobs mit einem Netzprojektil treffen und die automatische Freigabe nach etwa 6,5 Sekunden prüfen.
5. Mit `Aux1` eine Wand und eine Decke berühren, bewegen und abspringen.
6. Normalen Fallschaden und Void-Tod separat testen.
