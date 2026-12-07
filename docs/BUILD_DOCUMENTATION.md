# Rebuild the complete documentation

Users read the supplied HTML/PDF and MATLAB help without installing any
documentation tools. Maintainers need Python 3, Pandoc, XeLaTeX, Latin Modern
and DejaVu Sans/Mono fonts. The command can be run from any working folder:

```sh
python /absolute/path/to/package/docs/build_documentation.py
```

The script reads `GUIDE.md` and all supported function, class-method and
example help blocks, then writes `MANUAL.md`, `HELP_INDEX.json`, `index.html`
`helptoc.xml` and the package PDF. The local `inline_breaks.lua` filter keeps long MATLAB identifiers and paths inside PDF margins without changing their text. The internal package also requires its sibling
`@qellipsoidfamily` source when rebuilding. Source-only generation is:

```sh
python /absolute/path/to/package/docs/build_documentation.py --source-only
```

Change MATLAB help at its source, and narrative prose in `GUIDE.md`.
`MANUAL.md` is the complete, editable generated deliverable, but editing
only its reference would diverge from `help` and is overwritten on rebuild.
HTML uses local CSS, images and embedded MathML; no remote JavaScript is
needed. PDF has embedded fonts, searchable text and bookmarks.

After rebuilding, verify local links and source/help hashes, inspect the PDF
pages (including tables, long method names, code blocks and figures), and
refresh the package manifest. Keep historical numerical evidence tied to
its original runtime and source version. Rendering docs is not a native
MATLAB solver test.
