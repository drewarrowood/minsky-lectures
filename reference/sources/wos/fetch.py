import re,html,time,subprocess,datetime
out=open('INDEX.tsv','w')
for n in range(1,152):
    url=f'https://www.webofstories.com/play/marvin.minsky/{n}'
    r=subprocess.run(['curl','-sL','-A','Mozilla/5.0',url],capture_output=True,text=True,errors='ignore')
    t=r.stdout
    title=re.search(r'<title>(.*?)</title>',t,re.S)
    title=re.sub(r'\s+',' ',html.unescape(title.group(1))).strip() if title else ''
    i=t.find('transcriptTabContent" style'); seg=t[i:i+25000]
    ps=re.findall(r'<p>(.*?)</p>',seg,re.S)
    txt='\n\n'.join(re.sub(r'\s+',' ',html.unescape(re.sub(r'<[^>]+>','',p))).strip() for p in ps)
    txt=txt.split('Marvin Minsky (1927-2016) was one of')[0].strip()
    rec=re.search(r'Date story recorded:\s*([^<\n]+)',t)
    open(f'wos-{n:03d}.txt','w').write(f'URL: {url}\nFetched: {datetime.datetime.now():%Y-%m-%d %H:%M} ET\nTitle: {title}\n\n{txt}\n')
    out.write(f'{n}\t{title}\t{url}\n'); out.flush()
    time.sleep(0.7)
open('done.txt','w').write('DONE')
