import re, csv, os
base='/home/hatch/workspace/projects/agriRank'
facts=open(f'{base}/facts.md').read()
entries={}
for m in re.finditer(r'^- `([a-z_]+)` — (.+)\n  - usage: `(.+)`$',facts,re.M):
    entries[m.group(1)]=(m.group(2).strip(),m.group(3).strip())
plan=open(f'{base}/infographics-en/panel-plan.txt').read().splitlines()
out=['---','title: "agriRank 0.99.0.9007 — Cheatsheet of exported functions"',
'subtitle: "122 exports | GPL-3 | R >= 4.1.0 | remotes::install_github(\\"wep69/agriRank\\")"',
'geometry: margin=1.4cm','fontsize: 9pt','---','']
rows=[]
for line in plan:
    head,funcs=line.split(': ',1)
    out.append(f'## {head}\n')
    out.append('| Function | Purpose | Signature (from Rd usage) |')
    out.append('|---|---|---|')
    for f in funcs.split():
        title,usage=entries[f]
        # shorten usage to own call if grouped Rd
        mm=re.search(rf'\b{f}\s*\([^)]*\)',usage)
        sig=mm.group(0) if mm else usage
        if len(sig)>150: sig=sig[:147]+'...'
        esc=lambda s:s.replace('|','\\|')
        out.append(f'| `{f}` | {esc(title)} | `{esc(sig)}` |')
        rows.append((head,f,title,sig))
    out.append('')
out.append('Declared limits: `native_wild` backend is EXPERIMENTAL; validation-plan gates are pending, not completed evidence; README examples 2-4 need Suggests (rankFD, mgcv, permuco); MCAR/MAR missingness is a scientific assumption.')
os.makedirs(f'{base}/infographics-en/staging/cheatsheet',exist_ok=True)
open(f'{base}/infographics-en/staging/cheatsheet/cheatsheet.md','w').write('\n'.join(out))
with open(f'{base}/infographics-en/staging/cheatsheet/coverage_map.csv','w',newline='') as fh:
    w=csv.writer(fh); w.writerow(['panel','function','purpose','signature']); w.writerows(rows)
print(len(rows),'rows')
