"""Quote check for the Minsky lectures.
Every double-quoted span of three or more words in the lectures (outside code blocks)
must be found verbatim in the source corpus, after normalisation (Unicode NFKC, quote
styles unified, hyphenated line breaks joined, ALL whitespace removed, lower case).
Spans joined by an ellipsis are checked piece by piece. Spans listed in
reference/quote-allowlist.txt (titles, scare quotes, my own coinages) are reported
separately and do not count as quotations. Output: reference/check_quotes_output.txt"""
import re, glob, os, unicodedata, html, sys
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
def norm(s):
    s = unicodedata.normalize('NFKC', s)
    s = html.unescape(s)
    for a in '’‘“”"\'`«»„': s = s.replace(a, '')
    s = s.replace('­', '').replace('¬', '')
    s = re.sub(r'-\s*\n\s*', '', s)          # join hyphenated line breaks (ASCII hyphen only)
    s = s.replace('—', '-').replace('–', '-')   # dashes unified AFTER joining, so a line-final em dash is kept
    s = re.sub(r'\s+', '', s)
    return s.lower()
SRC_GLOBS = [
    ROOT + '/reference/checks/*.out', ROOT + '/reference/checks/*_output.txt',
    ROOT + '/reference/sources/**/*.txt', ROOT + '/reference/sources/**/*.md', ROOT + '/reference/sources/**/*.html',
    '/workspace/minsky-likeness/reading/txt/*.txt', '/workspace/minsky-likeness/reading/raw/*',
    '/workspace/minsky-seed/sources/*', '/workspace/minsky-seed/*.md',
    '/workspace/minsky-likeness/*.md',
    '/workspace/von-neumann-lectures/*.md', '/workspace/von-neumann-lectures/reference/*.md',
    '/workspace/russell-essays/*.md', '/workspace/wittgenstein-lean-reply/*.md',
    '/workspace/wittgenstein-writings/text/*.md', '/workspace/wittgenstein-writings/text/w-pi.txt', '/workspace/godel-lectures/*.md',
    '/workspace/feynman-lectures/*.md', '/workspace/leibniz-lectures/lectures/*.md',
    '/workspace/aristotle-lectures/lectures/*.md', '/workspace/aristotle-lectures/OUTLINE.md', '/workspace/aristotle-sources/english/soul.txt',
]
corpus = []
for g in SRC_GLOBS:
    for f in glob.glob(g, recursive=True):
        if os.path.isdir(f) or f.endswith(('.pdf', '.png')): continue
        t = open(f, encoding='utf-8', errors='replace').read()
        if f.endswith('.html') or '/raw/' in f: t = re.sub(r'<[^>]+>', ' ', t)
        if os.path.basename(f).startswith('wiki-'):   # MediaWiki source: keep the visible text
            t = re.sub(r'(?s)<ref[^>/]*/>|<ref[^>]*>.*?</ref>', '', t)
            t = re.sub(r'\[\[(?:[^\]|]*\|)?([^\]]*)\]\]', r'\1', t)
        corpus.append(norm(t))
corpus = '\n'.join(corpus)
allow = set()
ap = ROOT + '/reference/quote-allowlist.txt'
if os.path.exists(ap):
    for l in open(ap, encoding='utf-8'):
        l = l.split('#')[0].strip()
        if l: allow.add(norm(l))
files = sys.argv[1:] or sorted(glob.glob(ROOT + '/2026-*.md'))
out = []; total = miss = allowed = 0
for f in files:
    t = open(f, encoding='utf-8').read()
    t = re.sub(r'```.*?```', '', t, flags=re.S)
    t = re.sub(r'`[^`\n]*`', '', t)
    qs = re.findall(r'"([^"\n]+?)"', t) + re.findall(r'“([^”\n]+?)”', t)
    bad = []; n = 0
    for q in qs:
        if len(q.split()) < 3: continue
        nq = norm(q).strip(',.;:')
        if nq in allow: allowed += 1; continue
        n += 1
        parts = [p for p in re.split(r'\[\.\.\.\]|…|\.\.\.', q) if len(norm(p).strip(',.;:')) > 0]
        ok = all(norm(p).strip(',.;:') in corpus for p in parts)
        if not ok: bad.append(q)
    total += n; miss += len(bad)
    out.append(f'{os.path.basename(f)}: {n} quotations checked, {len(bad)} not found')
    out += [f'    MISSING: {b}' for b in bad]
out.append(f'TOTAL: {total} quotations checked, {miss} not found, {allowed} allow-listed (titles/scare quotes)')
s = '\n'.join(out); print(s)
if len(sys.argv) == 1:
    open(ROOT + '/reference/check_quotes_output.txt', 'w').write(s + '\n')
