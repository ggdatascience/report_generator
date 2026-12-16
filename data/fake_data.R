# Environment leegmaken
rm(list = ls())

# Benodigde packages laden
library(haven)
library(tidyverse)

# Random seed bepalen zodat random samples altijd hetzelfde zijn
set.seed(123)

N <- 20000

# Helpers -----------------------------------------------------------------

# Binaire variabele: 0 = Nee, 1 = Ja. De inhoudelijke labels komen later uit het
# configuratie-tabblad "labels"; in de data staat de generieke codering.
binair <- function(label, p_ja = 0.5, p_missing = 0.01) {
  labelled(
    x = sample(c(0, 1, NA), size = N, replace = TRUE,
               prob = c(1 - p_ja - p_missing, p_ja, p_missing)),
    labels = c("Nee" = 0, "Ja" = 1),
    label = label
  )
}

# Variabele met meerdere categorieën en eigen value labels
multicategorie <- function(waarden, kansen, labels, label, p_missing = 0.01) {
  labelled(
    x = sample(c(waarden, NA), size = N, replace = TRUE,
               prob = c(kansen, p_missing)),
    labels = setNames(waarden, labels),
    label = label
  )
}

weegfactor <- function(label) {
  w <- runif(N, min = 0.2, max = 5)
  labelled(w / sum(w) * N, label = label)
}

# Random data genereren
data <- data.frame(
  Onderzoeksjaar = labelled(sample(c(2012, 2016, 2020, 2022, 2024), size = N, replace = T, prob = c(0.2,0.2,0.2,0.2,0.2)),
                            label = 'Onderzoeksjaar'),
  weegfactor2024 = weegfactor('Weegfactor2024'),
  weegfactor2022 = weegfactor('Weegfactor2022'),
  weegfactor2020 = weegfactor('Weegfactor2020'),
  weegfactor2016 = weegfactor('Weegfactor2016'),
  weegfactor2012 = weegfactor('Weegfactor2012'),
  GENDER = labelled(x = sample(c(1,2, NA), size = N, replace = T, prob = c(0.45,0.45,0.1)), 
                    labels = c('Jongen' = 1, 'Meisje' = 2),
                    label = 'Gender in twee categorieën'),
  KLAS = labelled(x = sample(c(1,2, NA), size = N, replace = T, prob = c(0.45,0.45,0.1)), 
                  labels = c('Klas 2' = 1, 'Klas 4' = 2),
                  label = 'Leerjaar in 3 cat'),
  MBOKK3S31 = labelled(x = sample(c(1,2, NA), size = N, replace = T, prob = c(0.45,0.45,0.1)), 
                            labels = c('Vmbo' = 1, 'Havo/Vwo' = 2),
                            label = 'Onderwijssoort in 2 groepen'),
  MBOKK3S32 = labelled(x = sample(c(1,2,3, NA), size = N, replace = T, prob = c(0.3,0.3,0.3,0.1)), 
                       labels = c('Vmbo' = 1, 'Havo' = 2, 'Vwo' = 3),
                       label = 'Onderwijssoort in 2 groepen'),
  PBMHK3S3 = labelled(x = sample(c(0,1, NA), size = N, replace = T, prob = c(0.71,0.28,0.01)), 
                      labels = c('Nee' = 0,  'Ja' = 1),
                      label = 'Heeft psychische klachten (MHI-5 <= 60)'),
  MCMZGB208 = labelled(x = sample(c(1,2, NA), size = N, replace = T, prob = c(0.14,0.85,0.01)), 
                      labels = c('Ja' = 1,  'Nee' = 2),
                      label = 'Geeft mantelzorg'),
  EBEGK311 = labelled(x = sample(c(1,2,3,4,5,NA), size = N, replace = T, prob = c(0.30,0.49,0.17,0.02,0.01,0.01)), 
                      labels = c('Zeer goed' = 1, 'Goed' = 2, 'Gaat wel' = 3, 'Slecht' = 4, 'Zeer slecht' = 5),
                      label = 'Hoe is over het algemeen je gezondheid?'),
  FLBMK301 = labelled(sample(c(25:75, NA), size = N, replace = T),
                      label = 'Hoeveel kilo weeg je? (Zonder kleren aan)'),
  STRESS1 = labelled(x = sample(c(0,1, NA), size = N, replace = T, prob = c(0.4,0.59,0.01)), 
                      labels = c('Nee' = 0,  'Ja' = 1),
                      label = 'Ervaart stress door huiswerk'),
  STRESS2 = labelled(x = sample(c(0,1, NA), size = N, replace = T, prob = c(0.3,0.69,0.01)), 
                     labels = c('Nee' = 0,  'Ja' = 1),
                     label = 'Ervaart stress door thuissituatie'),
  STRESS3 = labelled(x = sample(c(0,1, NA), size = N, replace = T, prob = c(0.1,0.89,0.01)), 
                     labels = c('Nee' = 0,  'Ja' = 1),
                     label = 'Ervaart stress door werk'),
  STRESS4 = labelled(x = sample(c(0,1, NA), size = N, replace = T, prob = c(0.5,0.49,0.01)), 
                     labels = c('Nee' = 0,  'Ja' = 1),
                     label = 'Ervaart stress door ouders'),
  STRESS5 = labelled(x = sample(c(0,1, NA), size = N, replace = T, prob = c(0.6,0.39,0.01)), 
                     labels = c('Nee' = 0,  'Ja' = 1),
                     label = 'Ervaart stress door vrienden'),
  gemeente = labelled(x = sample(c(1,2,3), size = N, replace = T, prob = c(0.50,0.30,0.20)), 
                        labels = c('Zandwijk' = 1,  'Bosmeer' = 2, 'Heideveen' = 3),
                        label = 'Gemeente'),
  nederland = labelled(x = rep(1, N), 
                   labels = c('Nederland' = 1),
                   label = 'Nederland')
)

