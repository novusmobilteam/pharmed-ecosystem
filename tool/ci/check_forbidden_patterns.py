#!/usr/bin/env python3
"""PR'da EKLENEN satırlarda yasak kalıp taraması (#342).

Yalnızca bu PR'ın eklediği satırlara bakar; mevcut kod düşürmez. Böylece
sorunlar birikmez, eskileri ayrı işlerle temizlenir.

Kullanım:
  python3 tool/ci/check_forbidden_patterns.py <base-ref>   # ör. origin/dev
"""

from __future__ import annotations

import re
import subprocess
import sys

# (ad, desen, açıklama, yalnızca lib/ altında mı)
RULES = [
    ("print", re.compile(r"(?<![A-Za-z_.])print\("), "Production kodunda print() yerine MedLogger kullanın.", True),
    ("gecici", re.compile(r"GEÇİCİ|GECICI", re.IGNORECASE), "Geçici/test kodu dev'e girmemeli (bkz. #341 safety kuralı).", False),
    ("tls", re.compile(r"badCertificateCallback"), "TLS sertifika doğrulaması kapatılamaz.", False),
    (
        "bos-catch",
        re.compile(r"catch\s*\([^)]*\)\s*\{\s*\}"),
        "Boş catch yok: en az DEBUG log ya da '// Bilinçli: <gerekçe>' yorumu yazın (#351).",
        True,
    ),
]

SKIP_SUFFIXES = (".g.dart", ".freezed.dart")


def added_lines(base: str):
    diff = subprocess.run(
        ["git", "diff", "--unified=0", "--no-color", f"{base}...HEAD", "--", "*.dart"],
        check=True,
        capture_output=True,
        text=True,
    ).stdout
    file = None
    line_no = 0
    for raw in diff.splitlines():
        if raw.startswith("+++ "):
            path = raw[4:]
            file = None if path == "/dev/null" else path.removeprefix("b/")
        elif raw.startswith("@@"):
            m = re.search(r"\+(\d+)", raw)
            line_no = int(m.group(1)) if m else 0
        elif raw.startswith("+") and not raw.startswith("+++"):
            if file and not file.endswith(SKIP_SUFFIXES):
                yield file, line_no, raw[1:]
            line_no += 1


def main() -> int:
    if len(sys.argv) < 2:
        print("Kullanım: check_forbidden_patterns.py <base-ref>")
        return 2
    base = sys.argv[1]
    errors = 0
    for file, line_no, text in added_lines(base):
        stripped = text.strip()
        is_comment = stripped.startswith("//")
        for name, pattern, why, lib_only in RULES:
            if lib_only and "/lib/" not in f"/{file}":
                continue
            # print kuralında yorum satırları sayılmaz; diğer kurallar yorumda da geçerli.
            if name == "print" and is_comment:
                continue
            if pattern.search(text):
                print(f"::error file={file},line={line_no}::{why} ({name})")
                errors += 1
    if errors:
        print(f"\n{errors} yasak kalıp bulundu.")
        return 1
    print("Yasak kalıp yok.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
