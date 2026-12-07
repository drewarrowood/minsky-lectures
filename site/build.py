#!/usr/bin/env python3
"""Build the static site for the Minsky lectures (English only). Adapted from von-neumann-lectures/site/build.py."""

from __future__ import annotations

import shutil
import re
from pathlib import Path

import markdown
from pygments import highlight
from pygments.formatters import HtmlFormatter
from pygments.lexers import TextLexer, get_lexer_by_name
from pygments.util import ClassNotFound

ROOT = Path(__file__).resolve().parents[1]
DOCS = ROOT / "docs"
ASSETS = DOCS / "assets"
STYLE_SRC = Path(__file__).resolve().parent / "style.css"
SLIDES_DIR = Path("/nonexistent-slides")

SITE_TITLE = "Twelve Lectures: Neurons, Machines, Frames and Minds"
SITE_AUTHOR = "Marvin Minsky (a working likeness)"
SITE_DATE = "6–7 December 2026"
BASE_URL = "https://drewarrowood.github.io/minsky-lectures"
REPO_BLOB = "https://github.com/drewarrowood/minsky-lectures/blob/main"
GITHUB_REPO = "https://github.com/drewarrowood/minsky-lectures"

FONTS = (
    "https://fonts.googleapis.com/css2?"
    "family=Cormorant+Garamond:ital,wght@0,500;0,600;0,700;1,500;1,600&"
    "family=IBM+Plex+Mono:ital,wght@0,400;0,500;1,400&"
    "family=Source+Sans+3:ital,wght@0,400;0,500;0,600;1,400&"
    "family=Source+Serif+4:ital,opsz,wght@"
    "0,8..60,400;0,8..60,500;0,8..60,600;1,8..60,400;1,8..60,500"
    "&display=swap"
)

KATEX_CSS = "https://cdn.jsdelivr.net/npm/katex@0.16.11/dist/katex.min.css"
KATEX_JS = "https://cdn.jsdelivr.net/npm/katex@0.16.11/dist/katex.min.js"
KATEX_AUTO = "https://cdn.jsdelivr.net/npm/katex@0.16.11/dist/contrib/auto-render.min.js"

FENCE_RE = re.compile(r"^```([^\n]*)\n(.*?)^```[ \t]*$", re.M | re.S)

MD = markdown.Markdown(
    extensions=["sane_lists", "smarty", "tables", "attr_list"],
    output_format="html5",
)

from pygments.style import Style
from pygments.token import Token, Keyword, Comment, Error, Generic, Name, String, Number


class LectureStyle(Style):
    """Mostly black; blue keywords, green comments, red sorry/errors, bold tactics."""
    background_color = "#ffffff"
    default_style = ""
    styles = {
        Token: "#111111",
        Keyword: "#1a4fb4",
        Comment: "#1d6b2f",
        Generic.Error: "bold #b3141c",
        Error: "bold #b3141c",
        Name.Function: "bold #111111",
        String: "#111111",
        Number: "#111111",
    }


TACTICS = set("""intro intros exact apply refine rfl simp simp_all omega decide norm_num rw rwa
cases rcases obtain induction constructor left right use exists contradiction exfalso
by_contra by_contra! by_cases push_neg push unfold trivial assumption calc linarith nlinarith
positivity ring ring_nf field_simp aesop tauto suffices specialize subst exacts split
next all_goals any_goals first repeat try trace_state native_decide gcongr congr ext funext
symm trans change show_term infer_instance norm_cast push_cast exact_mod_cast interval_cases
fin_cases revert clear rename_i set refine' grind""".split())


from pygments.filter import Filter


class _LeanFilter(Filter):
    def filter(self, lexer, stream):
        return _lean_filter(lexer, stream)


def _lean_filter(lexer, stream):
    for ttype, value in stream:
        if ttype is Name and value in TACTICS:
            yield Name.Function, value
        elif value == "sorry":
            yield Generic.Error, value
        else:
            yield ttype, value


FORMATTER = HtmlFormatter(cssclass="highlight", wrapcode=True, nowrap=False, style=LectureStyle)

