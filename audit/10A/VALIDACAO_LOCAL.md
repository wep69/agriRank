# Validação 10A

Na raiz do pacote, executar `Rscript -e "testthat::test_local()"` com dependências instaladas. Executar também `R CMD build .` e `R CMD check --as-cran agriRank_0.23.0.9001.tar.gz`. Conferir manualmente dados brutos, formatação e metadados, sem substituir a análise estatística.
