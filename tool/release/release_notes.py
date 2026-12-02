#!/usr/bin/env python3
"""Sürüm notu üretici (#349).

Bir etiketten önceki etikete kadar dev'e birleşen PR'ları ve kapattıkları
issue'ları listeler. Squash merge commit başlıklarındaki `(#NNN)` PR numarası
ile PR gövdesindeki `Closes #N` / `Refs #N, #M` satırları kullanılır; yalnızca
kapanmış issue'lar listelenir.

Kullanım:
  release_notes.py <etiket> [--previous <etiket>] [--repo owner/name] [--apply]

--apply verilmezse notu stdout'a yazar. Verilirse GitHub release gövdesine
ekler (önceki otomatik bölüm varsa yerine yazar). gh CLI gerekir.
"""
import argparse
import json
import re
import subprocess
import sys

MARK_START = '<!-- release-notes:auto -->'
MARK_END = '<!-- /release-notes:auto -->'
# "Closes #1" ve "Refs #1, #2" satırları; yalnızca kapanmış issue'lar listelenir.
ISSUE_LINE = re.compile(r'^\s*(?:close[sd]?|fix(?:e[sd])?|resolve[sd]?|refs?)\b[:\s]*((?:#\d+[,\s]*)+)', re.I | re.M)
PR_REF = re.compile(r'\(#(\d+)\)\s*$')
TAG_RE = re.compile(r'^v\d+\.\d+\.\d+(-rc\.\d+)?$')


def sh(*args: str) -> str:
    return subprocess.run(args, check=True, capture_output=True, text=True).stdout.strip()


def gh_json(repo: str, path: str):
    return json.loads(sh('gh', 'api', f'repos/{repo}/{path}'))


def previous_tag(tag: str) -> str | None:
    tags = [t for t in sh('git', 'tag', '--merged', f'{tag}^', '--sort=-creatordate').splitlines() if TAG_RE.match(t)]
    return tags[0] if tags else None


def build_notes(repo: str, tag: str, prev: str | None) -> str:
    rng = f'{prev}..{tag}' if prev else tag
    subjects = sh('git', 'log', '--first-parent', '--format=%s', rng).splitlines()
    prs, issues = [], {}
    for subject in subjects:
        m = PR_REF.search(subject)
        if not m:
            continue
        pr = gh_json(repo, f'pulls/{m.group(1)}')
        prs.append(pr)
        for group in ISSUE_LINE.findall(pr.get('body') or ''):
            for n in re.findall(r'#(\d+)', group):
                if n in issues:
                    continue
                issue = gh_json(repo, f'issues/{n}')
                if issue.get('pull_request') is None and issue.get('state') == 'closed':
                    issues[n] = issue

    def labels(i):
        return {lb['name'] for lb in i.get('labels', [])}

    lines = [MARK_START, f'## {tag}', '']
    lines.append(f'Önceki sürüm: `{prev}`' if prev else 'İlk etiketli sürüm.')
    lines.append('')
    safety = [i for i in issues.values() if 'safety' in labels(i)]
    other = [i for i in issues.values() if 'safety' not in labels(i)]
    if safety:
        lines += ['### Hasta güvenliği', ''] + [f'- #{i["number"]} {i["title"]}' for i in safety] + ['']
    if other:
        lines += ["### Kapatılan issue'lar", ''] + [f'- #{i["number"]} {i["title"]}' for i in other] + ['']
    if prs:
        lines += ["### Birleşen PR'lar", ''] + [f'- #{p["number"]} {p["title"]}' for p in prs] + ['']
    if not (issues or prs):
        lines += ['Bu aralıkta PR ile birleşmiş değişiklik yok.', '']
    lines.append(MARK_END)
    return '\n'.join(lines)


def apply(repo: str, tag: str, notes: str) -> None:
    rel = gh_json(repo, f'releases/tags/{tag}')
    body = rel.get('body') or ''
    if MARK_START in body and MARK_END in body:
        head, rest = body.split(MARK_START, 1)
        tail = rest.split(MARK_END, 1)[1]
        body = head + notes + tail
    else:
        body = (body.rstrip() + '\n\n' if body.strip() else '') + notes
    with open('/tmp/release_body.md', 'w') as f:
        f.write(body)
    sh('gh', 'release', 'edit', tag, '--repo', repo, '--notes-file', '/tmp/release_body.md')


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument('tag')
    ap.add_argument('--previous')
    ap.add_argument('--repo', default='novusmobilteam/pharmed-ecosystem')
    ap.add_argument('--apply', action='store_true')
    a = ap.parse_args()
    prev = a.previous or previous_tag(a.tag)
    notes = build_notes(a.repo, a.tag, prev)
    if a.apply:
        apply(a.repo, a.tag, notes)
        print(f'{a.tag} sürüm notu güncellendi.')
    else:
        print(notes)
    return 0


if __name__ == '__main__':
    sys.exit(main())
