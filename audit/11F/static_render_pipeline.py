from pathlib import Path
import re,hashlib,zipfile,json,csv,subprocess,os,html,shutil
from concurrent.futures import ProcessPoolExecutor
D=Path('/mnt/data'); W=D/'agri11_work'; p=W/'agriRank-main'; v=p/'vignettes'; a=p/'audit'; ev=D/'agri11_material'; d=a/'11F';d.mkdir(exist_ok=True)
cheat=p/'cheatsheet'/'development-0.24'; output=ev/'documentacao_estatica'; output.mkdir(exist_ok=True)
def write(path,s): path.parent.mkdir(parents=True,exist_ok=True);path.write_text(s.strip()+'\n',encoding='utf-8')
def digest(p):return hashlib.sha256(p.read_bytes()).hexdigest()
f=v/'v24-decisoes-agronomicas.Rmd';write(f,f.read_text().replace('agri_decision_plot(z)','agri_decision_plot(z,predictors="dose")'))
for f in v.glob('*.Rmd'):
    s=f.read_text()
    if '**Version targeted:** `0.14.1`' in s:
        write(f,s.replace('**Version targeted:** `0.14.1`','**Original version targeted:** `0.14.1`\n\n**Legacy source.** Retained for reference; examples and methods must be revalidated against the installed development version. See the new guides v19–v25 for updated workflows.'))
ns=(p/'NAMESPACE').read_text(); exports=re.findall(r'^export\(([^)]+)\)',ns,re.M)
rd={f.name:f.read_text() for f in (p/'man').glob('*.Rd')}; rmd={f.name:f.read_text() for f in v.glob('*.Rmd')}
chunks={n:'\n'.join(re.findall(r'^```\{r[^\n]*\}\s*\n(.*?)^```\s*$',s,re.M|re.S)) for n,s in rmd.items()}
rows=[]
for name in sorted(exports):
    pattern=r'(?<![\w.])'+re.escape(name)+r'\s*\('
    manuals=[n for n,s in rd.items() if re.search(r'\\alias\{'+re.escape(name)+r'\}',s)]
    example_calls=sum(len(re.findall(pattern,rd[n].split('\\examples{',1)[1])) for n in manuals if '\\examples{' in rd[n])
    guide_calls=sum(len(re.findall(pattern,s)) for s in chunks.values())
    rows.append(dict(function=name,manual=';'.join(manuals),rd_examples_section=any('\\examples{' in rd[n] for n in manuals),rd_call_mentions=example_calls,rmd_code_call_mentions=guide_calls,rmd_sources=';'.join(n for n,s in chunks.items() if re.search(pattern,s)),three_call_mentions=(guide_calls+example_calls)>=3,three_distinct_validated='pending',execution='not_run'))
with (d/'example_audit.csv').open('w',newline='',encoding='utf-8-sig') as f:
    w=csv.DictWriter(f,fieldnames=rows[0]);w.writeheader();w.writerows(rows)
