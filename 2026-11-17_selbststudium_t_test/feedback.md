# Feedback zur Lektion KM7-01 (Mittelwertsvergleich: z-Test und t-Test)

## Was sehr gut funktioniert

- **Ein Datensatz durch die ganze Lektion.** Die Zahlen aus Schritt 1 tauchen im z-Test, im Welch-Test und im gepaarten Test wieder auf — man verliert nie den Faden.
- **Ziel-Artefakt am Anfang.** Der fertige `t.test()`-Aufruf mit den vier Zahlen gibt ein klares Ziel, auf das die Zwischenschritte hinführen.
- **Effekt gegen Rauschen** als Leitidee, statt Formeln zuerst. Das ist genau die Denkweise, die man für die Toleranzentscheidung braucht.
- **Typische Fehler** (paired in der Formel-Syntax, `na.rm`, p < 0,05 ⇔ „besser", Taschenrechner-z-Test) sind explizit angesprochen und mit R-Ausgaben belegt.
- **Quiz mit Begründungen** zu jeder Antwort — man sieht nicht nur richtig/falsch, sondern warum.

## Verbesserungsvorschläge

1. **Datenpfad im selbstständigen Arbeiten:** Die Lektion lädt `read_csv("assets/betriebsdaten.csv")` „Arbeitsverzeichnis = Repo-Root". Die Aufgabe verlangt aber ein eigenes RStudio-Projekt. Dort ist das Arbeitsverzeichnis der Projektordner und der Pfad funktioniert nicht. Vorschlag: einen Satz zu `here::here("assets", "betriebsdaten.csv")` oder zum Kopieren der CSV ins Projekt ergänzen (in dieser Lösung liegt sie unter `daten/`).

2. **„Aus je 40 Messungen" vs. 37/39 gültige Werte:** Die Einstiegsfrage sagt „aus je 40 Messungen", später fehlen 3 + 1 Werte. Das ist absichtlich oder nicht — eine kurze Zwischenbemerkung im ersten Schritt würde Verwirrung vermeiden.

3. **Einseitiges Beispiel erklären:** `alternative = "less"` für „ist M3 größer als M1?" ist korrekt, aber nur verständlich, wenn man weiß, dass R die Differenz `M1 − M3` bildet (Faktorreihenfolge). Ein kurzer Hinweis auf die Reihenfolge der Gruppen würde die Zeile entschärfen.

4. **Quiz Q7 (Stoßfänger):** „dieselbe Tagesschicht" allein ist noch keine Garantie für Paare. Die richtige Antwort setzt eine sinnvolle Zuordnung voraus (z. B. links/rechts desselben Bauteils oder gleiche Position im Fertigungstakt). Das könnte man im Fragetext explizit machen — sonst ist „gepaart, weil gleiche Schicht" fast schon eine Falle.

5. **Formulierung „Effekt ist echt":** Im Schritt 2 steht `p < 0,05 → der Effekt ist echt (nicht bloß Glück)`. Später wird das korrekt relativiert, aber an der frühen, prägnanten Stelle wäre „nachweisbar bei 5 % Irrtumswahrscheinlichkeit" präziser.

6. **Gerundete Zwischenwerte:** `z = 0,06225 / 0,0122` nutzt gerundete Zahlen (exakt 0,062209 / 0,012166 = 5,1132). Das Ergebnis stimmt, ein Hinweis „gerundet" würde das Nachrechnen erleichtern.

7. **Annahmen kurz benennen:** Unabhängigkeit innerhalb der Gruppen und (beim gepaarten Test) approximale Normalverteilung der Differenzen werden nicht erwähnt. Ein kleiner Block „Was muss für den Test gelten?" wäre eine sinnvolle Ergänzung, ohne die Lektion zu überladen.

## Fazit

Die Lektion ist didaktisch sehr rund und hat den Unterschied zwischen statistischer Signifikanz und praktischer Relevanz mehrfach klar gemacht. Die oben genannten Punkte sind vor allem Präzisierungen für den Selbststudium-Einsatz außerhalb des Kurs-Repos.