# Data opslaan als SPSS databestand
write_sav(data, 'data/data.sav')

# Random data genereren
data2 <- data.frame(
  Jaar = labelled(sample(c(2012, 2016, 2020, 2022, 2024), size = N, replace = T, prob = c(0.2,0.2,0.2,0.2,0.2)),
                            label = 'Onderzoeksjaar'),
  GENDER = labelled(x = sample(c(1,2, NA), size = N, replace = T, prob = c(0.45,0.45,0.1)), 
                    labels = c('Jongen' = 1, 'Meisje' = 2),
                    label = 'Gender in twee categorieën'),
  GELUK = labelled(x = sample(c(0,1, NA), size = N, replace = T, prob = c(0.2,0.79,0.01)), 
                     labels = c('Nee' = 0,  'Ja' = 1),
                     label = 'Voelt zich meestal of altijd gelukkig'),
  wijk = labelled(x = sample(c(1,2,3), size = N, replace = T, prob = c(0.20,0.50,0.30)), 
                      labels = c('Bosrand' = 101,  'Centrum' = 201, 'Oud-West' = 301),
                      label = 'Gemeente')
)

# Data opslaan als SPSS databestand
write_sav(data2, 'data/data2.sav')

# OKO 2026 ----------------------------------------------------------------
# Alle binaire variabelen krijgen 0 = Nee / 1 = Ja. De inhoudelijke labels staan
# in het configuratie-tabblad "labels" en vervangen deze labels later in de pipeline.

