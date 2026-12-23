# Validação local 04F

Em uma instalação limpa com R >= 4.1 e dependências opcionais, executar devtools::load_all(), testthat::test_file("tests/testthat/test-phase-04f.R"), devtools::test(), R CMD build e R CMD check --as-cran. Comparar com a versão 0.17.0.9003 e executar simulações de calibração antes da publicação.
