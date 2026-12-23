#!/usr/bin/env python3
"""Local release workflow. Python 3.10+, standard library only. No uploads."""
import argparse, csv, datetime as dt, hashlib, json, os, pathlib as pl, re, shutil, subprocess, sys, tarfile, zipfile
P = pl.Path
HERE = P(__file__).resolve().parent
GATES = {
 'G01':'Inventario, escopo e riscos; nenhum risco critico aberto para metodo declarado estavel',
 'G02':'Estimandos, delineamentos, estratos e randomizacao; referencias verificadas',
 'G03':'Oraculos, invariancia e testes negativos; revisar todos os skips e warnings',
 'G04':'Calibracao de erro tipo I, poder, cobertura, multiplicidade e MCSE; tolerancias predefinidas',
 'G05':'Bootstrap: unidades, pesos, reajuste, falhas, BCa, studentizado e casos nao regulares',
 'G06':'Regressoes: convergencia, suporte, dependencia, validacao e otimos',
 'G07':'Comparacoes e equivalencia, ART-C, letras e familias de testes',
 'G08':'Benchmarks com estimandos comparaveis; diferencas justificadas',
 'G09':'Tres exemplos contrastantes executados por cada uma das 122 funcoes',
 'G10':'Vinhetas executadas HTML/PDF; revisar chunks condicionais, erros e avisos',
 'G11':'Revisao editorial das 12 verificacoes visuais e exportacoes',
 'G12':'Instalacao limpa, integridade do artefato, metadados e dependencias',
 'G13':'API e S3; compatibilidade retrospectiva',
 'G14':'R CMD check sem ERROR/WARNING/NOTE; revisar logs e testes ignorados',
 'G15':'Reprodutibilidade serial/paralela, versoes, seeds e ambiente',
 'G16':'Rastreabilidade das correcoes, limitacoes e ausencia de regressao',
 'G17':'Documentacao e materiais finais coerentes com a versao; licenca e citacao',
 'G18':'Revisao final cientifica e tecnica; autorizacao explicita de distribuicao local'}
# All gates are local. A passing script is necessary, never sufficient.
def sha(p):
 h=hashlib.sha256()
 with p.open('rb') as f:
  for b in iter(lambda:f.read(1<<20),b''): h.update(b)
 return h.hexdigest()
def files(p, exclude=()):
 result={}
 for f in sorted(p.rglob('*')):
  if f.is_symlink(): raise ValueError(f'Symlink not allowed: {f}')
  rel=f.relative_to(p).as_posix()
  if f.is_file() and not any(rel==x or rel.startswith(x+'/') for x in exclude): result[rel]=sha(f)
 return result
def digest(obj): return hashlib.sha256(json.dumps(obj,sort_keys=True,ensure_ascii=True).encode()).hexdigest()
def writej(p,obj): p.write_text(json.dumps(obj,indent=2,ensure_ascii=False)+'\n',encoding='utf-8')
def readj(p): return json.loads(p.read_text(encoding='utf-8'))
def version(root):
 s=(root/'DESCRIPTION').read_text(encoding='utf-8'); return re.search(r'^Version:\s*(\S+)',s,re.M).group(1)
def separate(root,out):
 if root==out or root in out.parents or out in root.parents: raise ValueError('Use sibling directories, outside the source tree.')
def newdir(p):
 if p.exists(): raise ValueError(f'Choose a NEW directory: {p}')
 p.mkdir(parents=True)
def readcsv(p):
 with p.open(encoding='utf-8-sig',newline='') as f: return list(csv.DictReader(f))
def writecsv(p,rows):
 with p.open('w',encoding='utf-8-sig',newline='') as f:
  w=csv.DictWriter(f,fieldnames=list(rows[0]));w.writeheader();w.writerows(rows)
def nonempty(p): return p.is_file() and p.stat().st_size>0
def valid_rows(p,n,field='status',value='pass'):
 rows=readcsv(p); return len(rows)==n and all(r[field]==value for r in rows)
def find_r(arg):
 x=arg or shutil.which('Rscript.exe') or shutil.which('Rscript')
 if not x: raise ValueError('Rscript not found. Pass --rscript with its full path.')
 rs=P(x).resolve(); r=rs.with_name('R.exe' if os.name=='nt' else 'R');
 if not rs.is_file() or not r.is_file(): raise ValueError('Rscript and R must be in same bin folder.')
 return str(rs),str(r)