counts=dict(exports=len(exports),s3=len(re.findall(r'^S3method\(',ns,re.M)),r_files=len(list((p/'R').glob('*.R'))),vignettes=len(rmd),new_vignettes=7,rd_documented=sum(bool(r['manual']) for r in rows),rd_examples=sum(r['rd_examples_section'] for r in rows),functions_in_vignette_code=sum(r['rmd_code_call_mentions']>0 for r in rows),at_least_three_call_mentions=sum(r['three_call_mentions'] for r in rows),below_three_call_mentions=sum(not r['three_call_mentions'] for r in rows),svg=6,cheatsheets=2)
write(d/'inventory.json',json.dumps(counts,indent=2))
write(d/'PENDENCIAS_EXEMPLOS.md','# Pendências de exemplos\n\nContagens são ocorrências lexicais, não provas de três cenários distintos nem de execução. Todas as funções necessitam revisão no R. Priorizar funções com menos de três ocorrências:\n\n'+'\n'.join(f'- `{r["function"]}`: {r["rd_call_mentions"]+r["rmd_code_call_mentions"]} ocorrência(s).' for r in rows if not r['three_call_mentions']))
write(d/'validar_documentacao.R',r'''
# Rscript audit/11F/validar_documentacao.R (package root)
args <- commandArgs(trailingOnly=TRUE)
root <- normalizePath(if(length(args)) args[1L] else ".", mustWork=TRUE)
setwd(root)
if (!file.exists("DESCRIPTION")) stop("Run from package root.")
need <- c("agriRank","knitr","rmarkdown")
if (!all(vapply(need,requireNamespace,logical(1),quietly=TRUE))) stop("Install package and documentation dependencies.")
if (as.character(utils::packageVersion("agriRank")) != read.dcf("DESCRIPTION")[1,"Version"]) stop("Installed version differs from source.")
if (!rmarkdown::pandoc_available()) stop("Pandoc unavailable.")
Sys.setenv(AGRIRANK_RUN_VIGNETTES="1")
out <- file.path(root,"audit","11F","local-render")
dir.create(out,recursive=TRUE,showWarnings=FALSE)
writeLines(capture.output(sessionInfo()),file.path(out,"sessionInfo.txt"))
ledger <- list()
for (src in list.files("vignettes",pattern="[.]Rmd$",full.names=TRUE)) {
  for (ext in c("html","pdf")) {
    nm <- tools::file_path_sans_ext(basename(src)); status <- "pass"; msg <- ""; warnings <- character()
    zz <- file(file.path(out,paste0(nm,"-",ext,".log")),"wt"); sink(zz); sink(zz,type="message")
    tryCatch(withCallingHandlers({
      fmt <- if(ext=="html") rmarkdown::html_document(self_contained=TRUE) else rmarkdown::pdf_document(latex_engine="xelatex")
      rmarkdown::render(src,output_format=fmt,output_file=paste0(nm,".",ext),output_dir=out,envir=new.env(parent=globalenv()),quiet=FALSE)
      if(!file.exists(file.path(out,paste0(nm,".",ext)))) stop("Output missing")
    },warning=function(w) {warnings <<- c(warnings,conditionMessage(w))}),error=function(e) {status <<- "fail"; msg <<- conditionMessage(e); message(msg)},finally={sink(type="message");sink();close(zz)})
    ledger[[length(ledger)+1L]] <- data.frame(source=src,format=ext,status=status,error=msg,warnings=paste(warnings,collapse=" | "),stringsAsFactors=FALSE)
  }
}
result <- do.call(rbind,ledger)
write.csv(result,file.path(out,"render-ledger.csv"),row.names=FALSE,fileEncoding="UTF-8")
if(any(result$status!="pass")) quit(status=1)
# Review conditional chunks, optional dependencies, warnings and three distinct examples separately.
''')
write(d/'VALIDACAO_LOCAL.md','''# Validação documental local | Windows 11

1. Extraia o snapshot 11F; use o diretório agriRank-main. Instale R, Rtools compatível, Pandoc (ou RStudio) e TeX com XeLaTeX. Instale as dependências sugeridas usadas nos exemplos.
2. Execute `remotes::install_deps(dependencies=TRUE)` e `remotes::install_local(".", dependencies=FALSE, build_vignettes=FALSE, force=TRUE)`; confirme `packageVersion("agriRank")`.
3. Execute `devtools::test()` e `devtools::run_examples(run_dontrun=TRUE)`. Examine exemplos pesados individualmente e registre logs. Chunks ignorados não contam como aprovados.
4. Execute `Rscript audit/11F/validar_documentacao.R` no terminal. O ledger registra falhas separadas de HTML/PDF; examine warnings, dependências e chunks ignorados.
5. Execute `devtools::check()` com `AGRIRANK_RUN_VIGNETTES=1` e `pkgdown::build_site()`. Valide três cenários distintos por função com `example_audit.csv`; revise gráficos, Unicode e tabelas.
6. A aprovação exige execução, revisão científica e calibração. HTML/PDF estáticos não substituem resultados calculados pelo R.
''')
css='''@page { size:A4; margin:17mm 16mm 18mm; @bottom-right { content:counter(page); color:#566; font-size:9pt; } } body{font-family:"DejaVu Sans",sans-serif;font-size:10pt;color:#20312e;line-height:1.42;max-width:920px;margin:24px auto;padding:0 12px} h1,h2,h3{color:#1d5148;line-height:1.2;break-after:avoid} h1{font-size:22pt} h2{font-size:16pt} h3{font-size:12pt} .notice{padding:12px;border:1px solid #c88c30;background:#fff8e6;margin:12px 0;font-size:9pt} pre{font-size:8pt;background:#f2f6f5;padding:8px;white-space:pre-wrap;overflow-wrap:anywhere;line-height:1.35} code{font-family:"DejaVu Sans Mono",monospace;font-size:.9em;overflow-wrap:anywhere} table{border-collapse:collapse;width:100%;font-size:9pt} td,th{padding:5px 7px;border-bottom:1px solid #c4d4d0;overflow-wrap:anywhere;vertical-align:top} th{background:#e7efed;text-align:left} tr{break-inside:avoid} img,svg{max-width:100%;height:auto} a{color:#19574f} blockquote{border-left:3px solid #a9c4bd;padding-left:10px}'''
def render(inp):
    from weasyprint import HTML
    import fitz
    path=Path(inp); raw=path.read_text(encoding='utf-8'); title=path.stem
    if path.suffix=='.Rmd':
        m=re.match(r'\A---\s*\n(.*?)\n---\s*\n',raw,re.S)
        if m:
            t=re.search(r'^title:\s*(.*?)\s*$',m[1],re.M)
            if t: title=t[1].strip('"\'')
            raw=raw[m.end():]
        raw=re.sub(r'^```\{r[^\n]*\}\s*$', '```r',raw,flags=re.M)
        raw=re.sub(r'`r ([^`\n]+)`',r'`R inline: \1`',raw)
        raw='# '+title+'\n\n'+raw
    else: title=raw.splitlines()[0].lstrip('# ')
    body=subprocess.run(['pandoc','-f','markdown','-t','html5','--no-highlight'],input=raw,text=True,capture_output=True,check=True).stdout
    notice='LEITURA ESTÁTICA · Código R não executado nesta conversão. Sem resultados, tabelas ou figuras recalculados. Textos históricos podem corresponder à versão original.'
    doc=f'<!doctype html><html lang="pt-BR"><head><meta charset="utf-8"><title>{html.escape(title)}</title><style>{css}</style></head><body><div class="notice">{notice}</div>{body}</body></html>'
    out=output/path.stem; (out.with_suffix('.html')).write_text(doc,encoding='utf-8'); HTML(string=doc,base_url=str(path.parent)).write_pdf(out.with_suffix('.pdf'))
    with fitz.open(out.with_suffix('.pdf')) as pdf:
        assert len(pdf)>0 and sum(len(x.get_text()) for x in pdf)>100
        n=len(pdf)
    return dict(source=path.name,html=out.with_suffix('.html').name,pdf=out.with_suffix('.pdf').name,pages=n,mode='static; no R execution')
