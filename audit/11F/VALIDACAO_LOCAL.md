# Validação documental local | Windows 11

1. Extraia o snapshot 11F; use o diretório agriRank-main. Instale R, Rtools compatível, Pandoc (ou RStudio) e TeX com XeLaTeX. Instale as dependências sugeridas usadas nos exemplos.
2. Execute `remotes::install_deps(dependencies=TRUE)` e `remotes::install_local(".", dependencies=FALSE, build_vignettes=FALSE, force=TRUE)`; confirme `packageVersion("agriRank")`.
3. Execute `devtools::test()` e `devtools::run_examples(run_dontrun=TRUE)`. Examine exemplos pesados individualmente e registre logs. Chunks ignorados não contam como aprovados.
4. Execute `Rscript audit/11F/validar_documentacao.R` no terminal. O ledger registra falhas separadas de HTML/PDF; examine warnings, dependências e chunks ignorados.
5. Execute `devtools::check()` com `AGRIRANK_RUN_VIGNETTES=1` e `pkgdown::build_site()`. Valide três cenários distintos por função com `example_audit.csv`; revise gráficos, Unicode e tabelas.
6. A aprovação exige execução, revisão científica e calibração. HTML/PDF estáticos não substituem resultados calculados pelo R.