def validate(a):
 root=P(a.source).resolve(); out=P(a.out).resolve(); separate(root,out); v=version(root); rs,r=find_r(a.rscript); newdir(out)
 manifest=files(root); source_hash=digest(manifest); writej(out/'source_manifest.json',manifest)
 lib=out/'library';lib.mkdir(); env=os.environ.copy();env.update(R_LIBS_USER=str(lib),R_LIBS=str(lib),R_LIBS_SITE='',AGRIRANK_RUN_VIGNETTES='1',_R_CHECK_FORCE_SUGGESTS_='true',R_ENVIRON_USER='',R_PROFILE_USER='',PYTHONUTF8='1'); rows=[]
 # Include validator implementation hashes as part of machine record.
 validator_hash=digest(files(HERE,('__pycache__',)))
 def record(id,status,code,detail=''):
  rows.append(dict(stage=id,status=status,exit_code=code,detail=detail));writecsv(out/'ledger.csv',rows)
 def run(id,cmd,cwd=out,extra=None):
  print('Running',id,flush=True); log=out/(id+'.log');code=127
  try:
   with log.open('wb') as f:
    f.write((repr(cmd)+'\n').encode('utf-8'));f.flush();code=subprocess.run(list(map(str,cmd)),cwd=cwd,env=env,stdout=f,stderr=subprocess.STDOUT,check=False).returncode
  except OSError as e: log.write_text(str(e),encoding='utf-8')
  ok=code==0
  if ok and extra:
   try: ok=bool(extra())
   except Exception as e: ok=False; (out/(id+'-assertion.txt')).write_text(str(e),encoding='utf-8')
  record(id,'pass' if ok else 'fail',code,log.name);return ok
 def rr(id,script,*args,**kw): return run(id,[rs,'--vanilla',script,*args],**kw)
 def finish():
  unchanged=files(root)==manifest;record('source-unchanged','pass' if unchanged else 'fail',0 if unchanged else 1)
  expected=['preflight','static-api','dependencies','build','install','installed-api','check','oracles','benchmark','examples','visual','render','sim-effects','sim-designs','source-unchanged']
  statuses={x['stage']:x['status'] for x in rows}; ok=(a.mode=='full' and all(statuses.get(k)=='pass' for k in expected))
  for k in expected:
   if k not in statuses: record(k,'not_run',None,'Not executed or pilot only')
  summary=dict(version=v,mode=a.mode,source_sha256=source_hash,validator_sha256=validator_hash,technical_pass=ok,replications=a.M,bootstrap=a.B,design_replications=a.design_M,created=dt.datetime.now(dt.timezone.utc).isoformat())
  writej(out/'summary.json',summary)
  evidence=files(out,('library','review','evidence_manifest.json'));writej(out/'evidence_manifest.json',evidence)
  review=out/'review';review.mkdir();writej(review/'binding.json',dict(source_sha256=source_hash,evidence_sha256=digest(evidence),version=v));writecsv(review/'gates.csv',[dict(gate=k,criterion=t,status='pending',reviewer='',evidence='',rationale='') for k,t in GATES.items()]);shutil.copyfile(root/'audit/12F/review_checklist.csv',review/'visual_checklist.csv');shutil.copyfile(root/'audit/02F/MATRIZ_IMPLEMENTACAO.csv',review/'historical_risks.csv');
  exports=re.findall(r'^export\(([^)]+)\)',(root/'NAMESPACE').read_text(encoding='utf-8'),re.M);writecsv(review/'examples_coverage.csv',[dict(function=n,scenario_1='',scenario_2='',scenario_3='',evidence_1='',evidence_2='',evidence_3='',status='pending',reviewer='') for n in exports])
  print('Technical result:', 'PASS; manual review still required' if ok else 'NOT APPROVED',flush=True);return 0 if ok else 1
 # Preserve all failure logs; stop on prerequisites only.
 if not rr('preflight',HERE/'preflight.R',root,out): return finish()
 if not run('static-api',[sys.executable,root/'audit/12E/check_static.py',root]): return finish()
 if a.install_deps:
  # Installer runs in its own process; recheck in a fresh process to avoid stale loaded namespaces.
  rr('install-dependencies',HERE/'dependencies.R',root,out/'dependency-install-attempt.csv','--install')
 if not rr('dependencies',HERE/'dependencies.R',root,out/'dependencies.csv'): return finish()
 # Build from a disposable copy, so original sources cannot be overwritten by knitr.
 buildroot=out/'build-source';shutil.copytree(root,buildroot)
 tar=out/f'agriRank_{v}.tar.gz'
 if not run('build',[r,'CMD','build',buildroot],extra=lambda:nonempty(tar)): return finish()
 if not run('install',[r,'CMD','INSTALL',f'--library={lib}',tar]): return finish()
 rr('installed-api',root/'audit/12E/check_installed.R',root)
 def clean_check():
  log=out/'agriRank.Rcheck/00check.log';return nonempty(log) and re.findall(r'^Status:\s*(.*?)\s*$',log.read_text(encoding='utf-8',errors='replace'),re.M)==['OK']
 run('check',[r,'CMD','check','--as-cran',tar],extra=clean_check)
 oracle=out/'oracle';oracle.mkdir()
 for p in (root/'audit/12A').glob('*.csv'):shutil.copy2(p,oracle/p.name)
 rr('oracles',root/'audit/12A/check.R',oracle)
 rr('benchmark',root/'audit/12D/benchmark.R',out/'benchmarks',extra=lambda:valid_rows(out/'benchmarks/benchmark-ledger.csv',6))
 rr('examples',root/'inst/tutorial/examples-11FR1.R',out/'examples',extra=lambda:valid_rows(out/'examples/examples-ledger.csv',57))
 rr('visual',root/'audit/12F/visual_check.R',out/'visual',extra=lambda:valid_rows(out/'visual/visual-ledger.csv',10))
 if a.mode=='full':
  rr('render',HERE/'render.R',root,out/'rendered',extra=lambda:valid_rows(out/'rendered/render-ledger.csv',2*len(list((root/'vignettes').glob('*.Rmd')))))
 rr('sim-effects',root/'audit/12C/simulate.R',out/'sim-effects',a.M,a.B,extra=lambda:effects_ok(out/'sim-effects/summary.csv',a.M))
 if a.mode=='full':
  rr('sim-designs',root/'inst/calibration/run-calibration.R',f'--R={a.design_M}',f'--cores={a.cores}','--resume=FALSE',f'--out={out / "sim-designs"}',extra=lambda:designs_ok(out/'sim-designs/type1_summary.csv',a.design_M))
 # Remove only the disposable source copy to avoid collecting duplicate data.
 shutil.rmtree(buildroot)
 return finish()
