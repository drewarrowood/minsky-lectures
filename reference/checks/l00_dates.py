"""Lecture 0 check (trust level: compiled). For each date in the itinerary, confirm that
the exact supporting string appears in the source file cited. Disagreements are checked
on both sides. Normalisation: whitespace and quote styles removed, lower case."""
import re, unicodedata, html, os
S='/workspace/minsky-lectures/reference/sources/'; SEED='/workspace/minsky-seed/sources/'; R='/workspace/minsky-likeness/reading/txt/'
def norm(s):
    s=unicodedata.normalize('NFKC',html.unescape(s))
    s=re.sub(r'<[^>]+>',' ',s)
    for a in '’‘“”"\'': s=s.replace(a,'')
    s=s.replace('–','-').replace('—','-')
    return re.sub(r'\s+','',s).lower()
C=[ # (claim, file, string)
 ('born NYC Aug 9 1927', SEED+'S01-acm-turing-award-minsky.md', 'BIRTH: New York City, August 9, 1927'),
 ('died Boston Jan 24 2016', SEED+'S01-acm-turing-award-minsky.md', 'DEATH: Boston, January 24, 2016'),
 ('Navy 1944-45', SEED+'S01-acm-turing-award-minsky.md', 'United States Navy (1944–45)'),
 ('Navy: finished school spring 1944', S+'wos/wos-013.txt', 'I finished school in 1944'),
 ('Harvard BA 1950, Princeton PhD 1954', SEED+'S01-acm-turing-award-minsky.md', 'Harvard University, B.A. Mathematics (1950); Princeton University, Ph.D. Mathematics (1954)'),
 ('SNARC 1951 (own page)', S+'mirror-minskybiog.html', 'In 1951 he built the first randomly wired neural network learning machine'),
 ('SNARC 1951 first year at Princeton (obituary)', SEED+'S16-mit-news-obituary-2016-extract.md', 'In 1951, his first year at Princeton'),
 ('SNARC funding: AFOSR (2011 interview)', S+'wos/wos-136.txt', 'Air Force Office of Scientific Research'),
 ('SNARC funding: ONR (Wikipedia)', S+'wiki-SNARC-full.txt', 'Office of Naval Research'),
 ('thesis recommended Dec 1953 (image-verified)', S+'phd-verified-quotes.md', 'December 1953'),
 ('Junior Fellow 1954-57', SEED+'S01-acm-turing-award-minsky.md', 'Junior Fellow, Harvard Society of Fellows (1954–1957)'),
 ('confocal 1955 (memoir)', R+'ConfocalMemoir.txt', 'inventing the confocal scanning microscope in 1955'),
 ('confocal 1956 (own page)', S+'mirror-minskybiog.html', 'In 1956, when a Junior Fellow at Harvard'),
 ('patent filed Nov 7 1957', R+'US3013467.txt', '1957'),
 ('patent granted Dec 19 1961', R+'US3013467.txt', 'Dec. 19, 1961'),
 ('Dartmouth proposal Aug 31 1955', R+'dartmouth.txt', 'August 31, 1955'),
 ('Dartmouth summer 1956', R+'dartmouth.txt', 'during the summer of 1956'),
 ('Lincoln 1957-58 (ACM)', SEED+'S01-acm-turing-award-minsky.md', 'Lincoln Laboratory (1957–1958)'),
 ('Lincoln 58, MIT 59 (1989 interview)', S+'norberg-1989-oh179.txt', "I went to Lincoln in '58, MIT in '59"),
 ('MIT faculty from 1959 (ACM)', SEED+'S01-acm-turing-award-minsky.md', 'Faculty, M.I.T., (from 1959)'),
 ('AI Lab early 1960s (ACM)', SEED+'S01-acm-turing-award-minsky.md', 'In the early 1960s, Minsky, along with John McCarthy, founded'),
 ('Steps received Oct 24 1960', R+'steps.txt', 'October24, 1960'),
 ('Turing Award 1969 header', SEED+'S01-acm-turing-award-minsky.md', 'Marvin Minsky — United States – 1969'),
 ('Turing Award (1970) honours line', SEED+'S01-acm-turing-award-minsky.md', 'Turing Award, Association for Computing Machinery (1970)'),
 ('Frames memo June 1974', SEED+'S06-frames-memo-306-extract.md', '1974'),
 ('K-lines AIM-516 June 1979', S+'aim-516-klines.txt', 'June, 1979'),
 ('Society of Mind 1985 (ACM)', SEED+'S01-acm-turing-award-minsky.md', 'In 1985, frames, k-lines and many other ideas came together'),
 ('Society of Mind 1986 (archive.org metadata)', S+'archive-som-meta.json', '"date":"1986"'),
 ('Emotion Machine 2006 (ACM)', SEED+'S01-acm-turing-award-minsky.md', 'In 2006, Minsky published a second seminal book'),
]
out=[]; ok_all=True
for claim,f,s in C:
    try: t=norm(open(f,encoding='utf-8',errors='replace').read())
    except FileNotFoundError: t=''
    ok = norm(s) in t; ok_all &= ok
    out.append(f"{'FOUND  ' if ok else 'MISSING'} {claim}  [{os.path.basename(f)}]")
out.append('ALL FOUND' if ok_all else 'SOME MISSING')
print('\n'.join(out))
open('/workspace/minsky-lectures/reference/checks/l00_dates_output.txt','w').write('\n'.join(out)+'\n')
