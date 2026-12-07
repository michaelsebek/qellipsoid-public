# Nativní ověření qellipsoid public 0.1.1-rc.2

**Výsledek: 44 prošlo, 0 selhalo, 0 přeskočeno.** Přiložený aktuální archiv
`qellipsoid_test_results(2).zip` zachycuje běh ze 7. prosince 2026 od 10:12:54 v MATLABu
R2024b Update 2, verze 24.2.0.2773142, PCWIN64. Použitá public závislost
qstab má skutečně zaznamenanou verzi **0.20.0-rc.2**.

## Co prošlo

- `NATIVE_MATLAB_PUBLIC_OK`, všech 44 jednotlivých případů se stavem `passed`.
- Čisté PUBLIC prostředí bez viditelných osobních tříd qpol/mquaternion.
- Zaměřená článková kontrola zpětnovazební rodiny, její obrázky i export.
- `EXPORTED_SAVED_RESULTS`; prázdné seznamy chyb a chybějících příloh.
- CRC sedmisouborového ZIPu a úplnost podle exportního potvrzení.
- SHA-256 uloženého MAT odpovídá exportnímu potvrzení.

## Shoda s dodaným kandidátem

Všech **70/70** záznamů zdrojového
manifestu přesně souhlasí délkou a SHA-256 s instalačním kandidátem
`qellipsoid_public_0_1_1_rc2.zip`. Z celkem 78 souborů MATLABu
v distribuci manifest nezahrnuje pouze 8 výukových skriptů
v `docs/examples`, které runner do svého soupisu nezahrnuje.

Původní metadata uvnitř reportu správně zachovávají tehdejší text z rc.2,
že nový nativní běh ještě nebyl přijat. Nejde o nesoulad verze: tento nově
dodávaný výsledek je právě následný nativní běh, kterým se tato evidence
doplňuje. Při finálním vydání se nemá zpětně přepisovat uložený report.

## Číselný obsah a export

Úplné porovnání MAT a JSON: **1479 uzlů**,
**5587 číselných hodnot** a
**262 označených numerických
tříd**, **0 rozdílů**. Porovnány byly i tvary,
komplexní a sparse příznaky označených polí a obsah struktur a buněk.
Všech 121 řádků CSV přesně souhlasí s uloženou maticí křivek.
PNG je čitelné, PDF má jednu čitelnou stránku.

| Veličina ze zaměřeného článkového příkladu | Uložený výsledek |
|---|---:|
| Chyba doslovné tabulky pozorování | 6.8375678852929151e-15 |
| Největší normalizovaná relativní chyba mimo uzly | 1.1846961634309375e-15 |
| Chyba analytické křivky | 2.2204460492503131e-15 |
| Reziduum explicitního svědka | 2.2204460492503131e-16 |

Numerické meze úplné rodiny jsou
`[0.63547157744756733, 0.66368192730460929]`.
Samostatné analytické uzavření je
`[0.66366999999999998, 0.66369]`.
Obecná numerická mez si ponechává `isCertificate=false`; není vydávána za
intervalově validovaný důkaz. Rekonstruované pole bez ověřeného fyzikálního
zdvihu si ponechává podmíněný význam.

## Rozsah

Tento archiv neobsahuje makro E01–E10; to má vlastní samostatný výsledkový
archiv a audit. Zde se znovu nespouštěl MATLAB, řešič ani regrese: audit
ověřil uložené výsledky a jejich zdrojovou identitu. Report hlavní regrese
uvádí verzi a cestu qstab, ale neobsahuje samostatné před/po hashe všech
jeho závislostí; ty se vyhodnocují v článkovém archivu.

## Kontrolní součty

- Aktuální výsledkový ZIP: `949e6bd9e81c8db9103045ae2005a1bf2228dbc4601d923b4165d11a82d6acbb`.
- Testovaný instalační ZIP: `cf34910fac33794ca6ae7ed03c1d3af900fe973a7c047c03b4f0d993c79995f5`.
- Autoritativní MAT: `ffa48f5fb7f2d28ec29845b8a78c3acb69244f63f1afe8b06fcc2dcaed382867`.

Všechny kontrolované podmínky prošly: **True**.
Podrobnosti: `regression_audit.json`.
