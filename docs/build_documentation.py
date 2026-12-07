#!/usr/bin/env python3
"""Build the complete manual from GUIDE.md and the installed MATLAB help.

Run this file from anywhere.  In a distribution it lives in docs/; during
release assembly supply --root PATH.  Python 3, Pandoc and XeLaTeX are build
dependencies only; MATLAB users read the prebuilt HTML/PDF without them.
"""
from __future__ import annotations

import argparse
import hashlib
import json
import re
import subprocess
import textwrap
from pathlib import Path
from xml.etree import ElementTree as ET
from html.parser import HTMLParser


def help_after(lines, index):
    """Take exactly the contiguous MATLAB comment block after a declaration."""
    values = []
    while index < len(lines) and lines[index].lstrip().startswith('%'):
        value = lines[index].lstrip()[1:]
        if value.startswith(' '):
            value = value[1:]
        values.append(value)
        index += 1
    return '\n'.join(values).rstrip()


def declarations(file):
    lines = file.read_text(encoding='utf-8-sig').splitlines()
    found = []
    for i, line in enumerate(lines):
        m = re.match(r'^\s*(function|classdef)\s+(.*)', line)
        if not m:
            continue
        decl, j = m.group(2), i
        while decl.rstrip().endswith('...') and j+1 < len(lines):
            j += 1
            decl = decl.rstrip()[:-3] + lines[j].strip()
        if m.group(1) == 'classdef':
            name = re.sub(r'^\([^)]*\)\s*', '', decl).split()[0]
        else:
            if '=' in decl:
                decl = decl.split('=', 1)[1]
            name = re.match(r'\s*([\w.]+)', decl).group(1)
        found.append(dict(name=name, kind=m.group(1), help=help_after(lines,j+1)))
    if not found:
        found.append(dict(name=file.stem, kind='script', help=help_after(lines,0)))
    return found


def write_help_toc(docs,internal):
    class Headings(HTMLParser):
        def __init__(self):
            super().__init__();self.items=[];self.current=None
        def handle_starttag(self,tag,attrs):
            attrs=dict(attrs)
            if tag in ('h1','h2') and 'id' in attrs:
                self.current=[tag,attrs['id'],'']
        def handle_data(self,data):
            if self.current is not None:self.current[2]+=data
        def handle_endtag(self,tag):
            if self.current is not None and tag==self.current[0]:
                self.items.append(self.current);self.current=None
    parsed=Headings();parsed.feed((docs/'index.html').read_text(encoding='utf-8'))
    toc=ET.Element('toc',version='2.0')
    top=ET.SubElement(toc,'tocitem',target='index.html')
    top.text='qellipsoid '+('internal' if internal else 'public')+' manual'
    chapter=None
    for tag,anchor,title in parsed.items:
        label=re.sub(r'^\d+(?:\.\d+)*\s+','',title).strip()
        if tag=='h1':
            chapter=ET.SubElement(top,'tocitem',target='index.html#'+anchor)
            chapter.text=label
        elif chapter is not None:
            item=ET.SubElement(chapter,'tocitem',target='index.html#'+anchor)
            item.text=label
    item=ET.SubElement(toc,'tocitem',target='qellipsoid_toolbox_manual.pdf' if internal else 'qellipsoid_manual.pdf')
    item.text='PDF manual'
    ET.indent(toc,space='  ')
    ET.ElementTree(toc).write(docs/'helptoc.xml',encoding='utf-8',xml_declaration=True)


def inventory(root):
    internal = (root/'+qellipsoidtbx').is_dir()
    groups = []
    if internal:
        groups.append(('Native family class reference', [root.parent/'@qellipsoidfamily/qellipsoidfamily.m'], ''))
        groups.append(('Qualified family class reference', [root/'+qellipsoidtbx/EllipsoidFamily.m'], 'qellipsoidtbx.'))
        groups.append(('Internal namespace reference', sorted((root/'+qellipsoidtbx').glob('*.m')), 'qellipsoidtbx.'))
    core = root/'core/+qellipsoid' if internal else root/'+qellipsoid'
    groups.append(('Public numerical namespace reference', sorted(core.glob('*.m')), 'qellipsoid.'))
    groups.append(('Administrative and diagnostic reference', sorted(root.glob('*.m')) + sorted((root/'tests').glob('*.m')), ''))
    groups.append(('Example function reference', sorted((root/'examples').glob('*.m')), ''))
    groups.append(('Teaching script reference', sorted((root/'docs/examples').glob('*.m')) + sorted((root/'examples/paper').glob('*.m')), ''))
    entries, seen = [], set()
    for group, files, prefix in groups:
        for file in files:
            if file.stem == 'Contents' or not file.exists():
                continue
            decls = declarations(file)
            is_class = decls[0]['kind'] == 'classdef'
            if group == 'Internal namespace reference' and is_class:
                continue
            if is_class:
                cname = prefix + decls[0]['name']
                selected = [dict(decls[0],name=cname)]
                for d in decls[1:]:
                    # The two shipped value classes have no private methods;
                    # accessors and file-local helpers are implementation only.
                    if d['name'] == decls[0]['name'] or d['name'].startswith(('get.','set.','local')):
                        continue
                    selected.append(dict(d,name=cname+'.'+d['name']))
                # Public dependent properties are documented at their own
                # declarations, not at implementation-only get.Property code.
                lines = file.read_text(encoding='utf-8-sig').splitlines()
                public_properties = False
                i = 0
                while i < len(lines):
                    line = lines[i].strip()
                    if line.startswith('properties'):
                        public_properties = not bool(re.search(r'(?<!Set)Access\s*=\s*private',line))
                    elif public_properties and line == 'end':
                        public_properties = False
                    elif public_properties and line.startswith('%'):
                        ph = help_after(lines,i)
                        j = i
                        while j < len(lines) and lines[j].lstrip().startswith('%'):
                            j += 1
                        if j < len(lines) and re.fullmatch(r'\s*[A-Za-z]\w*\s*',lines[j]):
                            selected.append(dict(name=cname+'.'+lines[j].strip(),kind='property',help=ph,
                                                 propertyEntry=True))
                        i = j
                    i += 1
            else:
                selected = [dict(decls[0],name=prefix+file.stem)]
            for d in selected:
                if d['name'] in seen:
                    raise ValueError('Duplicate help identity: '+d['name'])
                seen.add(d['name'])
                rel = str(file.relative_to(root)) if file.is_relative_to(root) else '../'+str(file.relative_to(root.parent))
                entry_group = 'Read-only family property reference' if d.get('propertyEntry') else group
                entries.append(dict(d,group=entry_group,source=rel,
                    sha256=hashlib.sha256(file.read_bytes()).hexdigest()))
    return entries


