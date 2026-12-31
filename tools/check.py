"""Static consistency and relative-link checks. No game, credentials or network required."""
import re
from pathlib import Path
import tomllib
import xml.etree.ElementTree as ET

root = Path(__file__).resolve().parents[1]
core = root/'source/addons/core'
mission = root/'missions/SLPO_Drill.Altis'


def read(p):
    return p.read_text(encoding='utf-8-sig')


def require(ok, reason):
    if not ok:
        raise ValueError(reason)


v = tomllib.loads(read(root/'source/.hemtt/project.toml'))['version']
numbers = [v[k] for k in ('major', 'minor', 'patch', 'build')]
version = '.'.join(map(str, numbers))
cfg = read(core/'config.cpp')
require(f'versionStr = "{version}"' in cfg, 'Patch version mismatch')
require('versionAr[] = {' + ','.join(map(str, numbers)) + '}' in cfg, 'Version array')
label = re.search(r'slpoBuild = "([^"]+)";', cfg).group(1)
for p in [root/'source/mod.cpp', mission/'mission.sqm', mission/'description.ext']:
    require(label in read(p), f'Identity mismatch in {p.name}')
require(read(core/'$PBOPREFIX$').strip() == r'x\slpo\addons\core', 'Virtual prefix')
functions = {p.stem[3:]: read(p) for p in (core/'functions').glob('fn_*.sqf')}
text = '\n'.join(functions.values())
for name in functions:
    require(re.search(r'class '+re.escape(name)+r'\s*\{', cfg), name)
require(set(re.findall(r'SLPO_fnc_(\w+)', text)) <= set(functions), 'Undefined function')
keys = {x.get('ID') for x in ET.parse(core/'stringtable.xml').findall('.//Key') if x.findtext('English')}
require(set(re.findall(r'"(STR_SLPO_\w+)"', text)) <= keys, 'Missing English text')
options = re.findall(r'\["(SLPO_\w+)","(?:LIST|EDITBOX|CHECKBOX|SLIDER)"', text)
bindings = re.findall(r'\[_title,"(SLPO_\w+)",', functions['settings'])
admin = read(root/'docs/Administration.md')
require(len(set(options)) == 22 and len(set(bindings)) == 4, 'Check settings and bindings')
for name in options+bindings:
    require(f'`{name}`' in admin, name)
compat = read(root/'docs/Compatibility.md')
pairs = re.findall(r'\["(J_e_J_backpack_\w+)","(J_e_J_parachute_\w+)"\]', functions['mains'])
require(len(pairs) == 6, 'Review main provider coverage')
for pack, wing in pairs:
    require(pack in compat and wing in compat and pack in read(mission/'init.sqf'), pack)
for page in [*root.glob('*.md'), *(root/'docs').glob('*.md')]:
    for link in re.findall(r'\]\(([^)]+)\)', read(page)):
        target = link.split('#', 1)[0]
        if '#' in link and not target.startswith('https://'):
            dest = (page.parent / target).resolve() if target else page.resolve()
            require(dest.is_relative_to(root) and dest.is_file(), f'{page.name}: {link}')
            anchor = link.partition('#')[2]
            heads = re.findall(r'^#+\s+(.+)$', read(dest), re.M)
            slugs = {re.sub(r'[^\w -]', '', h.lower()).replace(' ', '-') for h in heads}
            require(anchor in slugs, f'{page.name}: {link}')
        if target and not target.startswith('https://'):
            path = (page.parent/target).resolve()
            require(path.is_relative_to(root) and path.exists(), f'{page.name}: {target}')
            for part in path.relative_to(root).parts[::-1]:
                require(part in {p.name for p in path.parent.iterdir()}, f'Check exact case: {target}')
                path = path.parent
ids = re.findall(r'^\| (\d+) \|', read(root/'ROADMAP.md'), re.M)
require(list(map(int, ids)) == list(range(1, 26)), 'Roadmap sequence')
print(label, version, len(functions), 'functions,', len(options), 'settings,',
      len(bindings), 'bindings,', len(pairs), 'JH mappings, links and roadmap OK')
