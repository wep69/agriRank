# Validação local (Windows 11 / R)

Extrair o ZIP; abrir o diretório agriRank-main. Instalar dependências com `pak::local_install_dev_deps()` ou `remotes::install_deps(dependencies=TRUE)`.

Executar `devtools::load_all(); devtools::test()`; depois `devtools::check()` e `pkgdown::build_site()`. Verificar os novos manuais com `devtools::run_examples()` e registrar `sessionInfo()`, logs e warnings. Renderizar manualmente exemplos em PDF/SVG/PNG/TIFF; conferir letras gregas, fontes, dimensões, clipping e legenda. Não promover a versão enquanto falhas ou advertências não justificadas permanecerem.
