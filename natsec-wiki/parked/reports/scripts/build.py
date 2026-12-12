# Build the list of reports to Congress required by Pub. L. 119-60 (FY2026 NDAA)
import re,json,html,datetime as dt
raw=open('ss/plaw60.htm',encoding='utf-8',errors='replace').read()
t=html.unescape(re.sub(r'<[^>]+>','',raw))
t=re.sub(r'<<NOTE:.*?>>','',t,flags=re.S)
body_start=t.find('TITLE I--PROCUREMENT',t.find('SEC. 5. JOINT EXPLANATORY'))
pages=[(m.start(),int(m.group(1))) for m in re.finditer(r'\[\[Page 139 STAT\. (\d+)\]\]',t)]
def page_at(pos):
    p=None
    for s,n in pages:
        if s<=pos: p=n
        else: break
    return p
heads=[m for m in re.finditer(r'(?m)^\s*SEC\. (\d+[A-Z]*)\s*\. *([^\n]*)',t) if m.start()>body_start]
toc={}
for m in re.finditer(r'Sec\. (\d+[A-Z]*)\. ((?:(?!Sec\. \d)[^\n]|\n(?!\s*\n))+?)\.\s*\n',t[:body_start]):
    toc.setdefault(m.group(1),re.sub(r'\s+',' ',m.group(2)).strip().replace('long- range','long-range').replace('REAL- TIME','real-time'))
flat_all=re.sub(r'\s+',' ',t)
ACTS=sorted(set(re.findall(r"may be cited as the ``([^']+?)''",flat_all)))
SELF=r'(?:this Act|this section|this subsection|this title|this subtitle|this division|this part|'+'|'.join(re.escape('the '+a) for a in ACTS)+r')'
def div(n):
    n=int(re.match(r'\d+',n).group())
    for lim,d in zip([2000,3000,4000,5000,6000,7000,8000,10**9],'ABCDEFGH'):
        if n<lim: return d
EN=dt.date(2025,12,18)
W={'one':1,'two':2,'three':3,'four':4,'five':5,'six':6,'seven':7,'eight':8,'nine':9,'ten':10,'twelve':12,'eighteen':18}
NOUNS=r'report|plan|strategy|roadmap|assessment|review|study|analysis|evaluation|update|briefing|certification|notification|notice|summary|list|description|copy|budget|framework|justification'
VB=r'(?:\b(?:shall|will|must)\b(?:(?!\bshall\b)[^.;]){0,140}?|\(\w+\)\s+|\band\s+)(?:jointly\s+|annually\s+|also\s+|thereafter\s+)*(?:submit|transmit|provide|deliver)\s+'
OBJ=r'(?:a|an|the|each|any|such)\s+(?:[\w,-]+\s+){0,6}?(?:'+NOUNS+r')s?'
CL=re.compile(VB+r'(?:(?P<pre>'+OBJ+r')\s+to\s+(?P<to3>(?:(?!\bshall\b)[^.;]){0,250})|to\s+(?P<to>(?:(?!\bshall\b)[^.]){0,300}?)(?:\s+|,\s+)(?P<obj>'+OBJ+r')\b|(?P<to4>the [^.;]{0,200}?) with (?P<obj4>'+OBJ+r'))|(?P<pas>(?:a|an|the)\s+(?:[\w-]+\s+){0,4}?reports?)\s+shall\s+be\s+submitted\s+to\s+(?P<to2>[^.]{0,250})',re.I)
CONG=re.compile(r'Committee|congressional|Congress\b|Senate|House of Representatives|leadership',re.I)
DL=re.compile(r'[Nn]ot later than (?:the date that is )?(\d+|one|two|three|four|five|six|seven|eight|nine|ten|twelve|eighteen) (days?|months?|years?) (after|before) ([^,;]{0,160})|[Nn]ot later than ((?:January|February|March|April|May|June|July|August|September|October|November|December) \d+, 20\d\d)')
def add(n,u):
    n=W.get(n) or int(n)
    if u.startswith('day'): return EN+dt.timedelta(days=n)
    if u.startswith('month'):
        y,mo=divmod(EN.month-1+n,12); return dt.date(EN.year+y,mo+1,EN.day)
    return dt.date(EN.year+n,EN.month,EN.day)
