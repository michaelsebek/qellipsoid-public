# Public qellipsoid: nativní přijetí příkladů článku

Audit ze 7. prosince 2026 přezkoumal skutečně dodaný archiv `qellipsoid_paper_results.zip`.
Výpočty ani export se při auditu neopakovaly.

## Výsledek

**NATIVE_MATLAB_PAPER_OK: 10/10 příkladů E01–E10 a 76/76 skalárních kontrol.**

Běh proběhl 7. prosince 2026 v 10:13:03–10:13:10 v MATLABu R2024b Update 2
(24.2.0.2773142), PCWIN64. Numerický balíček má verzi **0.1.1-rc.2**,
režim `public`. Všechna numerická ověření, požadované obrázky i export
skončily úspěšně. Public režim nepožaduje soukromé objektové pohledy;
jejich nulové počty nejsou přeskočené článkové testy.

## Identita zdrojů

- 70/70 položek zdrojového manifestu se délkou i SHA-256 shoduje s dodaným public kandidátem.
- 42/42 souborů vybraného jádra je rovněž přesně shodných; inventář jádra je úplný.
- 109 záznamů závislostí je shodných před i po běhu a má vypočtený SHA-256.
- `nativeAcceptance`, `sourceIdentityComplete` a `dependencySourcesUnchanged` jsou `true`.

Inventář běhových zdrojů nezahrnuje výukové `.m` skripty v `docs/examples`;
úplný seznam těchto souborů mimo inventář je v přiloženém JSON. Není tím
tvrzeno, že každý dodaný skript byl v této sadě spuštěn. Záznam závislostí
je soupis souvisejících zdrojů, nikoli trasování vykonaných funkcí.

## Uložená data a export

- CRC archivu s 24 položkami je bez chyby.
- `EXPORTED_SAVED_PAPER_RESULTS`, `ok=true`; SHA-256 souboru MAT přesně odpovídá exportnímu potvrzení.
- Deset CSV přesně reprodukuje uložené tabulky včetně názvů sloupců: 1186 číselných hodnot.
- MAT a JSON souhlasí v 7079 porovnaných uzlech a 32298 číselných hodnotách; 1094 tagovaných MATLAB tříd; 0 rozdílů.
- Pět PNG je čitelných a pět PDF má po jedné stránce. Obrázky vznikají pro E01, E02, E04, E06 a E08.

## Vizuální prohlídka

Všech pět uložených PDF bylo vykresleno a prohlédnuto, E04 a E08 také
v detailu. Panely, křivky, osy, legendy a rozhodující značky jsou přítomny.
U E04 se znaménkový popisek prostředního vrcholu částečně překrývá
s bodem/hranou; jde o drobnou kosmetickou vlastnost původního MATLABového
obrázku, ne o chybu dat nebo exportu. Obrázky nebyly přepočítány ani upraveny.

## Rozsah přijetí

Tento záznam potvrzuje příklady konkrétního rukopisu qB04 TAC v4 v novém
nativním public běhu. Je oddělený od 44 regresních testů i od historických
interních běhů. Numerické kontakty a obecné meze zůstávají výpočty v plovoucí
řádové čárce; přesná analytická tvrzení a zvláštní šablonové certifikáty
mají v reportu vlastní označený rozsah.

Článek je nyní nativně ověřen pro kandidát **0.1.1-rc.2**. Případná finální
verze 0.1.1 musí popsat změny metadat vůči tomuto kandidátu; tento audit
sám nepřepisuje identitu původního běhu.

SHA-256 výsledkového archivu: `255f80b9e150d3a04afd6c1f912c9c88c3e7741dab14edc3ccdbff2ced6c402b`.

Podrobnosti: `public_paper_acceptance_20261207.json`.
