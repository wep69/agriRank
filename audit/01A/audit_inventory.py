#!/usr/bin/env python3
"""Static inventory; not an R parser or coverage tool. Usage: python audit_inventory.py PACKAGE OUTPUT"""
import re,sys,csv,json,hashlib
from pathlib import Path
p=Path(sys.argv[1]); o=Path(sys.argv[2]); o.mkdir(parents=True,exist_ok=True)
def write(name,rows,fields):
    with (o/name).open('w',encoding='utf-8',newline='') as f:
        w=csv.DictWriter(f,fieldnames=fields); w.writeheader(); w.writerows(rows)
def digest(b): return hashlib.sha256(b).hexdigest()
ns=(p/'NAMESPACE').read_text(); exports=re.findall(r'^export\(([^)]+)\)',ns,re.M); s3=re.findall(r'^S3method\(([^,]+),([^)]+)\)',ns,re.M)
rd={}; tests={f.name:f.read_text(encoding='utf-8') for f in sorted((p/'tests/testthat').glob('test-*.R'))}; vg={f.name:f.read_text(encoding='utf-8') for f in sorted((p/'vignettes').glob('*.Rmd'))}
for f in sorted((p/'man').glob('*.Rd')):
    for alias in re.findall(r'\\alias\{([^}]+)\}',f.read_text(encoding='utf-8')): rd.setdefault(alias,[]).append(f.name)
def signature(s,start):
    depth=0; quote=None; esc=False; comment=False
    for i in range(start,len(s)):
        c=s[i]
        if comment:
            if c=='\n': comment=False
            continue
        if quote:
            if esc: esc=False
            elif c=='\\': esc=True
            elif c==quote: quote=None
        elif c in '"\'`': quote=c
        elif c=='#': comment=True
        elif c=='(': depth+=1
        elif c==')':
            depth-=1
            if depth==0: return s[start:i+1]
    raise ValueError('Unclosed formals')
rows=[]
for f in sorted((p/'R').glob('*.R')):
    s=f.read_text(encoding='utf-8'); matches=list(re.finditer(r'^([A-Za-z0-9_.]+|`[^`]+`)\s*<-\s*function\s*(\()',s,re.M))
    for m in matches:
        name=m[1].strip('`'); pat=r'(?<![\w.])'+re.escape(name)+r'\s*\('
        rows.append(dict(function=name,file='R/'+f.name,line=s.count('\n',0,m.start())+1,visibility='export' if name in exports else 'S3' if name in [a+'.'+b for a,b in s3] else 'internal',signature=signature(s,m.start(2)),rd=';'.join(rd.get(name,[])),test_call_files=';'.join(k for k,v in tests.items() if re.search(pat,v)),vignette_call_files=';'.join(k for k,v in vg.items() if re.search(pat,v))))
by={r['function']:r for r in rows}; missing=[n for n in exports if n not in by]; missing_s3=[a+'.'+b for a,b in s3 if a+'.'+b not in by]
write('function_inventory.csv',rows,list(rows[0])); api=[by[n] for n in exports if n in by]; write('public_api.csv',api,list(rows[0])); write('s3_registry.csv',[dict(generic=a,**{'class':b},implementation=a+'.'+b,definition_found=a+'.'+b in by) for a,b in s3],['generic','class','implementation','definition_found'])
files=[]
for f in sorted(p.rglob('*')):
    if f.is_file() and f.relative_to(p).parts[0] not in ('audit','.git'):
        files.append(dict(path=f.relative_to(p).as_posix(),bytes=f.stat().st_size,sha256=digest(f.read_bytes())))
write('file_manifest.csv',files,['path','bytes','sha256'])
summary=dict(exports=len(exports),s3=len(s3),functions=len(rows),r_files=len(list((p/'R').glob('*.R'))),rd_files=len(list((p/'man').glob('*.Rd'))),test_files=len(tests),vignettes=len(vg),missing_export_definitions=missing,missing_s3_definitions=missing_s3,missing_export_rd=[n for n in exports if not rd.get(n)],exports_without_literal_test_call=[r['function'] for r in api if not r['test_call_files']],exports_without_literal_vignette_call=[r['function'] for r in api if not r['vignette_call_files']],namespace_sha256=digest(ns.encode()),manifest_files=len(files))
(o/'summary.json').write_text(json.dumps(summary,indent=2)+'\n'); print(json.dumps(summary,indent=2))