def effects_ok(p,M):
 # Completion and valid fits only; scientific acceptance is G04, not this check.
 x=readcsv(p);return len(x)==36 and all(int(r['M'])==M and int(r['valid'])>=.95*M and all(0<=float(r[k])<=1 for k in ('coverage','rejection')) for r in x)
def designs_ok(p,M):
 x=readcsv(p);return bool(x) and all(int(r['replicates'])>=.95*M and 0<=float(r['rejection_rate'])<=1 for r in x)
def approved(root,out):
 separate(root,out); s=readj(out/'summary.json');m=readj(out/'source_manifest.json');e=readj(out/'evidence_manifest.json');b=readj(out/'review/binding.json')
 if not s['technical_pass'] or s['mode']!='full' or s['replications']<2000 or s['bootstrap']<1999 or s['design_replications']<10000: raise ValueError('Full technical validation required.')
 if files(root)!=m or digest(m)!=s['source_sha256'] or version(root)!=s['version']: raise ValueError('Source changed: run validation again.')
 if digest(files(HERE,('__pycache__',)))!=s['validator_sha256']: raise ValueError('Validator changed: run again.')
 if files(out,('library','review','evidence_manifest.json'))!=e or b!=dict(source_sha256=digest(m),evidence_sha256=digest(e),version=version(root)): raise ValueError('Machine evidence changed or review binding invalid.')
 gates=readcsv(out/'review/gates.csv');
 if len(gates)!=len(GATES) or {r['gate'] for r in gates}!=set(GATES): raise ValueError('Gate list incomplete.')
 def reviewed(row):
  if row['status']!='pass' or not row['reviewer'].strip() or not row['rationale'].strip():return False
  evidence=row['evidence'].strip(); p=(out/evidence).resolve()
  return bool(evidence) and out in p.parents and p not in [(out/'review/gates.csv').resolve(),(out/'review/binding.json').resolve()] and nonempty(p)
 if not all(reviewed(x) for x in gates):raise ValueError('All 18 gates need reviewer, rationale and actual evidence file.')
 visual=readcsv(out/'review/visual_checklist.csv');
 if len(visual)!=12 or {x['id'] for x in visual}!=set(map(str,range(1,13))) or any(x['status']!='pass' or not x['reviewer'].strip() or not x['evidence'].strip() or out not in (out/x['evidence']).resolve().parents or not nonempty((out/x['evidence']).resolve()) for x in visual):raise ValueError('Visual review incomplete.')
 coverage=readcsv(out/'review/examples_coverage.csv')
 exports=set(re.findall(r'^export\(([^)]+)\)',(root/'NAMESPACE').read_text(encoding='utf-8'),re.M))
 if len(coverage)!=len(exports) or {x['function'] for x in coverage}!=exports:raise ValueError('Example registry incomplete.')
 for x in coverage:
  if x['status']!='pass' or not x['reviewer'].strip() or len({x['scenario_'+str(i)].strip() for i in (1,2,3)})!=3 or not all(x['scenario_'+str(i)].strip() for i in (1,2,3)):raise ValueError('Three distinct reviewed scenarios required for '+x['function'])
  for i in (1,2,3):
   p=(out/x['evidence_'+str(i)]).resolve()
   if out not in p.parents or not nonempty(p):raise ValueError('Missing example execution evidence for '+x['function'])
 return s
