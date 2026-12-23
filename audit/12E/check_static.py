#!/usr/bin/env python3
import csv,json,pathlib,re,subprocess,sys,tempfile
root=pathlib.Path(sys.argv[1] if len(sys.argv)>1 else '.').resolve()
a=pathlib.Path(__file__).resolve().parent
with tempfile.TemporaryDirectory() as d:
 t=pathlib.Path(d);subprocess.run([sys.executable,str(a.parent/'01A/audit_inventory.py'),str(root),str(t)],check=True,stdout=subprocess.DEVNULL)
 by={r['function']:r['signature'] for r in csv.DictReader((t/'function_inventory.csv').open(encoding='utf-8'))}
 b=list(csv.DictReader((a/'api_baseline.csv').open(encoding='utf-8')));ns=(root/'NAMESPACE').read_text(encoding='utf-8')
 ex=set(re.findall(r'^export\(([^)]+)\)',ns,re.M)); s3=set(re.findall(r'^S3method\(([^,]+),([^)]+)\)',ns,re.M))
 expected={r['symbol'] for r in b if r['kind']=='export'}; methods={(r['generic'],r['s3_class']) for r in b if r['kind']=='S3'}
 report=dict(removed_exports=sorted(expected-ex),added_exports=sorted(ex-expected),removed_s3=sorted(methods-s3),added_s3=sorted(s3-methods),changed_formals=sorted(r['symbol'] for r in b if by.get(r['symbol'])!=r['signature']),missing_rd=json.loads((t/'summary.json').read_text())['missing_export_rd'])
 report['pass']=not any(report.values());print(json.dumps(report,indent=2));sys.exit(0 if report['pass'] else 1)
