#!/usr/bin/env python3
"""Etiket ↔ pubspec sürüm kontrolü (#349).

Sahaya giden uygulamaların (client, manager, hw-test) pubspec sürümü tek kaynaktır
ve hepsi aynı olmalıdır. Release etiketi `vX.Y.Z` ya da `vX.Y.Z-rc.N` biçiminde
ve X.Y.Z pubspec ile aynı olmalıdır.

Kullanım:
  check_version.py            → pubspec'ler hizalı mı
  check_version.py <etiket>   → ayrıca etiket uyuyor mu; build-name'i yazdırır
"""
import re
import sys
from pathlib import Path

APPS = ['apps/pharmed-client', 'apps/pharmed-manager', 'apps/pharmed-hw-test']
TAG_RE = re.compile(r'^v(\d+\.\d+\.\d+)(?:-rc\.\d+)?$')
ROOT = Path(__file__).resolve().parents[2]


def pubspec_version(app: str) -> str:
    text = (ROOT / app / 'pubspec.yaml').read_text()
    m = re.search(r'^version:\s*([0-9]+\.[0-9]+\.[0-9]+)', text, re.M)
    if not m:
        sys.exit(f'{app}/pubspec.yaml: version satırı yok')
    return m.group(1)


def main() -> int:
    versions = {app: pubspec_version(app) for app in APPS}
    if len(set(versions.values())) != 1:
        for app, v in versions.items():
            print(f'  {app}: {v}', file=sys.stderr)
        sys.exit('Uygulamaların pubspec sürümleri farklı; aynı olmalı.')
    version = next(iter(versions.values()))
    if len(sys.argv) > 1:
        tag = sys.argv[1]
        m = TAG_RE.match(tag)
        if not m:
            sys.exit(f'Etiket biçimi geçersiz: {tag} (beklenen vX.Y.Z ya da vX.Y.Z-rc.N)')
        if m.group(1) != version:
            sys.exit(f'Etiket {tag} pubspec sürümüyle ({version}) uyuşmuyor. Önce pubspec sürümünü güncelleyin.')
    print(version)
    return 0


if __name__ == '__main__':
    sys.exit(main())