def stage(a):
 root=P(a.source).resolve();out=P(a.run).resolve();dest=P(a.dest).resolve();separate(root,dest);separate(out,dest);s=approved(root,out)
 if version(root)=='1.0.0': raise ValueError('Already version 1.0.0; use release.')
 if dest.exists():raise ValueError('Destination exists.')
 shutil.copytree(root,dest); p=dest/'DESCRIPTION';p.write_text(re.sub(r'^Version:.*$','Version: 1.0.0',p.read_text(encoding='utf-8'),count=1,flags=re.M),encoding='utf-8');p=dest/'NEWS.md';p.write_text('# agriRank 1.0.0 (local release candidate)\n\n- Prepared after approval of the previous development snapshot. Distribution requires fresh validation of this exact source.\n\n'+p.read_text(encoding='utf-8'),encoding='utf-8');print('Staged only; run full validation on',dest)
def release(a):
 root=P(a.source).resolve();out=P(a.run).resolve();dest=P(a.dest).resolve();separate(root,dest);separate(out,dest);s=approved(root,out)
 if version(root)!='1.0.0':raise ValueError('Final source must be 1.0.0.')
 tar=out/'agriRank_1.0.0.tar.gz'
 if not nonempty(tar):raise ValueError('Final built tarball missing.')
 with tarfile.open(tar,'r:gz') as t:
  d=t.extractfile('agriRank/DESCRIPTION').read().decode('utf-8');
  if not re.search(r'^Version:\s*1\.0\.0\s*$',d,re.M):raise ValueError('Incorrect built version.')
 newdir(dest);shutil.copy2(tar,dest/tar.name);shutil.copytree(out/'rendered',dest/'vinhetas_executadas');shutil.copytree(out/'review',dest/'review');shutil.copy2(out/'summary.json',dest/'summary.json');shutil.copy2(out/'ledger.csv',dest/'ledger.csv');shutil.copy2(out/'evidence_manifest.json',dest/'evidence_manifest.json');shutil.copy2(out/'source_manifest.json',dest/'source_manifest.json');
 with zipfile.ZipFile(dest/'evidencias_validacao.zip','w',compression=zipfile.ZIP_DEFLATED,compresslevel=3) as z:
  for rel in sorted(files(out,('library',))): z.write(out/rel,rel)
 writej(dest/'release_manifest.json',files(dest));print('Local distribution prepared:',dest)
def main():
 p=argparse.ArgumentParser(description=__doc__);sub=p.add_subparsers(dest='cmd',required=True)
 q=sub.add_parser('validate');q.add_argument('--source',required=True);q.add_argument('--out',required=True);q.add_argument('--rscript');q.add_argument('--mode',choices=['pilot','full'],default='pilot');q.add_argument('--install-deps',action='store_true');q.add_argument('--M',type=int);q.add_argument('--B',type=int);q.add_argument('--design-M',type=int,default=10000);q.add_argument('--cores',type=int,default=1)
 for name in ('stage-1.0.0','release'):
  q=sub.add_parser(name);q.add_argument('--source',required=True);q.add_argument('--run',required=True);q.add_argument('--dest',required=True)
 a=p.parse_args()
 if a.cmd=='validate':
  a.M=a.M if a.M is not None else (2000 if a.mode=='full' else 20);a.B=a.B if a.B is not None else (1999 if a.mode=='full' else 99)
  if min(a.M,a.B,a.cores,a.design_M)<1 or a.M<2 or a.B<2:raise ValueError('Invalid replication count.')
  if a.mode=='full' and (a.M<2000 or a.B<1999 or a.design_M<10000):raise ValueError('Full mode requires M>=2000, B>=1999, design-M>=10000.')
  return validate(a)
 if a.cmd=='stage-1.0.0':stage(a)
 else:release(a)
 return 0
if __name__=='__main__':
 try:sys.exit(main())
 except Exception as e: print('BLOCKED:',e,file=sys.stderr);sys.exit(1)
