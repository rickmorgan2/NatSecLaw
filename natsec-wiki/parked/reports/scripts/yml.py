import json,re,datetime as dt
rows=json.load(open('rp/rows.json',encoding='utf-8'))
titles=json.load(open('rp/titles.json'))
PROPER=['Department of Defense','Department of Energy','Central Intelligence Agency','National Oceanic and Atmospheric Administration','Army','Navy','Air Force','Coast Guard','Defense Nuclear Facilities Safety Board','Naval Petroleum Reserves','Maritime Administration','Comptroller General','Comprehensive Outbound Investment National Security Act of 2025','DFC Modernization and Reauthorization Act of 2025','Government Accountability Office','Pacific','TAP','Arctic','Caribbean','Great Lakes','Congress']
def sc(s):
    s=s.capitalize()
    for p in PROPER: s=re.sub(re.escape(p),p,s,flags=re.I)
    return s
# section -> (division, title)
tl=[(int(f),r,sc(n)) for r,n,f in titles if f]
tl.sort()
def title_of(sec):
    n=int(re.match(r'\d+',sec).group()); cur=None
    for f,r,nm in tl:
        if f<=n: cur=(r,nm)
    return cur
GENERIC=re.compile(r'^(in general|report|reports|report required|requirement|reports? to congress|elements|submission( to congress)?|reporting requirements?|report requirement|general|contents)$',re.I)
bysec={}
for r in rows: bysec.setdefault(r['sec'],[]).append(r)
def q(s): return '"'+s.replace('\\','\\\\').replace('"','\\"')+'"'
L=[]
L.append('# Reports to Congress required by the NDAA for fiscal 2026 (Pub. L. 119-60). Built from the GovInfo text of the law')
L.append('# by a script, then checked by hand; see LOG.md. One entry per report. due: first deadline counted from enactment')
L.append('# (December 18, 2025) or a date in the law; after: the event a deadline runs from; every: how often it recurs.')
L.append('# link: a public copy of the report. Status is computed from these and as_of.')
L.append('fy: 2026'); L.append('public_law: "119-60"'); L.append('volume: 139'); L.append('enacted: 2025-12-18'); L.append('as_of: 2026-12-11')
L.append('reports:')
for r in rows:
    sec=r['sec']; same=bysec[sec]
    t=title_of(sec)
    lab=r.get('label')
    if lab and (len(same)==1 or GENERIC.match(lab.strip())): lab=None
    if lab: lab=sc(lab.strip())
    L.append(f'  - section: "{sec}"')
    L.append(f'    page: {r["page"]}')
    L.append(f'    div: {r["div"]}')
    L.append(f'    title: {q(r["title"])}')
    L.append(f'    group: {q("Title "+t[0]+": "+t[1])}')
    if lab: L.append(f'    part: {q(lab)}')
    if r['kind'] not in ('report','update','summary','copy','list','description','budget','justification','review','study','analysis','evaluation'): L.append(f'    kind: {r["kind"]}')
    if r['gao']: L.append('    by: GAO')
    if r['due']: L.append(f'    due: {r["due"]}')
    if r.get('trigger') and not r['due']:
        tr=r['trigger'].rstrip('.').strip()
        tr=tr[0].lower()+tr[1:] if not tr.startswith(('Upon','If','After','Following')) else tr[0].lower()+tr[1:]
        L.append(f'    after: {q(tr)}')
    if r['freq']: L.append(f'    every: {q(r["freq"])}')
    if r.get('note'): L.append(f'    note: {q(r["note"])}')
    if sec=='7401':
        L.append('    link: https://www.gao.gov/products/gao-26-108533')
        L.append('    link_text: "GAO-26-108533, September 29, 2026"')
open('rp/ndaa_reports.yml','w',encoding='utf-8').write('\n'.join(L)+'\n')
print(len(rows))
