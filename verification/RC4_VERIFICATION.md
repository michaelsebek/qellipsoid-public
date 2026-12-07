# Ověření nových balíčků qellipsoid

Datum: **6. prosince 2026**. Interní kandidát **0.1.0-internal-rc.4**, veřejný
kandidát a přibalené matematické jádro **0.1.1-rc.1**.

## Závěr a meze ověření

Balíčky jsou připravené k instalaci a zkoušce. Přenosné výpočty, makro článku,
uložení a obnovení výsledků, dokumentace a sestavení ZIPů byly ověřeny.
**Nové nativní přijetí v Michaelově MATLABu se zatím netvrdí.** Zdejší runtime
je GNU Octave 10.3.0; skutečné třídy qpol, mquaternion a qpolfamily zde nejsou.
Jejich testy jsou označené jako přeskočené. Nejsou nahrazené testovacími maketami.

Přijatý předchozí interní základ je skutečná rc.3: **62 prošlo, 0 selhalo,
0 přeskočeno** v MATLABu R2024b Update 2 / PCWIN64. Audit potvrdil všech 85
zdrojů a 18 závislostí. Tento záznam zůstává pod názvy rc3_native_acceptance.md
a rc3_native_audit.json. Veřejný historický základ 0.1.0-rc.2 prošel 44/44
nativních testů. Přijetí těchto verzí není vydáváno za přijetí nových kandidátů.

## Co je doplněno

- Samostatná třída `@qellipsoidfamily`, fyzicky vedle ostatních uživatelových
  tříd. Zachovává hodnotovou sémantiku a kompatibilitu s dosavadní
  `qellipsoidtbx.EllipsoidFamily`.
- Objektové metody bez prefixu: například `member(E,theta)`, `contact(E,w,u)`,
  `stabilityradius(E)`, `robuststable(E)`, `isstable(E)`, `sample(E,...)`,
  `plotvalues(E,...)` a `withradius(E,r)`. Změna neinstaluje globální aliasy.
- Kompletní spouštěč konkrétních příkladů článku v public i interní verzi.
- Samostatný opakovaný export uložených článkových výsledků bez nového výpočtu.
- Standardní MATLAB help pro uživatelská API, metody, správu instalace,
  spouštěče, testy a exportéry; HTML a PDF manuály v obou distribucích.
- Společný interní startup helper pro existující qstab a qellipsoid,
  s kontrolou výběru zdrojů a obnovením původní path při chybě.

Stávající qstab, qfiles, @qpol, @mquaternion, @qpolfamily a @qss se používají
z Michaelovy instalace. Nový ZIP jejich zdroje neobsahuje ani nenahrazuje.

## Skutečně provedené pomocné testy

| Oblast | Prošlo | Selhalo | Přeskočeno / omezení |
|---|---:|---:|---|
| Veřejná hlavní regrese | 43 | 0 | 1: nativní MathWorks quaternion |
| Dosavadní interní sada | 27 | 0 | 35: skutečné nativní objekty |
| Nová samostatná třída | 9 | 0 | 5: skutečné objekty a jejich soužití |
| Interní součet | 36 | 0 | 40; nativní přijetí zůstává otevřené |
| Výukové public skripty P01–P08 | 8 | 0 | Bez přeskočení |
| Konkrétní příklady článku E01–E10 | 10 | 0 | 76/76 numerických kontrol |
| Rozhraní článkového spouštěče | 13 | 0 | Bez přeskočení |
| Základní opakovaný export článku | 7 | 0 | Bez numerické závislosti qstab |
| Hraniční případy článkového exportu | 9 | 0 | ZIP-adresář, přenesené Windows cesty |
| Původní public/interní exportéry po opravě | 6 | 0 | Dva úplné exporty a odmítnutí ZIP-adresáře |

Interní runner nově skládá 62 původních a 14 třídních testů. Úspěšný nový
nativní běh má tedy očekávaný výsledek **76/0/0**. Jde o jinou sadu než 76
skalárních kontrol článku. Článkový běh navíc v MATLABu ověří 17 rodinných
objektů, 17 nominálních qpol a 110 generátorů qpol. Tyto převody se zde
nepovažují za dokončené.

Public hlavní runner dokončil i dosavadní článek, jeho křivky a sedmisouborový
export. Interní pomocný runner uložil čtyřsouborový diagnostický export se
správným stavem čekající nativní integrace. Nehlásil neprovedené nativní příklady
jako úspěšné. Pozdější exporty obou checkpointů zachovaly původní MAT bajtově.

## Článek a nezávislé reference

Použit je přesně zdroj `qB04_TAC_v4.tex`, **60 289 bajtů**, SHA-256:

