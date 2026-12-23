#!/usr/bin/env python3
"""Strict static public API comparison. Run from any directory: python audit/01B/check_api.py PACKAGE_ROOT."""
import csv, json, pathlib, re, subprocess, sys, tempfile
root=pathlib.Path(sys.argv[1] if len(sys.argv)>1 else '.').resolve()
a=pathlib.Path(__file__).resolve().parent

def read(path):
    with path.open(encoding='utf-8', newline='') as f: return list(csv.DictReader(f))
with tempfile.TemporaryDirectory() as tmp:
    t=pathlib.Path(tmp)
    subprocess.run([sys.executable,str(a.parent/'01A/audit_inventory.py'),str(root),str(t)],check=True,stdout=subprocess.DEVNULL)
    functions=read(t/'function_inventory.csv')
    by={r['function']:r['signature'] for r in functions}
    expected=read(a/'formals_baseline.csv')
    exports={r['symbol'] for r in expected if r['kind']=='export'}
    actual_exports=set(re.findall(r'^export\(([^)]+)\)',(root/'NAMESPACE').read_text(),re.M))
    registered={(r['generic'],r['s3_class']) for r in expected if r['kind']=='S3'}
    actual_s3={(r['generic'],r['class']) for r in read(t/'s3_registry.csv')}
    report=dict(removed_exports=sorted(exports-actual_exports),added_exports=sorted(actual_exports-exports),removed_s3=sorted(registered-actual_s3),added_s3=sorted(actual_s3-registered),changed_formals=sorted(r['symbol'] for r in expected if by.get(r['symbol'])!=r['signature']),missing_rd=json.loads((t/'summary.json').read_text())['missing_export_rd'],missing_export_definitions=sorted(actual_exports-set(by)))
    report['pass']=not any(report.values())
    print(json.dumps(report,indent=2));sys.exit(0 if report['pass'] else 1)
