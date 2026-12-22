# report_generator

Tool om met behulp van officer package PowerPoint in bulk rapportages te
genereren. Deze repo is een rewrite van
<https://github.com/ggdatascience/reports_excel_to_powerpoint>.

> [!IMPORTANT]
> - Dit script gaat ervan uit dat je de landelijke indicator- en OKO SPPS-syntaxen over je databestand hebt gerund.
> - Dubbelcheck altijd je output (eventueel steekproefsgewijs) met bijvoorbeeld SPSS output.

> [!TIP]
> 💡 **Loop je tegen problemen aan?** Open dan een issue: [GitHub Issues](https://github.com/ggdatascience/report_generator/issues)

## Handleiding

### Voorbereiding

Zorg dat R en RStudio of Positron geïnstalleerd zijn. De vereiste
packages staan in `REQUIRED_PACKAGES` in `R/constants.R`; het hoofdscript controleert
aan het begin of ze geïnstalleerd zijn en geeft anders een installatie-instructie.
Te installeren met bijvoorbeeld:

```r
install.packages(c("cli", "dplyr", "haven", "knitr", "labelled", "mschart",
                   "officer", "purrr", "rlang", "readxl", "tibble", "tidyr", "writexl"))
```

### Stappenplan voor OKO figurenboek

1. Klik rechtsboven op de pagina op de groene knop met de tekst `<> Code`. Kies dan onderaan in het drop down-menu de optie `Download ZIP`. Pak het ZIP-bestand uit op de locatie waaruit je wilt werken.
2. Open het bestand `report_generator.Rproj` en vervolgens het script `main.R`.
3. Testrun: voer nu direct de code in `main.R` uit (met de projectmap als working directory). De bijgeleverde configuratie en het databestand `data/oko2026.sav` (nep data) worden gebruikt om een figurenboek te maken. Zo kun je testen of packages correct geïnstalleerd zijn en het script op jouw machine werkt. Controleer dat de rapportages in `output/` verschijnen en de samenvatting geen fouten meldt, en ga daarna pas verder met stap 4.
4. In de map `config` staat de configuratie `configuratie OKO figurenboek 2026.xlsx`. Open dit bestand en sla de configuratie op onder een andere naam.
5. Vul op het tabblad `rapportages` in welke rapportages (= figurenboeken) je wil aanmaken.
6. Vul op het tabblad `data` in welk databestand je gebruikt.
7. Vul op het tabblad `gebiedsniveaus` per rapportage in welke gebiedsniveaus moeten worden gebruikt.
8. Optionele aanpassing: standaard gebruikt het script SPSS value labels in de output. Wil je deze aanpassen dan vul je het tabblad `labels` in. Voor het figurenboek is dit al ingevuld en hoeft dus niet aangepast te worden (tenzij je andere labels wilt gebruiken).
9. Haal uit het tabblad `slides` alle regels die indicatoren bevatten die in jouw regio niet zijn uitgevraagd. Waarschijnlijk heb je maar een deel van OKO-vragen gesteld. Let bij het verwijderen op dat de nummering van de kolom `slide_id` nog klopt, oftewel de nummers moeten opvolgend zijn en er mag geen nummer ontbreken. Nummers mogen wel meer dan een keer voorkomen zodat verschillende figuren op de zelfde slide terechtkomen. Haal je alle figuren van een slide weg en daarmee de hele slide, dan moet je de nummering in `slide_id` aanpassen. Heb je bijvoorbeeld 3 slides dan moeten in de kolom `slide_id` de nummers 1,2 en 3 allemaal minstens een keer voorkomen.
10. Optionele aanpassing: een deel van de grafiekinstellingen is aanpasbaar via het tabblad `weergave`.
11. Optionele aanpassing: pas de themakleuren aan in het PowerPoint-template `templates/template OKO figurenboek 2026.pptx` als deze afwijken van je huisstijl (in het diamodel/slide master van het PowerPoint-template). De standaard-kleuren in het template komen overeen met `COLOR_PALETTE` in `main.R`: `#4450C6`, `#FABD15`, `#FF6200`, `#36B03F`, `#E3032C`, `#6EA6FF`. Pas ook `COLOR_PALETTE` aan als je de grafiekkleuren wilt veranderen.
12. Voer de code in `main.R` opnieuw uit, nu met je eigen configuratie en databestand.
13. De figurenboeken worden opgeslagen in de map `output`.
14. Aan het einde toont de pipeline een samenvatting: hoeveel rapportages zijn opgeslagen, welke zijn mislukt (met reden) en de totale doorlooptijd. Eén mislukte rapportage stopt de rest van de rapportages niet.

### Tabbladen configuratie

| Tabblad | Doel |
|----|----|
| `rapportages` | Welke rapportages te maken |
| `data` | Welke databestanden te laden (data moet in data/ staan) |
| `gebiedsniveaus` | Geografische niveaus (gemeente, provincie, land) |
| `labels` | Variabele labels voor figuren aanpassen (standaard worden SPSS value_labels gebruikt) |
| `slides` | Bepalen welke cijfers moeten worden berekend en waar ze op welke sheet geplaatst moeten worden |
| `weergave` | Standaardopmaak van figuren aanpassen |

### Kolommen configuratie

| Tabblad | Kolom | Doel |
|----|----|----|
| `rapportages` | `rapportage_id` | Unieke naam voor een rapportage en sleutel voor koppeling met gebiedsniveaus |
| `rapportages` | `bestandsnaam_rapportage` | Bestandsnaam voor de rapportage (wordt opgeslagen in map output/) |
| `rapportages` | `bestandsnaam_template` | Bestandsnaam voor het PowerPoint template (wordt opgehaald uit map templates/) |
| `rapportages` | `tabblad_id` | Naam en sleutel van het tabblad waar de configuratie voor de slides in staat. Verschillende rapportages mogen dezelfde slideconfiguratie gebruiken. Je kunt ook verschillende slideconfiguraties toevoegen en gebruiken per rapportage. |
| `data` | `data_id` | Unieke naam voor een databestand en sleutel voor koppeling met slideconfiguratie |
| `data` | `bestandsnaam_data` | Bestandsnaam voor het databestand, incl. extensie (wordt opgehaald uit map data/) |
| `data` | `tijd_variabele` | Naam van de variabele met de tijdsaanduiding (meestal Onderzoeksjaar) |
| `gebiedsniveaus` | `rapportage_id` | Unieke naam voor een rapportage en sleutel voor koppeling met rapportages |
| `gebiedsniveaus` | `data_id` | Unieke naam voor een databestand en sleutel voor koppeling met data |
| `gebiedsniveaus` | `gebiedsniveau_id` | Unieke naam voor een gebiedsniveau en sleutel voor koppeling met slideconfiguratie |
| `gebiedsniveaus` | `gebied_variabele` | Naam van de variabele van een gebiedsniveau |
| `gebiedsniveaus` | `gebied_waarde` | Waarde van een gebied (moet overeenkomen met de waarde in de data) |
| `gebiedsniveaus` | `gebied_naam` | Naam van het gebied (wordt gebruikt in figuren i.p.v. waarde_labels) |
| `gebiedsniveaus` | `weegfactor_gebied` | Variabele met de weegfactor voor een gebied (indien relevant) |
| `labels` | `variabele` | Variabele waarvoor een ander label moet worden getoond |
| `labels` | `waarde` | Waarde waarvoor een ander label moet worden getoond |
| `labels` | `label` | Label dat moet worden getoond |
| `slides` | `slide_id` | Naam van slide en sleutel die samen met placeholder_id refereert aan figuur of type content |
| `slides` | `placeholder_id` | Naam van placeholder en sleutel die samen met slide_id refereert aan figuur of type content |
| `slides` | `omschrijving` | Bij een grafiek (`staafgrafiek`) de grafiektitel; bij `inhoudsopgave` de platte tekst die op de slide geplaatst wordt |
| `slides` | `type` | Type content dat moet worden gegenereerd. Geldige waarden: `staafgrafiek` (staafgrafiek), `inhoudsopgave` (tekst uit `omschrijving`; momenteel nog niet geïmplementeerd), `datum` (de datum van 'vandaag', bijv. "16 december 2026") en `slide` (titel- of datumslide; deze rij wordt overgeslagen bij het bouwen) |
| `slides` | `variabele` | Naam van de variabele waarvoor cijfers moeten worden berekend |
| `slides` | `waarde` | Waarde die moet worden getoond in een figuur of tekst |
| `slides` | `uitsplitsing_variabele` | Uitsplitsing waarvoor cijfers moeten worden berekend en getoond |
| `slides` | `data_id` | Sleutel die refereert aan de data die moet worden gebruikt voor deze regel |
| `slides` | `gebiedsniveau_id` | Sleutel die refereert aan het gebiedsniveau waarvoor cijfers moeten worden berekend |
| `slides` | `tijd_waarde` | De waarde van de tijd_variabele waarvoor cijfers moeten worden berekend (meestal een jaartal, bijv. "2026") |
| `slides` | `slide_indeling` | Naam van de slide-indeling in het PowerPoint template |
| `slides` | `weging_type` | Type weging dat moet worden toegepast, op basis van gebied, indicator of ongewogen (= geen weging) |
| `slides` | `weegfactor_indicator` | Indien gewogen wordt op indicatorniveau de variabelenaam van de weegfactor |
| `weergave` | `tabblad_id` | Sleutel die refereert het tabblad waarop de slideconfiguratie staat |
| `weergave` | `slide_id` | Sleutel die refereert aan de slide waarop de content staat |
| `weergave` | `placeholder_id` | Sleutel die refereert aan de naam van de placeholder van een grafiek |
| `weergave` | `limiet_y_as` | Getal tussen 0 en 1 die de hoogte van de y-as aangeeft (1: as loopt tot 100%) |
| `weergave` | `grafiek_richting` | Richting/ligging van een grafiek (standaard verticaal, vul "horizontaal" in voor horizontale grafiek) |
| `weergave` | `legenda_positie` | Positie van legenda: "t" (boven, standaard), "b" (onder), "l" (links), "r" (rechts) of leeg (geen legenda) |
| `weergave` | `grafiek_sortering` | Sortering van de x-as van een staafgrafiek: "waarde" = volgorde van voorkomen in de data (standaard), "aflopend" = hoogste totalen procent eerst, "oplopend" = laagste totalen procent eerst (bij een horizontale grafiek wordt de volgorde bij elke sorteervolgorde omgedraaid, zodat de visuele volgorde van boven naar onder overeenkomt met de gekozen sortering) |
| `weergave` | `grafiek_tick_label` | Positie van tick labels op de x-as van een staafgrafiek: "nextTo" (standaard), "none" (verbergen), "low" of "high" |

Voor het tabblad `weergave` gelden standaardwaarden (`WEERGAVE_DEFAULTS`): `limiet_y_as` = 1, `grafiek_richting` = "verticaal", `legenda_positie` = "t", `grafiek_sortering` = "waarde", `grafiek_tick_label` = "nextTo". Ontbreekt de rij voor een placeholder in `weergave`, dan wordt voor alle instellingen van die grafiek de standaardwaarde gebruikt.

### Meerdere waarden per regel

In de kolommen `variabele`, `waarde`, `data_id`, `gebiedsniveau_id` en
`tijd_waarde` van het slideconfiguratie-tabblad kun je meerdere waarden
in één cel zetten, gescheiden door een puntkomma (`;`). Spaties voor en
na de puntkomma worden genegeerd, dus `A; B` is hetzelfde als `A;B`.

Bij het laden wordt elke regel uitgewerkt tot één regel per combinatie
van waarden. `variabele` en `waarde` moeten dan evenveel waarden
bevatten: de eerste variabele hoort bij de eerste waarde, de tweede bij
de tweede, enzovoort.

Heeft `variabele` één waarde en `waarde` meerdere, dan geldt die ene
variabele voor elke waarde. Handig voor een variabele met meerdere
antwoordcategorieën: `variabele` = `LOAGK316` met `waarde` =
`1; 2; 3; 4; 5; 6` levert zes slide-rijen op, één per categorie.
Omgekeerd (meerdere variabelen met één waarde) is een fout, omdat dat
meestal een vergeten waarde aangeeft.

Een afwijking wordt gemeld tijdens de validatie, samen met de overige
configuratiefouten.

Voorbeeld: één regel met `variabele` = `LBAGK3S20; LBAGK3S27` en
`waarde` = `1; 1` levert twee slide-rijen op, één per variabele.

Rijen zonder waarden (zoals een titelpagina of inhoudsopgave) blijven
één regel en krijgen `NA` in deze kolommen.

### Weegtypes

De kolom `weging_type` in het tabblad met de slideconfiguratie bepaalt
hoe gewogen wordt:

| `weging_type` | Betekenis |
|----|----|
| `gebied` | Gebruik `weegfactor_gebied` uit `gebiedsniveaus` |
| `indicator` | Gebruik `weegfactor_indicator` zoals opgegeven in de slides-sheet |
| `ongewogen` | Geen weging |

### Documentatie in de code

Alle functies in `R/` zijn voorzien van roxygen-documentatie in het Nederlands
(functiedoel, argumenten en return-waarde). De documentatie is intern (`@keywords
internal`): het project is een broncode-script, geen installeerbaar package, dus
de blokken zijn bestemd voor leesbaarheid in de editor — niet voor `?`-hulp.

### Minimale aantallen

Twee drempels bepalen of een percentage getoond mag worden:
`MIN_CELL_N` (minimum aantal respondenten in een cel) en
`MIN_SUBGROUP_N` (minimum omvang van de subgroep waarbinnen het percentage
berekend wordt). Voor elke cel wordt `show_pct` berekend: `TRUE` als zowel
de cel zelf (`n >= MIN_CELL_N`) als de subgroep (`n_total >= MIN_SUBGROUP_N`)
aan de drempels voldoet. Cellen die niet voldoen verschijnen niet in de
rapportages (grafieken); in de resultatentabel blijven alle rijen staan,
met de `show_pct`-kolom als filter.

### Instellingen

Boven de pipeline-aanroep in `main.R` staan de aanpasbare instellingen:

| Instelling | Standaard | Doel |
|----|----|----|
| `MIN_CELL_N` | 2 | Minimum aantal respondenten in een cel om een percentage te tonen |
| `MIN_SUBGROUP_N` | 70 | Minimum omvang van de subgroep waarbinnen het percentage wordt berekend |
| `GLOBAL_FONT` | "Century Gothic" | Font voor grafiektekst |
| `COLOR_PALETTE` | `#4450C6`, `#FABD15`, `#FF6200`, `#36B03F`, `#E3032C`, `#6EA6FF` | Kleurenvolgorde voor categorieën in grafieken |
