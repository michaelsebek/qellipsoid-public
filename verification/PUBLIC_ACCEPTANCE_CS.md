# qellipsoid public 0.1.1: přijetí a příprava vydání

**7. prosince 2026. Oba nové nativní PUBLIC archivy prošly kontrolou.**

## Nativní výsledky

| Oblast | Doložený výsledek |
|---|---|
| Testovaná verze | qellipsoid 0.1.1-rc.2 |
| Prostředí | MATLAB 24.2.0.2773142 (R2024b) Update 2, PCWIN64 |
| Závislost | Public qstab 0.20.0-rc.2 |
| Regrese | 44 prošlo, 0 selhalo, 0 přeskočeno |
| Zaměřený článkový příklad | Kontroly, obrázky a export prošly |
| Kompletní článek | E01-E10: 10/10, 76 dílčích kontrol |
| Exporty | EXPORTED_SAVED_RESULTS a EXPORTED_SAVED_PAPER_RESULTS |

Regresní běh začal 7. prosince v 10:12:54; článkový běh proběhl
v 10:13:03-10:13:10 podle uložených místních časů. Soukromé třídy nejsou
součástí tohoto public přijetí.

## Kontrola skutečných dat

- Oba runtime manifesty: 70/70 zdrojů přesně odpovídá dodanému kandidátu.
- Článkové jádro: 42/42 souborů; 109 záznamů závislostí před/po souhlasí.
- Regresní archiv: 7 platných položek; článkový archiv: 24 platných položek.
- Oba autoritativní MAT soubory odpovídají hashům exportních potvrzení.
- Regresní MAT/JSON: 1 479 uzlů, 5 587 číselných hodnot a 262 tagovaných
  numerických tříd; žádný rozdíl.
- Článkový MAT/JSON: 7 079 uzlů, 32 298 číselných hodnot a 1 094 tagovaných
  numerických tříd; žádný rozdíl.
- Všech deset článkových CSV tabulek a regresní křivky souhlasí s MAT.
- Pět článkových dvojic PNG/PDF i regresní obrázek jsou platné a prohlédnuté.

V E04 se drobně překrývá popisek prostředního vrcholu s bodem/hranou.
Geometrie i data jsou správně; původní nativní obrázek je uchován beze změny.
Osm výukových skriptů P01-P08 je mimo runtime manifesty a není prohlášeno za
nově spuštěnou součást těchto dvou sad.

## Kontrolní čísla zaměřeného příkladu

| Veličina | Uložená hodnota |
|---|---:|
| Chyba doslovné tabulky | 6.8375678852929151e-15 |
| Normalizovaná chyba mimo uzly | 1.1846961634309375e-15 |
| Chyba analytické křivky | 2.2204460492503131e-15 |
| Reziduum fyzikálního svědka | 2.2204460492503131e-16 |
| Numerické meze úplné rodiny | [0.63547157744756733, 0.66368192730460929] |
| Samostatné analytické uzavření | [0.66367, 0.66369] |

Numerické meze zůstávají oddělené od úzce vymezeného analytického certifikátu.
Kontrola exportovaných polí nevytváří nový výpočet ani nový matematický důkaz.

## Finální vydání 0.1.1

Z 78 MATLAB souborů je 75 bajtově totožných s testovaným kandidátem. Dva
Contents.m mění pouze komentáře. about.m mění pouze tři metadata: verzi,
popis nativního ověření a identifikaci testovaného základu. Žádné numerické
funkce, testovací tělo ani exportér se nemění. Žádný M soubor nepřibyl ani
nezmizel. Původní oba výsledkové ZIPy jsou v balíčku bajtově zachovány.

Sjednoceny jsou README, CFF, Zenodo JSON, poznámky k vydání a dokumentace.
Public manuál již nemíchá public a interní exportní příkazy. Má 69 stran,
104 záložek a 48 referenčních hesel; všechna mají příklad a See also.
Ověřeny jsou zdrojové/help hashe, místní odkazy i konečná sazba.

Numerická implementace je přijata na základě skutečného nativního běhu
0.1.1-rc.2. Při finálním zabalení nebyla znovu spuštěna MATLAB/Octave sada,
řešič, simulace ani výpočet článku. Není potřeba znovu opakovat obě úspěšné
sady kvůli verzi, dokumentaci a citačním metadatům.

## Zveřejnění

Připraven je instalační ZIP, stejné samostatné PDF, publikační sada s úplným
stromem repozitáře, přílohami release, metadaty a českými pokyny. Doporučený
postup propojí samostatný GitHub repozitář qellipsoid se Zenodem před vydáním
tagu v0.1.1. DOI qstab se nepřebírá jako vlastní DOI qellipsoid.

Repozitář, veřejný release ani Zenodo záznam nebyly v této přípravě vytvořeny.
Skutečné URL, version DOI a datum vydání se doplní až podle zveřejnění.