def build(root, render=True):
    root = root.resolve()
    docs = root/'docs'
    internal = (root/'+qellipsoidtbx').is_dir()
    entries = inventory(root)
    for entry in entries:
        if not entry['help']:
            raise ValueError('Missing MATLAB help: '+entry['name'])
    intro = (
        'The following entries are extracted directly from the delivered MATLAB '
        'help comments. Code examples, option defaults and output meanings '
        'therefore share one source with `help`. '
        'Implementation helpers in `private` and `+internal`, local functions and '
        'property accessors are not additional supported calling interfaces.\n\n'
        'Use the PDF bookmarks or the linked HTML contents to jump to a name. '
        '`docs/HELP_INDEX.json` lists every reference entry '
        'and the SHA-256 of its MATLAB source.\n')
    if internal:
        intro += ('\nThis chapter starts with the native `qellipsoidfamily` class. '
                  'The following chapters include the qualified class, all14 '
                  'read-only properties, wrappers and the common public core. '
                  'Each class has its own complete method reference.\n'.replace('all14','all 14'))
    else:
        intro += ('\nThis chapter documents the `qellipsoid` numerical namespace '
                  'with ordinary coefficient structures and numeric report data. '
                  'No personal family class is required. Administrative functions '
                  'and executable examples follow in their own chapters.\n')
    chunks = [(docs/'GUIDE.md').read_text(encoding='utf-8').rstrip()]
    current = None
    for entry in entries:
        if entry['group'] != current:
            first = current is None
            current = entry['group']
            chunks.append('\n# Function reference\n\n'+intro if first else '\n# '+current+'\n')
        chunks.append('\n## '+entry['name']+'\n\n'
                      'Source: `'+entry['source']+'`.\n\n'
                      '```text\n'+entry['help']+'\n```\n')
    (docs/'MANUAL.md').write_text('\n'.join(chunks),encoding='utf-8')
    output = {'schema':'qellipsoid.help-index.1','entryCount':len(entries),
              'scope':'Supported file entrypoints, class methods/properties and example scripts; excludes implementation-only helpers.',
              'entries':[{k:v for k,v in e.items() if k!='help'} | {
                  'helpSha256':hashlib.sha256(e['help'].encode()).hexdigest(),
                  'hasExample':bool(re.search(r'(?im)^\s*examples?\b',e['help'])),
                  'hasSeeAlso':bool(re.search(r'(?im)^\s*see also\b',e['help']))
              } for e in entries]}
    (docs/'HELP_INDEX.json').write_text(json.dumps(output,indent=2,ensure_ascii=False)+'\n',encoding='utf-8')
    if render:
        common = ['pandoc','MANUAL.md','--from=markdown+tex_math_single_backslash',
                  '--standalone','--toc','--toc-depth=2','--number-sections']
        subprocess.run(common+['--mathml','--css=manual.css','-o','index.html'],cwd=docs,check=True)
        write_help_toc(docs,internal)
        pdf = 'qellipsoid_toolbox_manual.pdf' if internal else 'qellipsoid_manual.pdf'
        subprocess.run(common+['--top-level-division=chapter','--pdf-engine=xelatex',
            '-V','documentclass=report','-V','fontsize=11pt','-V','papersize=a4',
            '-V','geometry:margin=21mm','-V','mainfont=Latin Modern Roman',
            '-V','sansfont=DejaVu Sans','-V','monofont=DejaVu Sans Mono',
            '-V','monofontoptions=Scale=1.0','--lua-filter=inline_breaks.lua',
            '--include-in-header=manual_header.tex','-o',pdf],cwd=docs,check=True)
    return output


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--root',type=Path,default=Path(__file__).resolve().parent.parent)
    parser.add_argument('--source-only',action='store_true',help='Regenerate MANUAL.md and HELP_INDEX.json without Pandoc/XeLaTeX.')
    args = parser.parse_args()
    result = build(args.root,not args.source_only)
    print(json.dumps({'entryCount':result['entryCount'],'root':str(args.root.resolve())}))
