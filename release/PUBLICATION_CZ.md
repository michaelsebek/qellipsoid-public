# qellipsoid public 0.1.1: vydání na GitHubu a Zenodu

Připraveno 7. prosince 2026 po přijetí obou nových nativních PUBLIC archivů.
Výpočtová implementace kandidáta 0.1.1-rc.2 prošla 44/44 regresními testy
a samostatnou sadou E01-E10 se 76 dílčími kontrolami, včetně obrázků a exportů.
Finální 0.1.1 upravuje pouze metadata a public dokumentaci.

## 1. Co je připraveno

| Soubor nebo adresář | Použití |
|---|---|
| `qellipsoid_public_0_1_1.zip` | Úplný instalační balíček pro uživatele; jeden kořen `qellipsoid_public`. |
| `qellipsoid_manual.pdf` | Stejný hotový manuál jako uvnitř instalačního ZIPu. |
| `repo/` v publikační sadě | Obsah určený přímo do kořene samostatného repozitáře. |
| `assets/` v publikační sadě | Instalační ZIP a manuál jako přílohy GitHub release. |
| `metadata/` v publikační sadě | Citační soubor, Zenodo JSON, anglické popisy a poznámky k vydání. |
| `SHA256SUMS.txt` v publikační sadě | Kontrolní součty instalačního ZIPu a PDF v `assets/`. |

Původní nativní výsledkové ZIPy jsou již uvnitř softwarového balíčku v
`verification/native_20261207`. Obsahují skutečně testovanou verzi rc.2;
nejsou přepsané na 0.1.1. Porovnání zdrojů dokládá, že se při finálním
zabalení nezměnily numerické funkce, testovací těla ani exportéry.

## 2. Doporučený postup: GitHub release propojený se Zenodem

Použijeme samostatný software qellipsoid. Navržený název repozitáře je
`qellipsoid-public` pod účtem `michaelsebek`. Pokud už takový repozitář nebo
Zenodo záznam existuje, nejprve ověř jeho skutečnou adresu a pokračuj v něm.
Tyto připravené soubory netvrdí, že byl repozitář založen nebo přidělen DOI.

### A. Připrav repozitář

1. Založ nebo otevři samostatný veřejný repozitář qellipsoid.
2. Do jeho kořene vlož **obsah složky `repo/`** z publikační sady.
   Soubor `qellipsoid_setup.m`, složka `+qellipsoid`, `README.md`, `LICENSE`,
   `CITATION.cff` a `.zenodo.json` mají být přímo v kořeni repozitáře.
   Pro celý strom použij Git nebo GitHub Desktop; zachovej i soubory
   začínající tečkou. Nezakládej nad tím další vnořený adresář `repo`.
3. Použij popis repozitáře:

   ```text
   MATLAB toolbox for correlated ellipsoidal uncertainty, value-set reconstruction and robust Hurwitz stability of quaternionic polynomial families.
   ```

4. Vhodná témata: `matlab`, `quaternions`, `robust-control`,
   `robust-stability`, `uncertainty`, `ellipsoids`.
5. Commitni přesný připravený strom. Instalace závislosti qstab zůstává
   samostatná; její repozitář se tímto vydáním nemění.

### B. Zapni archivaci repozitáře v Zenodu

Ještě **před publikováním GitHub release** otevři v Zenodu nabídku profilu
→ GitHub. Je-li třeba, propoj účet GitHub a zvol **Sync now**. U repozitáře
qellipsoid zapni přepínač propojení.

Zenodo pak archivuje nová vydání propojeného repozitáře. Při této cestě
nevytvářej navíc nezávislý ruční záznam pro stejnou verzi.

### C. Vytvoř release v GitHubu

V části **Releases → Draft a new release** použij:

| Pole | Hodnota |
|---|---|
| Tag | `v0.1.1` |
| Target | Commit obsahující přesně připravenou verzi 0.1.1 |
| Release title | `qstab Ellipsoids 0.1.1` |
| Description | Obsah `metadata/GITHUB_RELEASE_NOTES.md` |
| Assets | Oba soubory ze složky `assets/` |
| Pre-release | Nezaškrtávat |
| Latest release | Ano |

Nejprve lze uložit **Save draft**, zkontrolovat soubory a následně použít
**Publish release**. Tag ani vydané soubory později nepřepisuj kvůli
kosmetickým úpravám; další obsahové změny dostanou novou verzi.

### D. Dokonči a zkontroluj Zenodo

Po zpracování release otevři vzniklý softwarový záznam a ověř:

- vlastní název qellipsoid / qstab Ellipsoids a verzi `0.1.1`;
- autora Michael Šebek, ORCID `0000-0003-0927-2988` a MIT licenci;
- správnou vazbu na samostatný repozitář qellipsoid;
- popis skutečného nativního ověření a závislost na public qstab;
- vlastní DOI konkrétní verze a stažitelný zdrojový archiv.

