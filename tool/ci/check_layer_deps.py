#!/usr/bin/env python3
"""Paket katman kuralı denetimi (#342, hedef mimari: #350).

Hedef yön:  utils ← core ← data / hardware ← ui ← uygulamalar

Her paketin lib/ klasöründeki `package:` importları taranır; kurala aykırı
importlar `tool/ci/layer_deps_allowlist.txt`'te yoksa iş düşer. Liste bugünkü
ihlallerden oluşur ve yalnızca küçülmelidir: bir ihlal giderilince satırı
silinir (silinmezse uyarı verilir).

Kullanım:
  python3 tool/ci/check_layer_deps.py            # denetle
  python3 tool/ci/check_layer_deps.py --update   # allowlist'i bugünkü duruma göre yeniden yaz
"""

from __future__ import annotations

import pathlib
import re
import sys

ROOT = pathlib.Path(__file__).resolve().parents[2]
ALLOWLIST = ROOT / "tool" / "ci" / "layer_deps_allowlist.txt"

APPS = {"pharmed_client", "pharmed_manager", "pharmed_hw_test", "pharmed_hbys_sim", "pharmed_widgetbook"}

# paket klasörü -> import etmesi YASAK paketler
FORBIDDEN: dict[str, set[str]] = {
    "packages/pharmed_utils": {"pharmed_core", "pharmed_data", "pharmed_hardware", "pharmed_ui"} | APPS,
    "packages/pharmed_core": {"pharmed_data", "pharmed_hardware", "pharmed_ui"} | APPS,
    "packages/pharmed_data": {"pharmed_hardware", "pharmed_ui"} | APPS,
    "packages/pharmed_hardware": {"pharmed_data", "pharmed_ui"} | APPS,
    "packages/pharmed_ui": {"pharmed_hardware"} | APPS,
}

IMPORT_RE = re.compile(r"""^\s*(?:import|export)\s+['"]package:([a-z0-9_]+)/""", re.MULTILINE)
GENERATED = (".g.dart", ".freezed.dart")


def find_violations() -> set[str]:
    found: set[str] = set()
    for pkg_dir, forbidden in FORBIDDEN.items():
        lib = ROOT / pkg_dir / "lib"
        if not lib.is_dir():
            continue
        for path in sorted(lib.rglob("*.dart")):
            if path.name.endswith(GENERATED):
                continue
            text = path.read_text(encoding="utf-8", errors="replace")
            for target in sorted(set(IMPORT_RE.findall(text))):
                if target in forbidden:
                    found.add(f"{path.relative_to(ROOT).as_posix()} -> {target}")
    return found


def read_allowlist() -> set[str]:
    if not ALLOWLIST.exists():
        return set()
    return {
        line.strip()
        for line in ALLOWLIST.read_text(encoding="utf-8").splitlines()
        if line.strip() and not line.lstrip().startswith("#")
    }


def write_allowlist(entries: set[str]) -> None:
    header = (
        "# Katman kuralına aykırı, bugün var olan importlar (#342, #350).\n"
        "# Bu liste yalnızca KÜÇÜLMELİ. Yeni satır eklemek yerine importu düzeltin.\n"
        "# Biçim: <dosya> -> <import edilen paket>\n"
    )
    ALLOWLIST.write_text(header + "".join(f"{e}\n" for e in sorted(entries)), encoding="utf-8")


def main() -> int:
    violations = find_violations()
    if "--update" in sys.argv:
        write_allowlist(violations)
        print(f"Allowlist yazıldı: {len(violations)} satır")
        return 0

    allowed = read_allowlist()
    new = sorted(violations - allowed)
    fixed = sorted(allowed - violations)

    for entry in fixed:
        print(f"::warning::Giderilmiş ihlal allowlist'ten silinebilir: {entry}")

    if new:
        for entry in new:
            file, _, target = entry.partition(" -> ")
            print(f"::error file={file}::Katman kuralı ihlali: {file} '{target}' paketini import ediyor")
        print(f"\n{len(new)} yeni katman ihlali. Hedef yön: utils ← core ← data/hardware ← ui ← uygulamalar.")
        return 1

    print(f"Katman kuralı tamam. Bilinen ihlal: {len(violations)} (allowlist: {len(allowed)})")
    return 0


if __name__ == "__main__":
    sys.exit(main())
