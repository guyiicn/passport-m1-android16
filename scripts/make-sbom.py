#!/usr/bin/env python3
"""Generate SBOM.spdx.json (SPDX 2.3) for a Passport-M1 release.

Reads the pinned manifest, the upstream lock, the prebuilt SOURCES.md tables and the patch files,
so the SBOM is produced from the same files the build uses, not written by hand.

Usage: scripts/make-sbom.py --repo . --release v0.1.0-test --images SHA256SUMS --out SBOM.spdx.json
"""
import argparse, hashlib, json, re, sys, uuid
import xml.etree.ElementTree as ET
from datetime import datetime, timezone
from pathlib import Path

def sha256(p):
    h = hashlib.sha256()
    with open(p, 'rb') as f:
        for b in iter(lambda: f.read(1 << 20), b''):
            h.update(b)
    return h.hexdigest()

def spdx_id(s):
    return 'SPDXRef-' + re.sub(r'[^A-Za-z0-9.-]', '-', s)[:200]

def table_rows(md):
    rows, header = [], None
    for line in md.splitlines():
        if not line.startswith('|') or set(line) <= set('|- '):
            continue
        cells = [c.strip() for c in line.strip('|').split('|')]
        if header is None:
            header = [c.lower() for c in cells]
            continue
        rows.append(dict(zip(header, cells)))
    return rows

def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--repo', default='.')
    ap.add_argument('--release', required=True)
    ap.add_argument('--images', help='SHA256SUMS of the output images (optional)')
    ap.add_argument('--out', default='SBOM.spdx.json')
    a = ap.parse_args()
    repo = Path(a.repo)
    pkgs, rels = [], []

    def add(name, version, download, license_, checksum=None, comment=None, supplier=None):
        p = {'name': name, 'SPDXID': spdx_id(f'{name}-{version}'), 'versionInfo': version,
             'downloadLocation': download or 'NOASSERTION', 'licenseConcluded': 'NOASSERTION',
             'licenseDeclared': license_ or 'NOASSERTION', 'copyrightText': 'NOASSERTION',
             'filesAnalyzed': False}
        if checksum:
            p['checksums'] = [{'algorithm': 'SHA256', 'checksumValue': checksum}]
        if comment:
            p['comment'] = comment
        if supplier:
            p['supplier'] = supplier
        pkgs.append(p)
        rels.append({'spdxElementId': 'SPDXRef-DOCUMENT', 'relationshipType': 'DESCRIBES',
                     'relatedSpdxElement': p['SPDXID']})

    # 1. Source manifest projects
    lock = json.loads((repo / 'manifests/upstream-lock.json').read_text())
    root = ET.parse(repo / 'manifests/passport-m1.xml').getroot()
    # fetch=".." is relative to the crDroid manifest URL (https://github.com/crdroidandroid/android),
    # which repo resolves to https://github.com (checked against a synced tree).
    remotes = {r.get('name'): ('https://github.com' if r.get('fetch') == '..' else r.get('fetch').rstrip('/'))
               for r in root.iter('remote')}
    default_remote = (root.find('default').get('remote') if root.find('default') is not None else None)
    for pr in root.iter('project'):
        remote = pr.get('remote') or default_remote
        base = remotes.get(remote, '')
        url = f"git+{base}/{pr.get('name')}@{pr.get('revision')}" if base.startswith('http') else 'NOASSERTION'
        add(pr.get('path') or pr.get('name'), pr.get('revision'), url, None,
            comment='Android source project pinned by manifests/passport-m1.xml')
    for key in ('LineageOS_gsi', 'device/phh/treble'):
        e = lock[key]
        add(key, e['commit'], f"git+{e['url']}@{e['commit']}", None, comment=e.get('note'))

    # 2. Patches
    for p in sorted((repo / 'patches').glob('*/*.patch')):
        add(f'patch/{p.parent.name}/{p.name}', sha256(p)[:16], 'NOASSERTION', None, sha256(p),
            comment='patch file applied by the build pipeline')

    # 3. Prebuilt apps
    for src in sorted((repo / 'device/passport/m1/prebuilt').glob('*/SOURCES.md')):
        for r in table_rows(src.read_text()):
            if not r.get('file', '').endswith('.apk'):
                continue
            m = re.search(r'https://\S+', r.get('source code') or r.get('source') or '')
            add(r['package'], r['version'], m.group(0) if m else 'NOASSERTION',
                re.sub(r'\s*\(.*', '', r.get('license', '')) or None, r.get('sha256'),
                comment=f"signer sha256 {r.get('signer sha256', 'NOASSERTION')}; file {r['file']}")
    add('me.weishu.kernelsu', 'v3.3.1-64-g6e2a78db (32744)',
        'git+https://github.com/tiann/KernelSU@6e2a78db', 'GPL-3.0-only',
        '2ec0974e678e9175603cb30d889873867d9d92b3ccbbdc579ec0a2f67ef8e683',
        comment='signer sha256 c371061b19d8c7d7d6133c6a9bafe198fa944e50c1b31c9d8daa8d7f1fc2d2d6; '
                'CI build, GitHub Actions run 46333504883; ksud/libadbroot extracted from it')

    # 4. Kernel
    add('passport-m1-kernel', '4.19.321+ fb19',
        'git+https://github.com/xiaomi-mediatek-devs/android_kernel_xiaomi_mt6877@e01b96d7bb9312eb87f88d0fba118c26a0fc3484',
        'GPL-2.0-only', 'c86120c87cfd68306198437e688e670f82df040cd1ac4c9ead862a6fc1a90197',
        comment='Image.gz; base commit + Passport changes (passport-m1-kernel repo); '
                '.config 06216e3fb27d71705abd4877173e42a16fa8e0a31b9dbb83f40cefd2c777e6e3; '
                'toolchain Android clang 12.0.5 r416183b')
    add('KernelSU-kernel', '078583bef7ff723796f81fa46b073b5f33322fa4',
        'git+https://github.com/rsuntk/KernelSU@078583bef7ff723796f81fa46b073b5f33322fa4', 'GPL-2.0-only')

    # 5. Not built from source, not distributed
    for name in ('vendor_a (stock)', 'system_b (stock)', 'boot ramdisk (stock)'):
        add(name, 'new-M1 factory', 'NOASSERTION', 'NOASSERTION',
            comment='stock component inside the output images; not distributed')

    # 6. Output images
    if a.images:
        for line in Path(a.images).read_text().split('\n'):
            if line.strip():
                h, f = line.split(None, 1)
                add(f'image/{f.strip()}', a.release, 'NOASSERTION', 'NOASSERTION', h,
                    comment='output image; not distributed with a source-only release')

    doc = {'spdxVersion': 'SPDX-2.3', 'dataLicense': 'CC0-1.0', 'SPDXID': 'SPDXRef-DOCUMENT',
           'name': f'passport-m1-android16-{a.release}',
           'documentNamespace': f'https://spdx.org/spdxdocs/passport-m1-android16-{a.release}-{uuid.uuid4()}',
           'creationInfo': {'created': datetime.now(timezone.utc).strftime('%Y-%m-%dT%H:%M:%SZ'),
                            'creators': ['Tool: passport-m1 make-sbom.py']},
           'packages': pkgs, 'relationships': rels}
    Path(a.out).write_text(json.dumps(doc, indent=1) + '\n')
    print(f'{a.out}: {len(pkgs)} packages', file=sys.stderr)

if __name__ == '__main__':
    main()
