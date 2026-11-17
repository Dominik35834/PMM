# -----------------------------------------------------------------------------
# 2026-11-17_selbststudium_t_test
# Selbststudium-Aufgabe: Lektion KM7-01 „Mittelwertsvergleich: z- und t-Test"
# Daten: betriebsdaten.csv (120 Messungen, Sollmaß 10,00 mm, Toleranz +/- 0,15 mm)
# Arbeitsverzeichnis = dieser Projektordner (RStudio-Projekt öffnen).
# -----------------------------------------------------------------------------

suppressPackageStartupMessages(library(tidyverse))

daten <- read_csv("daten/betriebsdaten.csv", show_col_types = FALSE)

cat("Zeilen:", nrow(daten), "| fehlende Messwerte:", sum(is.na(daten$masse_mm)), "\n")

# =============================================================================
# 1. Kennzahlen und Vorhersagen
# =============================================================================

kennzahlen <- daten |>
  group_by(maschine) |>
  summarise(
    n                 = sum(!is.na(masse_mm)),
    mittel            = mean(masse_mm, na.rm = TRUE),
    streuung          = sd(masse_mm, na.rm = TRUE),
    abweichung_soll   = mean(masse_mm, na.rm = TRUE) - 10,
    .groups = "drop"
  )

print(kennzahlen, digits = 7)

# 1a) Gültige Messungen: M1 = 37, M2 = 39, M3 = 40
#     (M1 fehlen 3, M2 fehlt 1 Wert.)
# 1b) Größte Abweichung vom Soll: M3 mit +0,06275 mm, also rund 6 Hundertstel.
#     M2: -0,02308 mm (ca. 2 Hundertstel), M1: +0,00054 mm (praktisch null).
# 1c) M1 gegen M3 fällt statistisch leichter durch. Der Effekt ist mit 0,062 mm
#     mehr als doppelt so groß wie bei M1/M2 (0,024 mm); relativ zur Streuung
#     ist er sogar fast doppelt so stark (Cohens d ≈ 1,15 gegenüber ≈ 0,66).
#     Die größere Streuung von M3 wird durch den viel größeren Effekt übertroffen.

# =============================================================================
# 2. Ungepaarter Vergleich M1 gegen M3 (Welch-t-Test)
# =============================================================================

# H0: μ(M1) = μ(M3)   – die Maschinen haben denselben Mittelwert
# H1: μ(M1) ≠ μ(M3)   – die Mittelwerte unterscheiden sich (zweiseitig)

vergleich13 <- daten |> filter(maschine %in% c("M1", "M3"))
t13 <- t.test(masse_mm ~ maschine, data = vergleich13)
print(t13, digits = 8)

# Ergebnis: t = -5,1132 | df = 55,272 | p = 4,092e-06
# 95%-KI (M1 - M3): [-0,08659 ; -0,03783] mm
#
# Lesart: M3 liegt im Mittel zwischen 0,0378 mm (mindestens) und 0,0866 mm
# (höchstens) über M1. Das gesamte Intervall liegt innerhalb der Toleranz
# von +/- 0,15 mm – der Unterschied ist statistisch nachweisbar, aber
# toleranzmäßig unkritisch.

# Standardfehler der Differenz zum Nachvollziehen:
se13 <- sqrt(0.03153005^2 / 37 + 0.06961386^2 / 40)
cat("SE(M1-M3) =", se13, "| z ≈", (10.06275 - 10.00054054) / se13, "\n")

# =============================================================================
# 3. Gepaarter Vergleich über die Chargenmittel (M3 gegen M1)
# =============================================================================

chargen <- daten |>
  group_by(maschine, charge) |>
  summarise(mm = mean(masse_mm, na.rm = TRUE), .groups = "drop") |>
  pivot_wider(names_from = maschine, values_from = mm)

print(chargen, n = 10)

d13 <- chargen$M3 - chargen$M1
cat("Differenzen M3-M1:", paste(round(d13, 5), collapse = "  "), "\n")

# 3a) 10 Differenzen positiv, 0 negativ – M3 liegt in jeder Charge über M1.

t_paaring13 <- t.test(chargen$M3, chargen$M1, paired = TRUE)
print(t_paaring13, digits = 8)

# 3b) t = 5,9822 | df = 9 | p = 0,000207 | KI [0,03938 ; 0,08728] mm
#
# 3c) Es gibt 10 Paare (10 Chargen) und damit 10 Differenzen. Der gepaarte
#     Test prüft deren Mittelwert -> df = n - 1 = 9. Die 37 bzw. 40 Messwerte
#     fließen nur in die 10 Chargenmittel ein; die Teststatistik arbeitet
#     mit 10 Differenzen, nicht mit 77 Messwerten.
#
# 3d) Von Hand über die Differenzen:
cat("t (Differenzen) =", mean(d13) / (sd(d13) / sqrt(length(d13))), "\n")
#     = 0,06333 / (0,03348 / sqrt(10)) = 5,9822 -> stimmt mit R überein.
#
#     Über die Messwerte mit den Mittelwerten aus Aufgabe 1 (ungepaarte
#     Formel, wie in Aufgabe 2):
cat("t (Messwerte, Welch) =",
    (10.06275000 - 10.00054054) / se13, "\n")
