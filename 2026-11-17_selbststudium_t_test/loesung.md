# Lösung — 2026-11-17_selbststudium_t_test

**Lektion:** [KM7-01 — Mittelwertsvergleich: z-Test und t-Test](https://georgernstgraf.github.io/GRG-PMM/unterricht/KM7-01-mittelwertsvergleich-t-test/lesson.html)
**Daten:** `daten/betriebsdaten.csv` (120 Messungen, Sollmaß 10,00 mm, Toleranz ± 0,15 mm)
**Skript:** `analyse.R` (alle Zahlen per Rscript nachvollziehbar)

---

## 1. Kennzahlen und Vorhersagen

| Maschine | gültige n | Mittelwert (mm) | Streuung s (mm) | Abweichung von 10,00 mm |
|---|---:|---:|---:|---:|
| M1 | 37 | 10,00054 | 0,03153 | +0,00054 |
| M2 | 39 | 9,97692 | 0,04001 | −0,02308 |
| M3 | 40 | 10,06275 | 0,06961 | +0,06275 |

**a)** M1: 37, M2: 39, M3: 40 gültige Messungen (bei M1 fehlen 3, bei M2 1 Wert).

**b)** M3 weicht am stärksten ab: **+0,06275 mm**, also rund **6 Hundertstel** über dem Sollmaß.

**c)** Der Vergleich **M1/M3** fällt statistisch leichter durch. Der Mittelwertsunterschied ist mit 0,062 mm mehr als doppelt so groß wie bei M1/M2 (0,024 mm). Zwar ist M3 stärker gestreut, aber relativ zur Streuung ist der Effekt immer noch größer (Cohens d ≈ 1,15 gegenüber ≈ 0,66).

---

## 2. Ungepaarter Vergleich M1 gegen M3 (Welch-t-Test)

- **H0:** μ(M1) = μ(M3) — die Maschinen haben denselben Mittelwert.
- **H1:** μ(M1) ≠ μ(M3) — die Mittelwerte unterscheiden sich (zweiseitig).

```r
t.test(masse_mm ~ maschine,
       data = daten |> filter(maschine %in% c("M1", "M3")))
```

| Kennzahl | Wert |
|---|---|
| t | −5,1132 |
| Freiheitsgrade (Welch) | 55,272 |
| p-Wert | 4,092 · 10⁻⁶ |
| 95-%-KI (M1 − M3) | [−0,08659 ; −0,03783] mm |

**Intervall in Sätzen:** M3 liegt im Mittel *mindestens* 0,0378 mm und *höchstens* 0,0866 mm über M1. Das gesamte Konfidenzintervall liegt innerhalb der Toleranz von ± 0,15 mm. Der Unterschied ist statistisch klar nachweisbar, aber toleranzmäßig unkritisch.

Standardfehler der Differenz: √(0,03153²/37 + 0,06961²/40) ≈ 0,01217 mm.

---

## 3. Gepaarter Vergleich über die Chargenmittel (M3 gegen M1)

**a)** Alle **10** Differenzen sind positiv, **0** negativ. M3 liegt in jeder Charge über M1.

**b)**

```r
t.test(chargen$M3, chargen$M1, paired = TRUE)
```

| Kennzahl | Wert |
|---|---|
| t | 5,9822 |
| Freiheitsgrade | 9 |
| p-Wert | 0,000207 |
| 95-%-KI | [0,03938 ; 0,08728] mm |
| mittlere Differenz | 0,06333 mm |

**c)** Es gibt 10 Chargen und damit 10 Paare bzw. 10 Differenzen. Der gepaarte Test prüft deren Mittelwert, also gilt df = n − 1 = **9**. Die 37 bzw. 40 Messungen gehen nur in die Chargenmittel ein; die Teststatistik rechnet mit den 10 Differenzen. Weniger Freiheitsgrade bedeuten eine breitere t-Verteilung und damit ein strengeres Urteil — dafür verschwindet die Chargenstreuung aus der Differenz.

**d) Rechnung von Hand**

- Über die Differenzen: 0,06333 / (0,03348 / √10) = **5,9822** → stimmt mit R überein.
- Über die Messwerte (Mittelwerte aus Aufgabe 1, ungepaarte Formel): (10,06275 − 10,00054) / 0,01217 = **5,1132** (Welch; mit gepoolter Streuung 4,9818). Beide stimmen *nicht* mit dem gepaarten Test überein.

**Erkenntnis:** Beim gepaarten Test steht die Streuung der **Differenzen** im Nenner, nicht die Streuung der einzelnen Messwerte. Wer die Messwert-Streuung benutzt, rechnet den falschen (ungepaarten) Test.