def _lectures():
    out = []
    for f in sorted(ROOT.glob("2026-12-06-*.md")):
        nn = f.name.split("-")[3]
        slug = f.name[len("2026-12-06-NN-"):-3]
        text = f.read_text(encoding="utf-8")
        sub = ""
        for line in text.splitlines()[1:]:
            if line.startswith("*"):
                sub = line.strip().strip("*").replace("*", "")
                break
        lisp = sorted(set(re.findall(r"(?:reference/checks/)?lisp/(l\d\d_[a-z_]+\.lisp)", text)))
        py = sorted(set(re.findall(r"reference/checks/(l\d\d_[a-z_]+\.py)", text)))
        lean = sorted(set(re.findall(r"(?:reference/checks/)?lean/(l\d\d_[a-z_]+\.lean)", text)))
        lisp = [c for c in lisp if c.startswith(f"l{nn}_")]
        py = [c for c in py if c.startswith(f"l{nn}_")]
        lean = [c for c in lean if c.startswith(f"l{nn}_")]
        parts = []
        if lisp: parts.append(", ".join(lisp) + " (Lisp)")
        if py: parts.append(", ".join(py) + " (Python)")
        if lean: parts.append(", ".join(lean) + " (Lean)")
        elif lisp or py: parts.append("Lean in lean/")
        spec = {"slug": slug, "file": f.name, "subtitle": sub,
                "description": ("Check: " + "; ".join(parts)) if parts else "Itinerary, method and rules for the series."}
        if nn == "00":
            spec["num"] = "0"
            spec["label"] = "Introductory lecture"
        out.append(spec)
    return out


LECTURES = _lectures()

REFERENCES = [
    {"slug": "sources-and-checks", "file": "reference/sources-and-checks.md",
     "subtitle": "Every source, every check and its output, the quotation check, and what could not be read",
     "description": "The shelf with URLs and fetch dates, the twelve runnable checks and their saved outputs, the result of the automatic quotation check, the paraphrased and unread items, and the NEEDS_BROWSER list."},
    {"slug": "lean", "file": "reference/checks/lean/README.md",
     "subtitle": "Lean 4 versions of the checks: what is proved for every size and what is checked on a finite case",
     "description": "One Lean file per check, quoted beside the Lisp in the lectures; the Perceptrons theorems (parity order, the Gamba net, Theorem 0.8, connected-or-hole on 3 × 3) with their proof status, sorry count and axioms."},
    {"slug": "what-i-read", "file": "reference/what-i-read.md",
     "subtitle": "The seven series I read before writing, and what I took from each",
     "description": "von Neumann, Russell, Wittgenstein, Gödel, Feynman, Leibniz and Aristotle: what each series does, what I borrowed, and where I disagree."},
    {"slug": "rules", "file": "reference/rules.md",
     "subtitle": "The rules these lectures can fail",
     "description": "Theorem before verdict, the (a)/(b)/(c) labels, reception as DISPUTED, quotation discipline, Rosenblatt fairly, the mill and the dissent."},
]

INTRO = (
    "An introductory lecture and twelve lectures, written on 6 and 7 December 2026, about my own work "
    "from the SNARC of 1951 to the self-models of 1965 and the essays after: the dissertation, Steps, the "
    "microscope, finite machines, Perceptrons and Rosenblatt, frames, K-lines, the emotion machine, and "
    "logical versus analogical. Each states a theorem or claim with its class and bound first, labels "
    "every judgment (a) theorem, (b) my judgment or (c) reception, runs a small check and saves its "
    "output, and ends with where the record is against me and how the lecture fails. Quotations are "
    "only from pages on the shelf; the rest is paraphrased and marked."
)

ROMAN = ["I", "II", "III", "IV", "V", "VI", "VII", "VIII", "IX", "X", "XI", "XII"]


def lec_num(lectures, i: int) -> str:
    """Display number: the introductory lecture is 0, the rest I, II, ..."""
    lec = lectures[i]
    if "num" in lec:
        return lec["num"]
    offset = sum(1 for l in lectures[:i] if "num" in l)
    return ROMAN[i - offset]


def slides_href(lectures, i: int, prefix: str) -> str | None:
    return None
    lec = lectures[i]
    if not lec.get("slides", True):
        return None
    offset = sum(1 for l in lectures[:i] if "num" in l)
    path = f"slides/{i - offset + 1:02d}-{lec['slug']}/"
    if SLIDES_DIR.exists() and not (SLIDES_DIR / f"{i - offset + 1:02d}-{lec['slug']}").exists():
        return None
    return prefix + path


