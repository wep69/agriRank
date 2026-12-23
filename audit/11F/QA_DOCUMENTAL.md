# Controle de qualidade documental

- 25 fontes de vinhetas, todas indexadas no pkgdown; 7 novas.
- 122 exportações e 53 registros S3 preservados, 82 arquivos R idênticos à base 11A.
- 27 HTML e 28 PDF, total 289 páginas; cada PDF abriu e retornou texto. Nenhum bloco de texto extraído excedeu os limites físicos da página. Inspeção visual amostral das primeiras páginas de sete documentos e de um infográfico; não constitui conferência integral das 289 páginas.
- A versão consolidada corrige a chamada `agri_decision_plot(z,predictors="dose")`; versões 11D/11E são históricas.
- 19 funções apresentam menos de três ocorrências lexicais combinadas em exemplos Rd/chunks Rmd. Para todas as 122, verificar os três cenários distintos e sua execução. Seis não apresentam chamada em chunk de vinheta. O inventário não equivale a cobertura executável.
- R e Rscript indisponíveis; nenhum exemplo R ou R CMD check executado. A renderização estática não executa gráficos/tabelas nem recalcula resultados. As 15 vinhetas históricas mantêm conteúdo da versão original; versões renderizadas anteriores não foram substituídas.
- Material novo PT-BR é complementar à documentação existente, predominantemente em inglês. O pipeline Python é registro reproduzível do ambiente de desenvolvimento; a execução científica exige o script R e a instalação local.