if __name__=='__main__':
    inputs=sorted(v.glob('*.Rmd'))+sorted(cheat.glob('*.md'))
    with ProcessPoolExecutor(max_workers=6) as pool: results=list(pool.map(render,map(str,inputs)))
    with (output/'render-inventory.csv').open('w',newline='',encoding='utf-8') as f:
        w=csv.DictWriter(f,fieldnames=results[0]);w.writeheader();w.writerows(results)
    import cairosvg, fitz
    svgs=sorted((cheat/'svg').glob('*.svg')); svgout=output/'infograficos';svgout.mkdir(exist_ok=True); combined=fitz.open()
    for s in svgs:
        shutil.copy2(s,svgout/s.name); pdf=cairosvg.svg2pdf(url=str(s)); doc=fitz.open(stream=pdf,filetype='pdf'); combined.insert_pdf(doc);doc.close()
    combined.save(output/'infograficos-agriRank.pdf'); combined.close()
    for n in ['guia-pt','quick-en']:
        for ext in ['.html','.pdf']:shutil.copy2(output/(n+ext),cheat/(n+ext))
    shutil.copy2(output/'infograficos-agriRank.pdf',cheat/'infograficos-agriRank.pdf')
    index=['# Documentação consolidada | agriRank 0.24.0.9006','','Leitura estática: sem execução R. As fontes antigas mantêm seu conteúdo e não estão certificadas para a versão atual.','']
    index.extend(f'- [{r["source"]}]({r["html"]}) | [PDF]({r["pdf"]}) ({r["pages"]} páginas)' for r in results);index.append('- [Infográficos SVG compilados em PDF](infograficos-agriRank.pdf)')
    write(output/'README.md','\n'.join(index)); counts.update(html=len(results),pdf=len(results)+1,total_pages=sum(r['pages'] for r in results)+len(svgs));write(d/'inventory.json',json.dumps(counts,indent=2));shutil.copy2(output/'render-inventory.csv',d/'render-inventory.csv');print(json.dumps(counts),flush=True)