GitHubem vytvořený zdrojový ZIP může mít jiné obalové jméno a ZIP metadata
než připravený instalační ZIP. Jeho soubory se porovnají proti manifestu
obsahu; příloha instalačního ZIPu musí odpovídat svému přesnému SHA-256.

## 3. Metadata jsou připravena

**Název:**

```text
qstab Ellipsoids: correlated quaternionic polynomial families and boundary reconstruction
```

**Typ:** Software. **Verze:** 0.1.1. **Licence:** MIT. **Jazyk:** English.

**Autor:** Michael Šebek; ORCID `0000-0003-0927-2988`.

**Afiliace:** Czech Technical University in Prague, Faculty of Electrical
Engineering, Department of Control Engineering.

Úplný popis je připraven v `ZENODO_DESCRIPTION.txt` a `.html`. `.zenodo.json`
obsahuje strojová metadata pro Zenodo; `CITATION.cff` podporuje citaci na
GitHubu. Oba soubory mají sjednocené označení 0.1.1. Jsou-li v repozitáři
oba, Zenodo pro archivaci používá `.zenodo.json`.

Související software: `https://github.com/michaelsebek/qstab-public`,
vztah **Requires**. Matematický rukopis se cituje odděleně; tato sada
nevymýšlí jeho DOI ani publikační status.

## 4. Jak doplnit DOI

qellipsoid je samostatný balíček a dostane vlastní DOI. DOI qstab patří
závislosti a nesmí být uveden jako DOI tohoto softwaru.

Pro citaci výsledků konkrétní verze použij **version DOI**. **Concept DOI**
označuje všechny verze daného softwarového záznamu. Nové version DOI při
dalším vydání je očekávané chování, nikoli závada.

Po automatickém přidělení DOI doplň skutečnou hodnotu do README a
`CITATION.cff` v následném metadatovém commitu. V CFF doplň také skutečnou
adresu repozitáře (`repository-code`) a datum vydání (`date-released`).
Zachovej již vydaný tag
`v0.1.1`. Do obecné `.zenodo.json` šablony pro budoucí vydání nekopíruj
natvrdo DOI staré verze. Před příštím vydáním aktualizuj verzi a citační
údaje jako celek.

Pokud je nezbytné mít DOI již uvnitř prvního vydaného ZIPu, použij místo
automatické cesty ruční koncept záznamu v Zenodu, rezervuj DOI přes
**Get a DOI now!**, doplň jej do souborů a znovu sestav manifest/ZIP před
publikováním. Pro tutéž verzi pak nevytvářej druhý automatický záznam.

## 5. Volitelná krátká kontrola místní finální instalace

Obě dlouhé sady už prošly. Po nahrazení public adresáře finální distribucí
a novém spuštění PUBLIC MATLABu stačí:

```matlab
publicRoot = ...
    'C:\Users\Michael\Documents\MATLAB\PublicQuaternionSite';
qellRoot = fullfile(publicRoot,'qellipsoid_public');
qstabRoot = fullfile(publicRoot,'qstab_public');

cd(publicRoot);
addpath(fullfile(qstabRoot,'src'));
addpath(qellRoot);
installInfo = qellipsoid_setup;
versionInfo = qellipsoid.about;

assert(strcmp(versionInfo.version,'0.1.1'));
assert(strcmp(versionInfo.nativeMATLABBaseline,'0.1.1-rc.2'));
assert(installInfo.geometryReady && installInfo.stabilityReady);
assert(~installInfo.personalClassesVisible);

docInfo = qellipsoid_doc;
assert(isfile(docInfo.html) && isfile(docInfo.pdf));
qellipsoid_doc('pdf');
```

Interní rc.5 zůstává uzavřenou samostatnou instalací; tento ZIP patří do
`PublicQuaternionSite`.

## Oficiální návody

- GitHub release: https://docs.github.com/en/repositories/releasing-projects-on-github/managing-releases-in-a-repository
- Zenodo propojení: https://help.zenodo.org/docs/vcs/enable-repository/
- Zenodo archivace release: https://help.zenodo.org/docs/vcs/archive-software/vcs-upload/
- Zenodo JSON: https://help.zenodo.org/docs/vcs/describe-software/zenodo-json/
- Rezervace DOI: https://help.zenodo.org/docs/deposit/describe-records/reserve-doi/
- Verze záznamů: https://help.zenodo.org/docs/deposit/manage-versions/
- DOI verzí: https://zenodo.org/help/versioning

Tento dokument a sada představují připravené vydání. Samotné vytvoření
repozitáře, veřejného release ani záznamu Zenodo nebylo při přípravě provedeno.