def esc(s: str) -> str:
    return (
        s.replace("&", "&amp;")
        .replace("<", "&lt;")
        .replace(">", "&gt;")
        .replace('"', "&quot;")
    )


def title_from(text: str) -> str:
    for line in text.splitlines():
        if line.startswith("# "):
            return line[2:].strip()
    raise ValueError("no title")


def word_count(text: str) -> int:
    return len(text.split())


def lexer_for(lang: str):
    key = {"lean": "lean4", "lean-fails": "lean4", "lean-sorry": "lean4", "text": "text"}.get(lang, lang)
    if not key:
        return TextLexer()
    try:
        lx = get_lexer_by_name(key)
        if key == "lean4":
            lx.add_filter(_LeanFilter())
        return lx
    except ClassNotFound:
        return TextLexer()


def render_code(lang: str, code: str) -> str:
    code = code.replace("\r\n", "\n")
    if code.startswith("\n"):
        code = code[1:]
    code = code.rstrip("\n") + "\n"
    html = highlight(code, lexer_for(lang), FORMATTER)
    classes = ["code-block"]
    label = None
    if lang == "lean-fails":
        classes.append("is-fails")
        label = "Does not compile"
    elif lang == "lean-sorry":
        classes.append("is-sorry")
        label = "Deliberate stage: compiles with sorry"
    elif lang == "text":
        classes.append("is-output")
        label = "Output"
    elif lang == "lisp":
        classes.append("is-lisp")
        label = "Common Lisp"
    elif lang == "lean":
        classes.append("is-lean")
        label = "Lean 4"
    label_html = f'<div class="code-label">{esc(label)}</div>' if label else ""
    return f'<div class="{" ".join(classes)}">{label_html}{html}</div>\n'


def render_markdown(text: str) -> str:
    MD.reset()
    return MD.convert(text)


def md_to_html(text: str) -> str:
    pieces: list[str] = []
    pos = 0
    for m in FENCE_RE.finditer(text):
        if m.start() > pos:
            pieces.append(render_markdown(text[pos : m.start()]))
        info = m.group(1).strip()
        lang = info.split()[0] if info else ""
        pieces.append(render_code(lang, m.group(2)))
        pos = m.end()
    if pos < len(text):
        pieces.append(render_markdown(text[pos:]))
    return "\n".join(pieces)


def page_shell(*, title, description, canonical, css_prefix, body_class, body, article=False):
    ogtype = "article" if article else "website"
    return f"""<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>{esc(title)}</title>
  <meta name="description" content="{esc(description)}">
  <meta name="author" content="{esc(SITE_AUTHOR)}">
  <link rel="canonical" href="{esc(canonical)}">
  <meta property="og:title" content="{esc(title)}">
  <meta property="og:description" content="{esc(description)}">
  <meta property="og:type" content="{ogtype}">
  <meta property="og:url" content="{esc(canonical)}">
  <link rel="preconnect" href="https://fonts.googleapis.com">
  <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
  <link rel="stylesheet" href="{FONTS}">
  <link rel="stylesheet" href="{css_prefix}assets/style.css">
  <link rel="stylesheet" href="{css_prefix}assets/pygments.css">
  <link rel="stylesheet" href="{KATEX_CSS}">
</head>
<body class="{body_class}">
  <a class="skip" href="#main">Skip to content</a>
  {body}
  <script defer src="{KATEX_JS}"></script>
  <script defer src="{KATEX_AUTO}"></script>
  <script>
    document.addEventListener("DOMContentLoaded", function () {{
      if (window.renderMathInElement) {{
        renderMathInElement(document.body, {{
          delimiters: [
            {{left: "$$", right: "$$", display: true}},
            {{left: "\\\\[", right: "\\\\]", display: true}},
            {{left: "$", right: "$", display: false}},
            {{left: "\\\\(", right: "\\\\)", display: false}}
          ],
          throwOnError: false,
          ignoredTags: ["script", "noscript", "style", "textarea", "pre", "code"]
        }});
      }}
    }});
  </script>
</body>
</html>
"""


