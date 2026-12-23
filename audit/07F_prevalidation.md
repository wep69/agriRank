# 07B–07F: referências e validação local
- Rfit: https://cran.r-project.org/package=Rfit
- quantreg nlrq: https://search.r-project.org/CRAN/refmans/quantreg/help/nlrq.html
- mgcv: https://cran.r-project.org/package=mgcv
- scam: https://cran.r-project.org/package=scam
- AgroReg: https://www.scielo.br/scielo.php?pid=S0103-90162023000100504&script=sci_arttext
- Crop yield response functions in nutrient application: https://doi.org/10.1002/agj2.20863

Executar R CMD build, R CMD check e testthat::test_local() com dependências opcionais. Comparar recuperação de parâmetros, pesos, PAVA e quantis com os motores originais. Calibrar cobertura, falhas e sensibilidade a ponto de mudança, ruído, platôs fracos e doses escassas. Não promover versão 1.0.0 sem aprovação. Os adaptadores Rfit/nlrq retornam objetos nativos; integração ao bootstrap comum e delineamentos dependentes pendente. Documentação pkgdown anterior não foi renderizada novamente.
