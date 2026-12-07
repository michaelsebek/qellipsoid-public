# Audit MATLAB helpů public balíčku qellipsoid

Kontrola dne 7. prosince 2026 se týká skutečných souborů připravovaného balíčku, nikoli pouze seznamu funkcí v manuálu. Změny jsou omezeny na komentáře. Všech 78 souborů `.m` má po odebrání celých komentářových a prázdných řádků totožný vykonávaný text jako před touto dokumentační úpravou. Verzi a související vydavatelská metadata spravuje samostatně sestavení balíčku.

## Rozsah

| Druh | Počet | Výsledek |
|---|---:|---|
| Podporované funkční vstupy | 30 | H1, Syntax, Inputs/options, Outputs, příklad a See also |
| Spustitelné skripty P01–P08 a E01–E10 | 18 | Výslovný příkaz `run`, předpoklady, vytvořené proměnné a vedlejší účinky |
| Implementační funkce `+internal` a `private` | 28 | Popsané rozměry a kontrakt, vývojářský příklad; jasně oddělené od veřejného API |
| Indexy `Contents.m` | 2 | Indexové komentáře, nikoli funkce vyžadující vstupy/výstupy |

Před úpravou mělo všech 30 podporovaných funkcí H1; 19 obsahovalo explicitní Syntax, 23 oddíl Inputs, 26 Outputs a 29 příklad a See also. Část byla obsahově správná i bez těchto nadpisů. U 18 doprovodných skriptů chyběl návod k volání a popis výstupů. Číselné pokrytí je podpůrná inventura; obsah byl také porovnán s implementacemi.

## Konkrétní zlepšení

- Vstupní a výstupní sekce doplněny u instalačních, testovacích, článkových a exportních funkcí. `run_qellipsoid_paper` nyní výslovně dokumentuje i prázdný druhý výstup `Objects` public režimu.
- `qellipsoid_setup` má spustitelný příklad bez nedefinovaného `qellRoot`. Přesně uvádí připojené adresáře a to, že podadresáře skriptů nejsou přidávány rekurzivně.
- Skripty obsahují spolehlivé volání přes `qellipsoid_doc` a `run(fullfile(...))`, takže nejsou závislé na pracovní složce. Je popsáno přepsání stejně pojmenovaných proměnných ve workspace.
- Tři hlavní příklady dokumentují konkrétní pole výsledného reportu. Názvy odpovídají skutečnému kódu.
- Pole výsledků `shape` a `recover` byla zpřesněna; názvy `consistent`, `physicality`, `normalizationDegree`, `Info.consistency`, `Info.lift` a `Info.errorBound` odpovídají implementaci.
- `family` výslovně uvádí jedinou podporovanou public proměnnou `s` a formát `ParameterNames` jako buňky znakových řádků.
- U exportů se vysvětluje předpoklad existujícího MAT checkpointu; příklad článkového exportu vytvoří malý běh E01 do nové dočasné složky a potom exportuje jeho uložené hodnoty.
- V namespace helpech odstraněny duplicitní prostřední odkazy See also. Zachována rozlišení fyzikálních/syntetických parametrů, jednotlivého kontaktu/globálních mezí a numerického výsledku/analytického certifikátu.
- Všechny samostatné implementační funkce mají popis skutečného kontraktu včetně rozměrů, validační odpovědnosti volajícího a krátký příklad. Tyto funkce jsou zřetelně označené jako nepodporované interní rozhraní.

## Ověření

Cílená pomocná kontrola v GNU Octave 10.3.0 dokončila **36/36 příkladových kontrol** a načetla help všech **30/30 podporovaných funkčních vstupů** bez chyby.

36 kontrol tvoří 26 příkladů převzatých přímo z helpů jádrových implementačních funkcí, osm skriptů P01–P08 a dva úplné geometrické/rekonstrukční příklady (bez opakování obecného článkového běhu). Vstupy používaly obyčejná číselná data a dostupné public qstab jádro. Zvlášť byly zkontrolovány rozměry a pořadí složek, JSON round-trip, minimální parametrický náklad, přímé a rekonstruované hodnotové elipsoidy a podmíněné meze šumu.

Tato kontrola ověřuje spustitelnost dokumentovaných příkladů a syntaxi helpů v pomocném prostředí. **Není novou nativní MATLAB akceptací**, ani opakováním celé 44případové sady nebo všech článkových příkladů E01–E10. Existující nativní záznamy mají vlastní identitu a platnost.

## Doporučení pro manuál a sestavení

- Manuál může odkazovat na P01–P08 a E01–E10 přes nově dokumentované úplné cesty; nemá předpokládat, že názvy těchto skriptů samy leží na MATLAB path.
- Náklad prvního váženého příkladu `theta=[.1;-.05]`, `W=[2 .25;.25 1]` je `sqrt(.02)`. Polynom je `.95+.1*i+2.1*s+s^2`. Kontakt při `omega=1,u=i` stojí `sqrt(2)` a při `u=-i` je nedosažitelný. P01/P03 tato tvrzení vykonatelně kontrolují.
- Referenční výpis v manuálu se musí regenerovat z aktuálních `.m` komentářů. Připravený `public_help_reference.md` obsahuje podporované funkční helpy; implementační helpery mají help v kódu, nikoli vlastní slíbené public API.
- Public metadata smějí uvádět historickou nativní 44/44 akceptaci, ale nemají ji přeznačit jako nový nativní test dokumentační verze.