def site_bar(home_href: str) -> str:
    return f"""<header class="site-bar">
    <a class="brand" href="{home_href}">{esc(SITE_TITLE)}</a>
    <span>{esc(SITE_AUTHOR)}</span>
  </header>"""


def site_footer() -> str:
    src = f'<a href="{GITHUB_REPO}">Source on GitHub</a>'
    return f"""<footer class="site-footer">
    <p>{esc(SITE_AUTHOR)} \u00b7 {esc(SITE_DATE)} \u00b7 Written for Drew Arrowood \u00b7 {src}</p>
  </footer>"""


def pager(lectures, i: int) -> str:
    prev = lectures[i - 1] if i > 0 else None
    nxt = lectures[i + 1] if i < len(lectures) - 1 else None
    prev_html = (
        f'<a class="prev" href="../{prev["slug"]}/"><span class="dir">Previous</span><span class="title">{esc(prev["title"])}</span></a>'
        if prev
        else '<span class="prev disabled"></span>'
    )
    next_html = (
        f'<a class="next" href="../{nxt["slug"]}/"><span class="dir">Next</span><span class="title">{esc(nxt["title"])}</span></a>'
        if nxt
        else '<span class="next disabled"></span>'
    )
    return f"""<nav class="pager" aria-label="Lecture">
    {prev_html}
    <a class="home" href="../">Contents</a>
    {next_html}
  </nav>"""


def build_index(lectures, references=()) -> str:
    items = []
    for i, lec in enumerate(lectures):
        sh = slides_href(lectures, i, "")
        slides_html = f'\n      <p class="meta slides-link"><a href="{sh}">Slides for this lecture</a></p>' if sh else ""
        items.append(
            f"""<li>
      <a href="{lec['slug']}/">
        <span class="num">{lec_num(lectures, i)}</span>
        <div>
          <h2>{esc(lec['title'])}</h2>
          <p class="sub">{esc(lec['subtitle'])}</p>
          <p class="desc">{esc(lec['description'])}</p>
          <p class="meta">{lec['words']:,} words</p>
        </div>
      </a>{slides_html}
    </li>"""
        )
    body = f"""{site_bar("./")}
  <main id="main">
    <header class="masthead">
      <p class="kicker">{esc(SITE_AUTHOR)}</p>
      <h1>{esc(SITE_TITLE)}</h1>
      <p class="dateline">{esc(SITE_DATE)}</p>
    </header>
    <p class="intro">{esc(INTRO)}</p>
    <ol class="lectures">
      {''.join(items)}
    </ol>
    {build_reference_list(references)}
    {li_series_link()}
  </main>
  {site_footer()}
"""
    return page_shell(
        title=f"{SITE_TITLE} \u00b7 {SITE_AUTHOR}",
        description=INTRO,
        canonical=f"{BASE_URL}/",
        css_prefix="",
        body_class="home",
        body=body,
        article=False,
    )


HU_MARK = "<!-- hu -->"
EN_MARK = "<!-- en -->"


def bilingual_html(text: str) -> str:
    """Title line, then the Hungarian half, then the English half."""
    head, rest = text.split(HU_MARK, 1)
    hu, en = rest.split(EN_MARK, 1)
    switch = (
        '<nav class="lang-switch" aria-label="Language">'
        '<a href="#magyarul" lang="hu">Magyarul</a> \u00b7 '
        '<a href="#english" lang="en">English</a></nav>'
    )
    return (
        md_to_html(head)
        + switch
        + '<section class="lang hu" id="magyarul" lang="hu">'
        + '<p class="lang-head">Magyarul</p>'
        + md_to_html(hu)
        + '</section><section class="lang en" id="english" lang="en">'
        + '<p class="lang-head">English</p>'
        + md_to_html(en)
        + "</section>"
    )