def freq(s):
    s=s.lower()
    if re.search(r'every 90 days|quarter',s): return 'quarterly'
    if re.search(r'semiannual|biannual|every 180 days|every 6 months|every six months|twice',s): return 'twice a year'
    if re.search(r'biennial|every two years|every 2 years|even-numbered|odd-numbered',s): return 'every two years'
    if re.search(r'every third year|every (three|3) years|triennial',s): return 'every three years'
    if re.search(r'every fourth year|every (four|4) years|quadrennial',s): return 'every four years'
    if re.search(r'every (five|5) years|every fifth year',s): return 'every five years'
    if re.search(r'annual|each year|every year|each fiscal year|each of fiscal years|every 365 days|of each of',s): return 'yearly'
    if re.search(r'monthly|each month',s): return 'monthly'
    return None
rows=[]
for i,m in enumerate(heads):
    sec=m.group(1)
    if sec=='3111': continue
    end=heads[i+1].start() if i+1<len(heads) else len(t)
    flat=re.sub(r'\[\[Page 139 STAT\. \d+\]\]',' ',t[m.start():end]); flat=re.sub(r'\s+',' ',flat)
    seen=set()
    for c in CL.finditer(flat):
        to=c.group('to') or c.group('to2') or c.group('to3') or c.group('to4') or ''
        obj=(c.group('obj') or c.group('pre') or c.group('pas') or c.group('obj4') or '').lower()
        if not CONG.search(to) or re.search(r'briefing|certification|notification|notice',obj): continue
        s0=max(flat.rfind('.--',0,c.start()),flat.rfind('. ',0,c.start()),flat.rfind('; ',0,c.start()),flat.rfind(':',0,c.start()))
        e=flat.find('. ',c.end()); e=len(flat) if e<0 else e
        lead=flat[s0+1:c.start()]
        if re.match(r'\s*(and\s+)?(\(\w+\)\s*)?$',lead) or c.group(0)[:1] in '(a':
            k=flat.rfind('shall--',max(0,c.start()-3000),c.start())
            if k>0: s0=max(flat.rfind('.--',0,k),flat.rfind('. ',0,k),flat.rfind(':',0,k))
        sent=flat[s0+1:e+1].strip().lstrip('-').strip()
        if sent in seen: continue
        seen.add(sent)
        hd=re.findall(r"\((?:\w+)\) (?:``)?([A-Z][\w ,'/-]{1,70}?)\.--",flat[max(0,s0-400):s0+3])
        label=hd[-1] if hd else None
        dues=[];trig=None
        for d in DL.finditer(sent):
            if d.group(5): dues.append(dt.datetime.strptime(d.group(5),'%B %d, %Y').date())
            elif d.group(3)=='after' and re.match(r'(the )?(date of )?(the )?enactment of ('+SELF+r'|the Act)\b',d.group(4)): dues.append(add(d.group(1),d.group(2)))
            elif not trig: trig=re.sub(r'^[Nn]ot later than ','',d.group(0)).strip()
        if not dues:
            mm=re.search(r'[Nn]ot later than (January|February|March|April|May|June|July|August|September|October|November|December) (\d+),? (?:of )?each (?:year|fiscal year)|[Nn]ot later than (January|February|March|April|May|June|July|August|September|October|November|December) (\d+) of each of (20\d\d)',sent)
            if mm:
                if mm.group(1): d=dt.datetime.strptime(f'{mm.group(1)} {mm.group(2)} {EN.year}','%B %d %Y').date(); d=d if d>EN else d.replace(year=EN.year+1)
                else: d=dt.datetime.strptime(f'{mm.group(3)} {mm.group(4)} {mm.group(5)}','%B %d %Y').date()
                dues.append(d)
        bud=bool(re.search(r'budget (of the President|request|justification)|section 1105',sent))
        if not dues and not trig and bud: trig='with the budget request'
        if not dues and not trig:
            mm=re.search(r'(Upon|After|Following|Within \d+ days (after|of)|If) [^,]{3,140}',sent)
            if mm: trig=mm.group(0)
        pre=sent[:max(0,c.start()-(s0+1))+5] if False else sent
        fm=None
        for mm in re.finditer(r"(?:^|, |-- |\) |\.--)(?:``)?((?:[Tt]he |[Ee]ach )?(?:Secretary|Comptroller General|Director|Commandant|President|Administrator|Under Secretary|Chief|Commander|Chairman|Chair|Inspector General|Attorney General|Corporation|Board|Commission|Working Group|Assistant Secretary|Deputy|Superintendent|head of|Executive|United States Trade|Federal|Chief Information|Secretaries)[^,;]{0,140}?)(?:, (?:in (?:coordination|consultation) with|acting through|with the concurrence of|jointly with)[^,]{0,160},)?(?:, as appropriate,)? (?:shall|will|must)\b",sent):
            fm=mm.group(1); break
        frm=re.sub(r"^([Tt]he|[Ee]ach) ",'',fm).strip() if fm else None
        rows.append(dict(sec=sec,div=div(sec),title=toc.get(sec,''),page=page_at(m.start()),label=label,kind=obj.split()[-1].rstrip('s') if obj else 'report',
            due=str(min(dues)) if dues else None, freq=freq(sent), trigger=trig, gao=bool(frm and 'Comptroller General' in frm), frm=frm, text=sent[:1200]))
