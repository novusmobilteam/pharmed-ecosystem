#!/usr/bin/env python3
"""SWREQ / HAZ izlenebilirlik raporu (IEC 62304 §5.1.1, §7, #355).

Kodda (`lib/`) ve testlerde (`test/`) geçen `SWREQ-*` ve `HAZ-*` etiketlerini
tarar; her gereksinim için uygulandığı dosyaları, birlikte anıldığı tehlikeleri
ve onu anan testleri listeler. Test anmayan gereksinimler ayrıca sayılır.

Kullanım:
  python3 tool/compliance/trace_report.py [çıktı klasörü]   # varsayılan build/trace
Üretir: trace.md (okunur rapor), trace.csv (tablo).
"""
from __future__ import annotations

import csv
import re
import sys
from collections import defaultdict
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
SWREQ = re.compile(r'\bSWREQ-[A-Z0-9]+(?:-[A-Z0-9]+)*-\d{3}\b')
HAZ = re.compile(r'\bHAZ-\d{3}\b')
ROOTS = [ROOT / 'apps', ROOT / 'packages']
SKIP = ('.g.dart', '.freezed.dart')


def files(kind: str):
    for base in ROOTS:
        for f in base.glob(f'*/{kind}/**/*.dart'):
            if not f.name.endswith(SKIP):
                yield f


def scan(kind: str):
    req_files, haz_files, req_haz = defaultdict(set), defaultdict(set), defaultdict(set)
    for f in files(kind):
        text = f.read_text(errors='ignore')
        rel = str(f.relative_to(ROOT))
        reqs, hazs = set(SWREQ.findall(text)), set(HAZ.findall(text))
        for r in reqs:
            req_files[r].add(rel)
            req_haz[r] |= hazs
        for h in hazs:
            haz_files[h].add(rel)
    return req_files, haz_files, req_haz


def main() -> int:
    out = Path(sys.argv[1]) if len(sys.argv) > 1 else ROOT / 'build' / 'trace'
    out.mkdir(parents=True, exist_ok=True)
    code, code_haz, req_haz = scan('lib')
    tests, test_haz, _ = scan('test')
    reqs = sorted(set(code) | set(tests))
    untested = [r for r in reqs if r in code and r not in tests]
    test_only = [r for r in reqs if r not in code]

    with open(out / 'trace.csv', 'w', newline='') as fh:
        w = csv.writer(fh)
        w.writerow(['swreq', 'haz', 'code_files', 'test_files'])
        for r in reqs:
            w.writerow([r, ' '.join(sorted(req_haz.get(r, ()))), ' '.join(sorted(code.get(r, ()))),
                        ' '.join(sorted(tests.get(r, ())))])

    covered = len(code) - len(untested)
    md = [
        '# SWREQ izlenebilirlik raporu', '',
        f'- Kodda anılan gereksinim: **{len(code)}**',
        f'- Testte de anılan: **{covered}** (%{100 * covered // max(len(code), 1)})',
        f'- Testi olmayan: **{len(untested)}**',
        f'- Yalnızca testte geçen (kodda etiketi yok): **{len(test_only)}**', '',
        '## Tehlikeler (HAZ)', '',
        '| HAZ | Kod dosyası | Test dosyası |', '| --- | --- | --- |',
    ]
    for h in sorted(set(code_haz) | set(test_haz)):
        md.append(f'| {h} | {len(code_haz.get(h, ()))} | {len(test_haz.get(h, ()))} |')
    md += ['', '## Gereksinimler', '', '| SWREQ | HAZ | Kod | Test |', '| --- | --- | --- | --- |']
    for r in reqs:
        t = tests.get(r, set())
        md.append(f'| {r} | {" ".join(sorted(req_haz.get(r, ()))) or "—"} | {len(code.get(r, ()))} | '
                  f'{len(t) if t else "**yok**"} |')
    (out / 'trace.md').write_text('\n'.join(md) + '\n')
    print(f'{len(code)} gereksinim, {covered} testli, {len(untested)} testsiz → {out}/trace.md')
    return 0


if __name__ == '__main__':
    sys.exit(main())