`2161a69813fece16d9fe35f32c352fcab1bcd606401d76723735c02f6e162450`

Název: *Robust Hurwitz Stability of Quaternionic Polynomial Families from
Finitely Many Value Ellipsoids*.

Katalog pokrývá opačné polarizace, izotropní jednotkovou kouli, korelace
neviditelné na hranici, tetraedrický návrh a jeho hodnosti, šum s kladnou dolní
mezí tvaru, příklad nespojitosti rezervy, doslovnou tabulku zpětnovazebního
modelu, kritické fyzikální zisky a ostré chyby z obou interpolačních dodatků.
Obsahuje všechny tři obrázky článku i další dva diagnostické obrázky.

Pokrytí a vzorce byly samostatně zkontrolovány proti zdroji článku. Hlavní
reference používají doslovná data, explicitní identity, nezávislé Hamiltonovo
násobení a Routhův determinant. Analytické reference a nové floating-point
výsledky jsou označeny odlišně. Numerický běh není vydáván za nový důkaz
obecných vět ani za obecný přesný certifikát stability.

## Export a zachování původu

Úplný článkový export má **24 souborů**: MAT, JSON, TXT, exportní záznam,
deset CSV a pět dvojic PNG/PDF. Katalog bez argumentů nepočítá a nic neukládá.
Opakovaný běh s výchozím cílem zvolí nový výstupní adresář. Výslovný cíl musí
být nový nebo prázdný.

Samostatný článkový exportér čte uložené obyčejné hodnoty, kopíruje MAT
bajtově a používá uložené obrázky. Nespouští solver, testy, import qpol ani
nové vykreslování. Aktuální identita exportéru je oddělená od verze a stavu
uloženého experimentu. Chybějící PDF vedlo k neúplnému stavu a diagnostickému
ZIPu, nikoli k falešnému úspěchu. Přenesené cesty Windows byly ověřeny na
Linuxu s obrázky uloženými vedle MAT.

Opraven byl také konkrétní případ, kdy v místě cílového ZIPu existuje adresář.
Spouštěče/exportéry jej rozpoznají; za úspěšný výstup se považuje soubor ZIP.
Oprava původních exportérů byla zkoušena přímo z uložených výsledků, bez
opakování numeriky a bez dostupného qstab. Path, RNG a pracovní adresář se
během těchto exportů nezměnily.

## Kód a dokumentace

Všech **42 souborů** veřejného `+qellipsoid` a interního `core/+qellipsoid`
je bajtově identických. Matematická implementace se proti základu nezměnila:
změny komentářů jsou help texty; `about.m` mění údaje o vydání. Dosavadní
interní namespace včetně kompatibilní třídy má rovněž nezměněné výkonné řádky
mimo metadata `about`. Změny spouštěčů, setupů, exportu a manifestů jsou
samostatně zaznamenané ve strojovém auditu. Žádný původní MATLAB soubor nebyl
odstraněn.

Interní PDF má **84 stran**, veřejné PDF **57 stran**.
Obě PDF mají vyhledatelný text a záložky; jsou přiloženy i HTML, zdrojový
Markdown, ilustrace, MATLAB info.xml/helptoc.xml a postup znovusestavení.
Referenční části zahrnují 15 funkcí public jádra, 23 interních namespace
funkcí, konstruktor a 17 metod nové třídy a všechny administrativní vstupy.
Přiloženo je osm public a osm interních výukových skriptů. Public skripty
byly provedeny; nativní skripty vyžadují skutečné uživatelovy třídy.

Kontrola HTML/CSS/obrázků/TOC nenašla neexistující místní cíle. HTML nevyžaduje
externí JavaScript a vzorce obsahuje jako MathML. Kontrola PDF nenašla text
mimo bezpečné okraje a reprezentativní stránky i ilustrace byly vizuálně
prohlédnuty. Funkce pro otevření dokumentace byly zkoušeny v režimu vrácení
cest bez otevření okna; path, RNG a pracovní adresář zůstaly stejné.

## Co má následovat v nativním MATLABu

Postup je v `qellipsoid_rc4_pokyny.md` a interním `CTI_ME.txt`. V novém
sezení INTERNAL připojit instalaci, ověřit verzi rc.4 a spustit:

```matlab
R = run_qellipsoid_toolbox('Plots',true);
A = run_qellipsoid_toolbox_paper('all','Plots',true);
```

Vyhodnotit oba výsledky včetně exportu a vrátit oba výsledkové ZIPy. Samostatný
public kandidát se zkouší ve větvi PUBLIC pomocí `run_qellipsoid_public` a
`run_qellipsoid_paper`. Zde nebyl proveden nový zápis na GitHub ani Zenodo.