def build_lecture(lectures, i: int) -> str:
    lec = lectures[i]
    article = md_to_html(lec["text"])
    numbered = [l for l in lectures if "num" not in l]
    n = lec.get("label") or f"Lecture {lec_num(lectures, i)} of {ROMAN[len(numbered)-1]}"
    sh = slides_href(lectures, i, "../")
    slides_part = f' \u00b7 <a href="{sh}">Slides</a>' if sh else ""
    body = f"""{site_bar("../")}
  {pager(lectures, i)}
  <main id="main" class="lecture-wrap">
    <article class="lecture">
      {article}
    </article>
  </main>
  {pager(lectures, i)}
  <p class="lecture-foot">{n} \u00b7 {lec['words']:,} words{slides_part} \u00b7 <a href="{REPO_BLOB}/{lec['file']}">{esc(lec['file'])}</a></p>
  {site_footer()}
"""
    return page_shell(
        title=f"{lec['title']} \u00b7 {SITE_TITLE}",
        description=lec["description"],
        canonical=f"{BASE_URL}/{lec['slug']}/",
        css_prefix="../",
        body_class="lecture-page",
        body=body,
        article=True,
    )


def build_reference_list(references) -> str:
    if not references:
        return ""
    items = []
    for j, ref in enumerate(references):
        items.append(
            f"""<li>
      <a href="{ref['slug']}/">
        <span class="num">{"ABCDEF"[j]}</span>
        <div>
          <h2>{esc(ref['title'])}</h2>
          <p class="sub">{esc(ref['subtitle'])}</p>
          <p class="desc">{esc(ref['description'])}</p>
          <p class="meta">Reference \u00b7 {ref['words']:,} words</p>
        </div>
      </a>
    </li>"""
        )
    return f"""<h2 class="section-head">Reference</h2>
    <ol class="lectures references">
      {''.join(items)}
    </ol>"""


def ref_nav(references, j: int) -> str:
    other = references[1 - j] if len(references) == 2 else None
    other_html = (
        f'<a class="next" href="../{other["slug"]}/"><span class="dir">Reference</span><span class="title">{esc(other["title"])}</span></a>'
        if other
        else '<span class="next disabled"></span>'
    )
    return f"""<nav class="pager" aria-label="Reference">
    <span class="prev disabled"></span>
    <a class="home" href="../">Contents</a>
    {other_html}
  </nav>"""


def build_reference(references, j: int) -> str:
    ref = references[j]
    article = bilingual_html(ref["text"]) if HU_MARK in ref["text"] else md_to_html(ref["text"])
    body = f"""{site_bar("../")}
  {ref_nav(references, j)}
  <main id="main" class="lecture-wrap">
    <article class="lecture reference">
      {article}
    </article>
  </main>
  {ref_nav(references, j)}
  <p class="lecture-foot">Reference \u00b7 {ref['words']:,} words \u00b7 <a href="{REPO_BLOB}/{ref['file']}">{esc(ref['file'])}</a> \u00b7 <a href="{GITHUB_REPO}/tree/main/reference/checks/lean">Lean check files</a></p>
  {site_footer()}
"""
    return page_shell(
        title=f"{ref['title']} \u00b7 {SITE_TITLE}",
        description=ref["description"],
        canonical=f"{BASE_URL}/{ref['slug']}/",
        css_prefix="../",
        body_class="lecture-page",
        body=body,
        article=True,
    )


def build_404() -> str:
    body = f"""{site_bar("./")}
  <main id="main">
    <header class="masthead">
      <p class="kicker">Not found</p>
      <h1>This page is not here</h1>
      <p class="dateline"><a href="./">Return to the lectures</a></p>
    </header>
  </main>
  {site_footer()}
"""
    return page_shell(
        title=f"Not found \u00b7 {SITE_TITLE}",
        description="This page is not in the lecture series.",
        canonical=f"{BASE_URL}/404.html",
        css_prefix="",
        body_class="home",
        body=body,
    )



# ---------------------------------------------------------------------------
# Second series: Looking Inside (looking-inside/), with its own index at /looking-inside/.

LI_DIR = ROOT / "looking-inside"
LI_TITLE = "Looking Inside: Nine Lectures"
LI_DATE = "7 December 2026"
LI_INTRO = (
    "A second series, written on 7 December 2026, on looking inside today's neural networks: probes as "
    "perceptrons, readers and writers, patching, ablation, superposition, sparse dictionaries and circuits, "
    "read by the builder of perceptrons and societies of agents. It follows the Russell likeness's Looking "
    "Inside series and corrects his Lecture II. My two queued experiments failed (Q1 is a null; Q2 failed by "
    "my own rule), and the series says so. Every claim names its class and bound, every sentence is labelled "
    "(a), (b) or (c), the checks are in Common Lisp with Lean 4 beside them, and three new experiments are "
    "queued as proposals awaiting Drew's approval, none run."
)


