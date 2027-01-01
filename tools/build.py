"""Build from source on Windows. Requires Python 3.11+, Git, HEMTT and Arma 3 Tools."""
from pathlib import Path
import argparse
import hashlib
import json
import os
import shutil
import subprocess
import tempfile
import tomllib

ROOT = Path(__file__).resolve().parents[1]
DRILL = 'SLPO_Drill.Altis'


def sha(path):
    with path.open('rb') as stream:
        return hashlib.file_digest(stream, 'sha256').hexdigest()


def inventory(folder):
    result = {}
    for f in sorted(folder.rglob('*')):
        if f.is_symlink() or getattr(f, 'is_junction', lambda: False)():
            raise ValueError(f'Unexpected link: {f}')
        if f.is_file():
            result[f.relative_to(folder).as_posix()] = sha(f)
    return result


def build():
    cli = argparse.ArgumentParser(description=__doc__)
    cli.add_argument('--hemtt', default=os.getenv('HEMTT') or shutil.which('hemtt'))
    cli.add_argument('--tools', default=os.getenv('ARMA3_TOOLS'))
    cli.add_argument('--name', help='New directory name below dist (defaults to version)')
    args = cli.parse_args()
    if not args.hemtt or not args.tools:
        cli.error('Provide --hemtt and --tools, or set HEMTT and ARMA3_TOOLS')
    hemtt = Path(args.hemtt).resolve(strict=True)
    tools = Path(args.tools).resolve(strict=True)
    bank = (tools/'FileBank/FileBank.exe').resolve(strict=True)
    binarize = (tools/'Binarize/binarize_x64.exe').resolve(strict=True)
    env = dict(os.environ, HEMTT_BINARIZE_PATH=str(binarize.parent))
    source = ROOT/'source'
    mission = ROOT/'missions'/DRILL
    version = tomllib.loads((source/'.hemtt/project.toml').read_text(encoding='utf8'))['version']
    label = '.'.join(str(version[k]) for k in ('major', 'minor', 'patch', 'build'))
    name = args.name or label
    if not name or name in ('.', '..') or not all(c.isalnum() or c in '._-' for c in name):
        cli.error('Choose a simple name such as local-1')
    dist = ROOT/'dist'/name
    if dist.exists() or dist.resolve() != dist:
        cli.error('Use a new --name and a regular dist directory')
    inputs = inventory(source)
    drill_inputs = inventory(mission)
    if set(drill_inputs) != {'description.ext', 'init.sqf', 'mission.sqm'}:
        raise ValueError('Unexpected mission inputs')
    for filename in inputs:
        path = Path(filename)
        if filename not in ('.hemtt/project.toml', 'mod.cpp', 'addons/core/$PBOPREFIX$') and (
                not filename.startswith('addons/core/') or path.suffix.lower() not in
                ('.sqf', '.cpp', '.hpp', '.xml', '.rtm', '.p3d', '.paa', '.rvmat', '.ogg')):
            raise ValueError(f'Review unexpected source file {filename}')
    scratch = ROOT/'.build'
    if scratch.resolve() != scratch:
        raise ValueError('Use a regular staging directory')
    scratch.mkdir(exist_ok=True)
    # An isolated, empty Git parent prevents embedding the checkout's commit hash.
    job = Path(tempfile.mkdtemp(dir=scratch))
    print(f'Stage: {job}', flush=True)

    def run(*argv, cwd=job):
        subprocess.run(argv, cwd=cwd, env=env, check=True)

    run('git', 'init', '-q', '-b', 'main')
    stage = shutil.copytree(source, job/'source')
    drill = shutil.copytree(mission, job/DRILL)
    if inventory(stage) != inputs or inventory(drill) != drill_inputs:
        raise ValueError('Inputs changed during staging')
    run(hemtt, '--no-color', 'check', cwd=stage)
    run(hemtt, '--no-color', 'build', cwd=stage)
    payload = job/'payload'
    mod = shutil.copytree(stage/'.hemttout/build', payload/'@staticline')
    if set(inventory(mod)) != {'addons/slpo_core.pbo', 'mod.cpp'}:
        raise ValueError('Unexpected mod output')
    mp = payload/'MPMissions'
    mp.mkdir()
    for f in drill.iterdir():
        os.utime(f, (946684800, 946684800))
    run(bank, '-dst', mp, '-property', 'prefix='+DRILL, drill)
    for pbo in [mod/'addons/slpo_core.pbo', mp/(DRILL+'.pbo')]:
        run(hemtt, 'utils', 'pbo', 'inspect', pbo)
    manifest = dict(version=label, source=inputs, mission=drill_inputs, files=inventory(payload),
                    tools={p.name: sha(p) for p in (hemtt, bank, binarize)})
    if len(manifest['files']) != 3:
        raise ValueError('Unexpected payload')
    shutil.copytree(payload, dist)
    if inventory(dist) != manifest['files']:
        raise ValueError('Copy verification failed')
    (dist/'manifest.json').write_text(json.dumps(manifest, indent=2)+'\n', encoding='utf8')
    print(f'Unsigned development build: {dist}')


if __name__ == '__main__':
    build()