# hand checks against the text (December 11, 2026)
def fix(sec,i=0,**kw):
    rr=[r for r in rows if r['sec']==sec]; rr[i].update(kw)
fix('131',due='2026-03-18',note='No money may go to new ships in the program until the report is in.')
fix('1247',due='2026-04-17',trigger=None,note='The law says "120 after the date of the enactment"; read here as 120 days.')
fix('1070',1,freq='twice a year',trigger='180 days after the first report, then every 180 days while the border emergency lasts')
fix('906',1,due='2028-03-28',trigger=None)
fix('363',due='2026-04-30',trigger=None,freq='quarterly')
def addrow(sec,kind,due,freq=None,trigger=None,note=None,text='',frm=None):
    m=[h for h in heads if h.group(1)==sec][0]
    rows.append(dict(sec=sec,div=div(sec),title=toc[sec],page=page_at(m.start()),label=None,kind=kind,due=due,freq=freq,trigger=trigger,gao=False,frm=frm,text=text,note=note))
addrow('2817','report','2026-12-18',frm='Secretary of Defense',note='Only if the Secretary does not carry out the GAO recommendations named in the section.')
addrow('6403','plan','2026-04-17',frm='Director of National Intelligence')
addrow('6622','report','2026-08-15',frm='Director of National Intelligence')
addrow('6712','report','2026-03-18',freq='yearly',frm='Secretary of State, Director of the FBI, and Director of National Intelligence')
rows.sort(key=lambda r:(int(re.match(r'\d+',r['sec']).group()),r['sec']))
json.dump(rows,open('rp/rows.json','w',encoding='utf-8'),ensure_ascii=False,indent=0)
from collections import Counter
print(len(rows),'reports in',len({r['sec'] for r in rows}),'sections')
print('dated',sum(1 for r in rows if r['due']),'trigger only',sum(1 for r in rows if not r['due'] and r['trigger']),'recurring no date',sum(1 for r in rows if not r['due'] and not r['trigger'] and r['freq']),'neither',sum(1 for r in rows if not r['due'] and not r['trigger'] and not r['freq']))
print(Counter(r['div'] for r in rows), 'GAO',sum(r['gao'] for r in rows))
