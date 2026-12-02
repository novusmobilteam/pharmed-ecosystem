#!/usr/bin/env python3
"""SOUP listesi (IEC 62304 §8.1.2, #355).

Sahaya giden uygulamaların (client, manager, hw-test) ve paylaşılan paketlerin
doğrudan pub bağımlılıklarını pubspec.lock'taki kilitli sürümleriyle listeler
ve docs/soup.md içindeki otomatik bölümü yeniler. Elle yazılan bölümler
(yerel ikili dosyalar, risk değerlendirmesi) korunur.

Kullanım:
  python3 tool/compliance/soup_report.py           # docs/soup.md'yi güncelle
  python3 tool/compliance/soup_report.py --check   # güncel değilse hata (CI)
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
DOC = ROOT / 'docs' / 'soup.md'
START = '<!-- soup:auto -->'
END = '<!-- /soup:auto -->'
MEMBERS = [
    'apps/pharmed-client', 'apps/pharmed-manager', 'apps/pharmed-hw-test',
    'packages/pharmed_core', 'packages/pharmed_data', 'packages/pharmed_hardware',
    'packages/pharmed_ui', 'packages/pharmed_utils',
]
SHORT = {m: m.split('/')[-1].replace('pharmed-', '').replace('pharmed_', '') for m in MEMBERS}


def direct_deps(member: str) -> set[str]:
    """pubspec.yaml'daki `dependencies:` bölümünün (dev hariç) paket adları."""
    deps, in_deps = set(), False
    for line in (ROOT / member / 'pubspec.yaml').read_text().splitlines():
        if re.match(r'^\S', line):
            in_deps = line.startswith('dependencies:')
            continue
        m = re.match(r'^  ([a-z0-9_]+):', line)
        if in_deps and m:
            deps.add(m.group(1))
    return deps


def locked() -> dict[str, tuple[str, str]]:
    out, name = {}, None
    src = ver = None
    for line in (ROOT / 'pubspec.lock').read_text().splitlines():
        m = re.match(r'^  ([a-z0-9_]+):$', line)
        if m:
            name, src, ver = m.group(1), None, None
            continue
        if name and (m := re.match(r'^    source: (\S+)', line)):
            src = m.group(1)
        if name and (m := re.match(r'^    version: "?([^"]+)"?', line)):
            ver = m.group(1)
            out[name] = (ver, src or '')
    return out


def table() -> str:
    lock = locked()
    users: dict[str, list[str]] = {}
    for m in MEMBERS:
        for d in direct_deps(m):
            if d in ('flutter', 'flutter_localizations', 'flutter_test') or d.startswith('pharmed_'):
                continue
            users.setdefault(d, []).append(SHORT[m])
    lines = [
        START,
        '| Paket | Kilitli sürüm | Kaynak | Kullanan |',
        '| --- | --- | --- | --- |',
    ]
    for name in sorted(users):
        ver, src = lock.get(name, ('?', '?'))
        lines.append(f'| `{name}` | {ver} | {src} | {", ".join(sorted(users[name]))} |')
    lines.append('')
    lines.append(f'_{len(users)} doğrudan bağımlılık. Kaynak: `pubspec.lock`, `tool/compliance/soup_report.py` üretir._')
    lines.append(END)
    return '\n'.join(lines)


def main() -> int:
    doc = DOC.read_text()
    head, rest = doc.split(START, 1)
    tail = rest.split(END, 1)[1]
    new = head + table() + tail
    if '--check' in sys.argv:
        if new != doc:
            print('docs/soup.md güncel değil: python3 tool/compliance/soup_report.py çalıştırıp commit edin.')
            return 1
        print('SOUP listesi güncel.')
        return 0
    DOC.write_text(new)
    print('docs/soup.md güncellendi.')
    return 0


if __name__ == '__main__':
    sys.exit(main())