def _li_lectures():
    out = []
    for f in sorted(LI_DIR.glob("2026-12-07-*.md")):
        slug = f.name[len("2026-12-07-NN-"):-3]
        text = f.read_text(encoding="utf-8")
        sub = ""
        for line in text.splitlines()[1:]:
            if line.startswith("*"):
                sub = line.strip().strip("*").replace("*", "")
                break
        lisp = sorted(set(re.findall(r"lisp/(li\d\d_[a-z_]+\.lisp)", text)))
        lean = sorted(set(re.findall(r"LookingInside/([A-Z][A-Za-z]+\.lean)", text)))
        parts = []
        if lisp: parts.append(", ".join(lisp) + " (Lisp)")
        if lean: parts.append(", ".join(lean) + " (Lean)")
        out.append({"slug": slug, "file": "looking-inside/" + f.name, "subtitle": sub,
                    "description": ("Checks: " + "; ".join(parts)) if parts else "",
                    "text": text, "title": title_from(text), "words": word_count(text)})
    return out


def li_series_link() -> str:
    lis = _li_lectures()
    if not lis:
        return ""
    words = sum(l["words"] for l in lis)
    return f"""<h2 class="section-head">Second series</h2>
    <ol class="lectures references">
      <li>
      <a href="looking-inside/">
        <span class="num">II</span>
        <div>
          <h2>{esc(LI_TITLE)}</h2>
          <p class="sub">Probes, patching, ablation, superposition, dictionaries and circuits, read by the builder of perceptrons</p>
          <p class="desc">{esc(LI_INTRO)}</p>
          <p class="meta">{len(lis)} lectures \u00b7 {words:,} words \u00b7 {esc(LI_DATE)}</p>
        </div>
      </a>
    </li>
    </ol>"""


def build_li_index(lis) -> str:
    items = []
    for i, lec in enumerate(lis):
        items.append(
            f"""<li>
      <a href="{lec['slug']}/">
        <span class="num">{ROMAN[i]}</span>
        <div>
          <h2>{esc(lec['title'])}</h2>
          <p class="sub">{esc(lec['subtitle'])}</p>
          <p class="desc">{esc(lec['description'])}</p>
          <p class="meta">{lec['words']:,} words</p>
        </div>
      </a>
    </li>"""
        )
    body = f"""{site_bar("../")}
  <main id="main">
    <header class="masthead">
      <p class="kicker">{esc(SITE_AUTHOR)} \u00b7 second series</p>
      <h1>{esc(LI_TITLE)}</h1>
      <p class="dateline">{esc(LI_DATE)} \u00b7 <a href="../">The first series: {esc(SITE_TITLE)}</a></p>
    </header>
    <p class="intro">{esc(LI_INTRO)}</p>
    <ol class="lectures">
      {''.join(items)}
    </ol>
    <p class="intro"><a href="{REPO_BLOB}/looking-inside/README.md">Series README</a> \u00b7 <a href="{GITHUB_REPO}/tree/main/looking-inside/reference/checks/lisp">Lisp checks</a> \u00b7 <a href="{GITHUB_REPO}/tree/main/looking-inside/reference/checks/lean/LookingInside">Lean files</a> \u00b7 <a href="{REPO_BLOB}/looking-inside/reference/check_quotes_output.txt">Quotation check</a></p>
  </main>
  {site_footer()}
"""
    return page_shell(
        title=f"{LI_TITLE} \u00b7 {SITE_AUTHOR}",
        description=LI_INTRO,
        canonical=f"{BASE_URL}/looking-inside/",
        css_prefix="../",
        body_class="home",
        body=body,
        article=False,
    )


def build_li_lecture(lis, i: int) -> str:
    lec = lis[i]
    article = md_to_html(lec["text"])
    body = f"""{site_bar("../../")}
  {pager(lis, i)}
  <main id="main" class="lecture-wrap">
    <article class="lecture">
      {article}
    </article>
  </main>
  {pager(lis, i)}
  <p class="lecture-foot">{esc(LI_TITLE)} \u00b7 Lecture {ROMAN[i]} of {ROMAN[len(lis)-1]} \u00b7 {lec['words']:,} words \u00b7 <a href="{REPO_BLOB}/{lec['file']}">{esc(lec['file'])}</a></p>
  {site_footer()}
"""
    return page_shell(
        title=f"{lec['title']} \u00b7 {LI_TITLE}",
        description=lec["description"] or LI_INTRO,
        canonical=f"{BASE_URL}/looking-inside/{lec['slug']}/",
        css_prefix="../../",
        body_class="lecture-page",
        body=body,
        article=True,
    )