---

## 4. Kapitel-Check (Navarro Kap. 13)

**a)** Der z-Test setzt die bekannte Grundgesamtheits-Streuung σ voraus; die ist in der Praxis praktisch nie bekannt. Der t-Test schätzt σ aus der Stichprobe (s) und berücksichtigt die Unsicherheit dieser Schätzung über die t-Verteilung mit Freiheitsgraden. Er ist dadurch konservativer (kritische Werte weiter außen). Bei kleinem n ist der Unterschied groß, bei n ≈ 40 kaum noch merkbar.

**b)** Nein. p = 0,42 heißt nur: mit diesen Daten ist kein Effekt nachweisbar, H0 bleibt stehen. Das ist kein Beleg für Gleichheit. Ein Fehler 2. Art (H0 fälschlich beibehalten, obwohl ein Effekt existiert) ist möglich, insbesondere bei geringer Teststärke. Für „gleich" bräuchte man einen Äquivalenztest mit einer vorgegebenen relevanten Schwelle.

**c)** Beispiele für gepaarte t-Tests in der Fertigung:

1. Dasselbe Teil vor und nach einer Wärmebehandlung wiegen (vorher/nachher).
2. Zwei Messgeräte messen nacheinander dasselbe Prüflos (gleiches Teil, nur das Gerät wechselt).
3. Linke und rechte Seite desselben Bauteils aus derselben Form und Charge (paarweise durch Form und Materialcharge verbunden).

---

## 5. Die Frage hinter der Aufgabe: M1 gegen M2

```r
t.test(masse_mm ~ maschine,
       data = daten |> filter(maschine %in% c("M1", "M2")))
```

Ergebnis: t = 2,8658, df = 71,633, **p = 0,005456**, 95-%-KI (M1 − M2) = [0,00719 ; 0,04005] mm.

**a)** Das ist **keine** Basis für eine Prozessänderung. Der Effekt ist nachweisbar, aber mit rund 0,024 mm nur ein Sechstel der Toleranz; das ganze Konfidenzintervall liegt weit innerhalb von ± 0,15 mm. Der p-Wert beantwortet nur die Frage „Zufall oder nicht?", nicht die Frage „Ist der Unterschied groß genug, um zu handeln?".

**b)** „M1 und M2 unterscheiden sich signifikant" = statistische Aussage: ein Effekt ist mit 5 % Fehlerrisiko nachweisbar (das ist die **Stärke** des Tests). „M1 und M2 unterscheiden sich wirtschaftlich nicht relevant" = Bewertung der Effektgröße anhand der Toleranz (das ist die **Grenze** des Tests). Ein kleiner p-Wert sagt nichts über die praktische Bedeutung; dafür ist das Konfidenzintervall zuständig.

**c)** Wirksamer ist, die Zahl der **Chargen** zu erhöhen (und gepaart auszuwerten), nicht die Zahl der Teile pro Charge. Die Streuung zwischen Chargen dominiert die Unsicherheit; mehr Teile innerhalb derselben Charge verkleinern nur das Messrauschen, nicht die Unsicherheit des Mittels über Chargen hinweg.

---

## „Jetzt du!" aus der Lektion

**Vorhersage M1/M2:** trotz nur 0,024 mm signifikant — bei n ≈ 40 und kleiner Streuung ist der Standardfehler der Differenz sehr klein. Bestätigt: p = 0,005456. Beurteilung über das Konfidenzintervall, nicht über den p-Wert.

**Gepaarter Vergleich M1 gegen M2 aus den Chargenmitteln:** 10 Paare, **df = 9**, t = −3,1823, **p = 0,01114**, 95-%-KI (M2 − M1) = [−0,04063 ; −0,00687] mm. M2 liegt also zwischen 0,0069 und 0,0406 mm unter M1 — wieder statistisch nachweisbar, aber vollständig innerhalb der Toleranz.

---

## Quiz-Korrekturen

Positionen gezählt ab 1 (erste Antwortoption = 1):

| Frage | richtige Option(en) |
|---|---|
| Q1 p = 0,42 | 2 |
| Q2 Testlogik | 1, 4 |
| Q3 zweiseitig | 1 |
| Q4 df = 55,272 | 1 |
| Q5 z vs. t | 2, 3 |
| Q6 Standardfehler | 1 |
| Q7 Stoßfänger | 3 |
| Q8 gepaarte Daten | 1, 3 |
| Q9 df = 9 | 1 |
| Q10 mean() ohne na.rm | 1 |
| Q11 p = 0,005 M1/M2 | 2, 3 |