#     = 5,1132 -> das ist der ungepaarte Test und passt hier nicht.
#     (Mit gepoolter Streuung wäre es 4,9818 – ebenfalls nicht R's Wert.)
#     Lehre: Beim gepaarten Test zählt die Streuung der DIFFERENZEN, nicht
#     die Streuung der einzelnen Messwerte.

# =============================================================================
# 4. Kapitel-Check (Navarro Kap. 13)
# =============================================================================
#
# a) Der z-Test setzt die bekannte Grundgesamtheits-Streuung sigma voraus;
#    die kennt man in der Praxis praktisch nie. Der t-Test schätzt sigma aus
#    der Stichprobe (s) und berücksichtigt die Unsicherheit dieser Schätzung
#    über die t-Verteilung mit Freiheitsgraden. Dadurch ist er konservativer:
#    die kritischen Werte liegen weiter außen als bei der Normalverteilung.
#    Bei kleinem n wirkt sich das stark aus, bei n ≈ 40 kaum noch.
#
# b) Nein. p = 0,42 heißt nur: mit diesen Daten ist kein Effekt nachweisbar;
#    H0 wird nicht verworfen. Das ist kein Beleg für Gleichheit. Ein Fehler
#    2. Art (H0 fälschlich beibehalten, obwohl ein Effekt existiert) kann
#    vorliegen – vor allem bei geringer Teststärke. „Gleich" wäre nur mit
#    einem Äquivalenztest und einer vorgegebenen relevanten Schwelle
#    Aussage.
#
# c) Gepaarte t-Tests in der Fertigung, weil die Werte paarweise gehören:
#    1. Messung desselben Teils vor und nach einer Wärmebehandlung
#       (dasselbe Teil, echtes Vorher/Nachher).
#    2. Zwei Messgeräte messen nacheinander dasselbe Prüflos
#       (gleiches Teil, gleiche Charge – nur das Gerät wechselt).
#    3. Linke und rechte Seite desselben Bauteils aus einer Form
#       (gleiche Form, gleiche Charge, gleiche Schicht).

# =============================================================================
# 5. Die Frage hinter der Aufgabe: M1 gegen M2
# =============================================================================

t12 <- t.test(masse_mm ~ maschine,
              data = daten |> filter(maschine %in% c("M1", "M2")))
print(t12, digits = 8)

# p = 0,005456 -> statistisch signifikant.
# 95%-KI (M1 - M2): [0,00719 ; 0,04005] mm, also rund 0,024 mm Differenz.

# a) Keine Basis für eine Prozessänderung. Der Effekt ist nachweisbar, aber
#    mit rund 0,024 mm nur ein Sechstel der Toleranz (+/- 0,15 mm); das
#    Konfidenzintervall liegt vollständig weit innerhalb der Toleranz. Der
#    p-Wert sagt nur, dass die Differenz nicht gut durch Zufall erklärbar
#    ist – nicht, dass sie wirtschaftlich bedeutsam ist.
# b) „Statistisch signifikant" meint: ein Effekt ist mit 5% Fehlerrisiko
#    nachweisbar (Stärke des Tests). „Wirtschaftlich nicht relevant" meint:
#    die Größe des Effekts ist im Vergleich zur Toleranz zu klein, um eine
#    Entscheidung zu rechtfertigen (Grenze des Tests). Der p-Wert misst die
#    Evidenz, das Konfidenzintervall die Größe des Effekts.
# c) Wirksamer ist, die Zahl der CHARGEN zu erhöhen (und weiter gepaart
#    auszuwerten), nicht die Zahl der Teile pro Charge. Die Streuung zwischen
#    den Chargen dominiert; mehr Teile innerhalb derselben Charge reduzieren
#    nur deren Messrauschen, nicht die Unsicherheit des Chargenmittelwerts
#    über Chargen hinweg.

# =============================================================================
# „Jetzt du!" aus der Lektion
# =============================================================================
#
# Vorhersage M1/M2: trotz nur 0,024 mm signifikant, weil bei n ≈ 40 und
# kleiner Streuung der Standardfehler der Differenz sehr klein ist.
# Bestätigt: p = 0,005456 (siehe oben). Beurteilung über das KI, nicht über p.
#
# Gepaarter Vergleich M1 gegen M2 aus den Chargenmitteln:

d12 <- chargen$M2 - chargen$M1
t_paaring12 <- t.test(chargen$M2, chargen$M1, paired = TRUE)
print(t_paaring12, digits = 8)

# 10 Paare, df = 9, t = -3,1823, p = 0,01114.
# 95%-KI (M2 - M1): [-0,04063 ; -0,00687] mm.
# M2 liegt demnach zwischen 0,0069 und 0,0406 mm unter M1 – wieder
# statistisch nachweisbar, aber vollständig innerhalb der Toleranz.

# =============================================================================
# Quiz-Korrekturen (Positionen aus der Lektion, 1 = erste Antwort)
# =============================================================================
# Q1  p = 0,42                 -> 2
# Q2  Testlogik                -> 1, 4
# Q3  zweiseitig               -> 1
# Q4  df = 55,272              -> 1
# Q5  z vs. t                  -> 2, 3
# Q6  Standardfehler           -> 1
# Q7  Stoßfänger               -> 3
# Q8  gepaarte Daten           -> 1, 3
# Q9  df = 9                   -> 1
# Q10 mean() ohne na.rm        -> 1
# Q11 p = 0,005 M1/M2          -> 2, 3

cat("\nFertig.\n")