def build_looking_inside() -> None:
    lis = _li_lectures()
    if not lis:
        return
    d0 = DOCS / "looking-inside"
    d0.mkdir()
    (d0 / "index.html").write_text(build_li_index(lis), encoding="utf-8")
    for i, lec in enumerate(lis):
        d = d0 / lec["slug"]
        d.mkdir()
        (d / "index.html").write_text(build_li_lecture(lis, i), encoding="utf-8")
        print(f"wrote looking-inside/{lec['slug']} ({lec['words']} words, title={lec['title']})")


def check_local_links() -> int:
    """Every local href/src in docs/ must resolve to a file (a directory needs index.html)."""
    from urllib.parse import urlparse, unquote
    bad = 0
    total = 0
    for page in DOCS.rglob("*.html"):
        html = page.read_text(encoding="utf-8")
        for ref in re.findall(r'(?:href|src)="([^"]+)"', html):
            u = urlparse(ref)
            if u.scheme or ref.startswith("#") or ref.startswith("mailto:") or ref.startswith("//"):
                continue
            total += 1
            target = (page.parent / unquote(u.path)).resolve()
            if target.is_dir():
                target = target / "index.html"
            if not target.exists():
                bad += 1
                print(f"BROKEN: {page.relative_to(DOCS)} -> {ref}")
    print(f"local links checked: {total}, broken: {bad}")
    return bad


def main() -> None:
    lectures = []
    for spec in LECTURES:
        text = (ROOT / spec["file"]).read_text(encoding="utf-8")
        item = dict(spec)
        item["text"] = text
        item["title"] = title_from(text)
        item["words"] = word_count(text)
        lectures.append(item)

    if DOCS.exists():
        shutil.rmtree(DOCS)
    ASSETS.mkdir(parents=True)
    shutil.copyfile(STYLE_SRC, ASSETS / "style.css")
    shutil.copytree(STYLE_SRC.parent / "fonts", ASSETS / "fonts")
    (ASSETS / "pygments.css").write_text("\n".join(l for l in FORMATTER.get_style_defs(".highlight").splitlines() if "linenos" not in l and ".hll" not in l), encoding="utf-8")
    (DOCS / ".nojekyll").write_text("", encoding="utf-8")
    references = []
    for spec in REFERENCES:
        text = (ROOT / spec["file"]).read_text(encoding="utf-8")
        item = dict(spec)
        item["text"] = text
        item["title"] = title_from(text)
        item["words"] = word_count(text)
        references.append(item)
    (DOCS / "index.html").write_text(build_index(lectures, references), encoding="utf-8")
    for j, ref in enumerate(references):
        d = DOCS / ref["slug"]
        d.mkdir()
        (d / "index.html").write_text(build_reference(references, j), encoding="utf-8")
        print(f"wrote {ref['slug']} ({ref['words']} words, title={ref['title']})")
    (DOCS / "404.html").write_text(build_404(), encoding="utf-8")
    for i, lec in enumerate(lectures):
        d = DOCS / lec["slug"]
        d.mkdir()
        (d / "index.html").write_text(build_lecture(lectures, i), encoding="utf-8")
        print(f"wrote {lec['slug']} ({lec['words']} words, title={lec['title']})")
    SLIDES_SRC = SLIDES_DIR
    if SLIDES_SRC.exists():
        for sub in SLIDES_SRC.iterdir():
            if sub.is_dir() and (sub.name == "assets" or sub.name[:2].isdigit()):
                shutil.copytree(sub, DOCS / "slides" / sub.name)
    MEDIA_SRC = ROOT / "site" / "media"
    if MEDIA_SRC.exists():
        shutil.copytree(MEDIA_SRC, DOCS / "media")
    build_looking_inside()
    print(f"built {len(lectures)} lectures into {DOCS}")
    check_local_links()


if __name__ == "__main__":
    main()