oko <- data.frame(

  # Identificatie en gebieden ---------------------------------------------
  Onderzoeksjaar = labelled(rep(2026, N), label = 'Onderzoeksjaar'),

  Gemeentecode2026 = labelled(x = sample(c(1,2,3), size = N, replace = T, prob = c(0.50,0.30,0.20)), 
                      labels = c('Zandwijk' = 1,  'Bosmeer' = 2, 'Heideveen' = 3),
                      label = 'Gemeente'),

  GGDregio = labelled(x = rep(9, N), 
                  labels = c('GGD regio Utrecht' = 9),
                  label = 'GGD regio'),

  weegfactor_gemeente = weegfactor('Weegfactor gemeente'),
  weegfactor_regio = weegfactor('Weegfactor regio'),

  # Uitsplitsingsvariabelen ------------------------------------------------
  KLAS = labelled(x = sample(c(1,2, NA), size = N, replace = T, prob = c(0.45,0.45,0.1)), 
                  labels = c('Klas 2' = 1, 'Klas 4' = 2),
                  label = 'Leerjaar in 2 cat'),

  GENDER = labelled(x = sample(c(1,2, NA), size = N, replace = T, prob = c(0.45,0.45,0.1)), 
                    labels = c('Jongen' = 1, 'Meisje' = 2),
                    label = 'Gender in twee categorieën'),

  # Middelen ---------------------------------------------------------------
  LBAGK3S20 = binair('Heeft in de laatste 4 weken alcohol gedronken', p_ja = 0.55),
  LBAGK3S27 = binair('Was in de laatste 4 weken dronken of aangeschoten', p_ja = 0.50),
  LBAGK3S21 = binair('Heeft in de laatste 4 weken binge gedronken', p_ja = 0.28),

  # Slide 4: waar drink je meestal (tien categorieën, één per variabele)
  LOAGK3A1 = binair('Waar drink je meestal: thuis', p_ja = 0.35),
  LOAGK3A2 = binair('Waar drink je meestal: bij vrienden', p_ja = 0.30),
  LOAGK3A3 = binair('Waar drink je meestal: op een festival', p_ja = 0.25),
  LOAGK3A4 = binair('Waar drink je meestal: in de horeca', p_ja = 0.20),
  LOAGK3A5 = binair('Waar drink je meestal: bij een sportclub', p_ja = 0.18),
  LOAGK3A6 = binair('Waar drink je meestal: op school', p_ja = 0.15),
  LOAGK3A7 = binair('Waar drink je meestal: in een cafaria', p_ja = 0.12),
  LOAGK3A8 = binair('Waar drink je meestal: bij een muziekfeest', p_ja = 0.10),
  LOAGK3A9 = binair('Waar drink je meestal: op een feestje', p_ja = 0.08),
  LOAGK3A10 = binair('Waar drink je meestal: op een verenigingsactiviteit', p_ja = 0.05),

  # Slide 5: hoe kom je aan alcohol (vijf categorieën)
  LOAGK3A11 = binair('Hoe kom je aan alcohol: gekocht in de supermarkt', p_ja = 0.60),
  LOAGK3A12 = binair('Hoe kom je aan alcohol: gekregen van ouders', p_ja = 0.35),
  LOAGK3A13 = binair('Hoe kom je aan alcohol: gekregen van vrienden', p_ja = 0.30),
  LOAGK3A14 = binair('Hoe kom je aan alcohol: gekocht in de horeca', p_ja = 0.20),
  LOAGK3A15 = binair('Hoe kom je aan alcohol: elders gekregen', p_ja = 0.10),

  LOAGK316 = multicategorie(
    waarden = 1:6, kansen = c(0.15, 0.30, 0.25, 0.08, 0.18, 0.03),
    labels = c('Ze vinden het goed',
               'Ze vinden dat ik minder alcohol zou moeten drinken',
               'Ze raden het af',
               'Ze verbieden het',
               'Ze zeggen er niets van',
               'Ze weten het niet'),
    label = 'Wat vinden je ouders ervan dat je alcohol drinkt?'),
  LOAGK317 = multicategorie(
    waarden = 1:5, kansen = c(0.20, 0.30, 0.10, 0.15, 0.24),
    labels = c('Ze zouden het goed vinden',
               'Ze zouden het afraden',
               'Ze zouden het verbieden',
               'Ze zouden er niets van zeggen',
               'Dat weet ik niet'),
    label = 'Wat zouden je ouders/verzorgers ervan vinden als jij wel alcohol zou drinken?'),

  LBRAK3S19 = binair('Rookt ten minste wekelijks', p_ja = 0.12),
  LBRAK3S21 = binair('Rookt en/of vapet ten minste wekelijks', p_ja = 0.18),
  LBGEK3S3 = binair('Vapet ten minste wekelijks', p_ja = 0.10),

  LBSDK3S1 = binair('Heeft ooit wiet of hasj gebruikt', p_ja = 0.22),
  LOHDK3A1 = binair('Heeft ooit andere drugs gebruikt', p_ja = 0.09),

  # Mentaal ----------------------------------------------------------------
  PBMGK3S4 = binair('Heeft een laag emotioneel welbevinden', p_ja = 0.25),
  SBSSK3S6 = binair('Voelt zich (heel) vaak gestrest', p_ja = 0.40),
  SBEZK3S1 = binair('Voelde zich in de laatste 4 weken vaak tot altijd eenzaam', p_ja = 0.20),

  # Slide 9: bronnen van stress
  SBSSK3S1 = binair('Stressbron: school of huiswerk', p_ja = 0.45),
  SBSSK3S2 = binair('Stressbron: thuissituatie', p_ja = 0.35),
  SBSSK3S3 = binair('Stressbron: eigen problemen', p_ja = 0.30),
  SBSSK3S4 = binair('Stressbron: mening anderen', p_ja = 0.20),
  SBSSK3S5 = binair('Stressbron: alle verplichtingen', p_ja = 0.25),

  SBSGK3A7 = binair('Gebruik van sociale media per dag', p_ja = 0.70),
  SBSGK3A8 = binair('Voelt zich vaak goed door sociale media', p_ja = 0.40),
  SBSGK3A9 = binair('Voelt zich vaak slecht door sociale media', p_ja = 0.30),

  LOGEA304 = multicategorie(
    waarden = 1:6, kansen = c(0.15, 0.30, 0.25, 0.08, 0.18, 0.03),
    labels = c('Ze vinden het goed',
               'Ze vinden dat ik minder zou moeten vapen',
               'Ze raden het af',
               'Ze verbieden het',
               'Ze zeggen er niets van',
               'Ze weten het niet'),
    label = 'Wat vinden je ouders/verzorgers ervan dat je vapet?'),
  LOGEA305 = multicategorie(
    waarden = 1:5, kansen = c(0.20, 0.30, 0.10, 0.15, 0.24),
    labels = c('Ze zouden het goed vinden',
               'Ze zouden het afraden',
               'Ze zouden het verbieden',
               'Ze zouden er niets van zeggen',
               'Dat weet ik niet'),
    label = 'Wat zouden je ouders/verzorgers ervan vinden als je zou vapen?'),
  LOGEA306 = multicategorie(
    waarden = 1:6, kansen = c(0.15, 0.30, 0.25, 0.08, 0.18, 0.03),
    labels = c('Ze vinden het goed',
               'Ze vinden dat ik minder zou moeten roken of vapen',
               'Ze raden het af',
               'Ze verbieden het',
               'Ze zeggen er niets van',
               'Ze weten het niet'),
    label = 'Wat vinden je ouders ervan dat je rookt of vapet?'),
  LOGEA307 = multicategorie(
    waarden = 1:5, kansen = c(0.20, 0.30, 0.10, 0.15, 0.24),
    labels = c('Ze zouden het goed vinden',
               'Ze zouden het afraden',
               'Ze zouden het verbieden',
               'Ze zouden er niets van zeggen',
               'Dat weet ik niet'),
    label = 'Wat zouden je ouders ervan vinden als je zou roken of vapen?'),
  LORAA303 = multicategorie(
    waarden = 1:6, kansen = c(0.15, 0.30, 0.25, 0.08, 0.18, 0.03),
    labels = c('Ze vinden het goed',
               'Ze vinden dat ik minder zou moeten roken',
               'Ze raden het af',
               'Ze verbieden het',
               'Ze zeggen er niets van',
               'Ze weten het niet'),
    label = 'Wat vinden je ouders/verzorgers ervan dat je rookt?'),
  LORAA304 = multicategorie(
    waarden = 1:5, kansen = c(0.20, 0.30, 0.10, 0.15, 0.24),
    labels = c('Ze zouden het goed vinden',
               'Ze zouden het afraden',
               'Ze zouden het verbieden',
               'Ze zouden er niets van zeggen',
               'Dat weet ik niet'),
    label = 'Wat zouden je ouders/verzorgers ervan vinden als je zou roken?'),

  # Gezin ------------------------------------------------------------------
  SOROK3A1 = binair('Ouders hebben duidelijke regels over wat wel en niet mag', p_ja = 0.26),
  SOROK3A2 = binair('Brengt veel tijd door met ouders', p_ja = 0.65),
  SOROK3A3 = binair('Weet waar de jongere is als die niet thuis is', p_ja = 0.74),
  SOROK3A7 = binair('Is 3 dagen of meer na 22:00 uur thuis', p_ja = 0.30),
  SOROK3S6 = binair('Ouders hebben afspraken over alcohol met andere ouders', p_ja = 0.42),
  GBZOK3S12 = binair('Kan met problemen terecht bij ouders', p_ja = 0.70),

  # Leeftijdsgenoten -------------------------------------------------------
  SOCHK3A4 = binair('Ouders hebben contact met andere ouders', p_ja = 0.60),
  SOCHK3S5 = binair('Ouders hebben afspraken over tijd thuiskomen met andere ouders', p_ja = 0.48),
  SOCHK3S6 = binair('Is niet laat thuis en/of weten ouders waar de jongere is', p_ja = 0.55),
  SOCHK3S7 = binair('Chillt zonder toezicht bij iemand thuis en/of op andere plekken', p_ja = 0.26),

  LOMVK3A4 = binair('Meeste vrienden drinken alcohol', p_ja = 0.45),
  LOMVK3A6 = binair('Meeste vrienden roken wiet of hasj', p_ja = 0.28),
  LOMVK3A10 = binair('Meeste vrienden roken of vapen', p_ja = 0.32),

  # School -----------------------------------------------------------------
  SOOSK3A1 = binair('Voelt zich veilig op school', p_ja = 0.62),
  SOOSK3A2 = binair('Vindt dat leerlingen goed met elkaar omgaan', p_ja = 0.68),
  SOOSK3A3 = binair('Vindt dat docenten en leerlingen goed met elkaar omgaan', p_ja = 0.65),
  GBZOK3S15 = binair('Kan met iemand op school praten over problemen', p_ja = 0.72),
  SBOSK3S7 = binair('Vindt school (hartstikke) leuk', p_ja = 0.58),
  SBRLK3A4 = binair('Is gepest via internet of sociale media', p_ja = 0.30),
  SBRLK3A5 = binair('Is gepest op school', p_ja = 0.25),

  # Clubs en verenigingen --------------------------------------------------
  LBLBK3S11 = binair('Gaat minstens 1 keer per week naar een sportclub', p_ja = 0.40),
  SOVBK3A2 = binair('Gaat minstens 1 keer per week naar een andere club', p_ja = 0.35),
  SOVBK3S25 = binair('Doet minimaal 1 keer per week een activiteit bij een club', p_ja = 0.50),
  club_twee_keer_pw = binair('Gaat minstens 2 keer per week naar een club', p_ja = 0.22),
  SOVBK3A6 = binair('Ziet de trainer of coach drinken, roken of vapen (sport)', p_ja = 0.30),
  SOVBK3A9 = binair('Ziet de begeleider of docent drinken, roken of vapen (andere club)', p_ja = 0.25),

  # Frequenties (niet binair) ----------------------------------------------
  LBLBK325 = multicategorie(
    waarden = 0:5, kansen = c(0.35, 0.20, 0.18, 0.12, 0.08, 0.06),
    labels = c("0 dagen", "1 dag", "2 dagen", "3 dagen", "4 dagen", "5+ dagen"),
    label = 'Frequentie dagen per week sporten'),

  SOVBK303 = multicategorie(
    waarden = 0:5, kansen = c(0.45, 0.20, 0.15, 0.10, 0.06, 0.03),
    labels = c("0 dagen", "1 dag", "2 dagen", "3 dagen", "4 dagen", "5+ dagen"),
    label = 'Frequentie dagen per week naar een andere club')
)

write_sav(oko, 'data/oko2026.sav')