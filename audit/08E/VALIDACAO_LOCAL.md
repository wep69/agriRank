# Validação local da fase 08

R não disponível no ambiente de edição. Executar em R >= 4.1 com dependências instaladas:

```r
install.packages(c("testthat", "multcompView", "ggplot2", "mgcv", "ARTool", "emmeans"))
testthat::test_local("agriRank-main", filter="phase-08")
testthat::test_local("agriRank-main")
```

Executar R CMD build e R CMD check no pacote. Verificar PDF/SVG/PNG com fonte Unicode e letras gregas. Conferir as decisões por família, dados incompletos, ordem de fatores e a calibração das bandas de regressão. Não aprovar a inferência exploratória antes da calibração.

Referências: Piepho (2004), JCGS 13(2), 456–466; manual multcompView https://cran.r-project.org/web/packages/multcompView/refman/multcompView.html ; emmeans https://rvlenth.github.io/emmeans/articles/re-engineering-clds.html .
