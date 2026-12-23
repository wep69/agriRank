# Plano científico das vinhetas | 11A

Inventário: 18 fontes Rmd; 15 HTML homônimos existentes (não validados, podem estar desatualizados); 3 fontes ausentes do índice pkgdown anterior; 24 exportações sem ocorrência textual de chamada em Rmd. O levantamento é lexical, não prova execução, cobertura de argumentos ou três exemplos válidos.

## Proposta de reorganização

- Manter as 15 vinhetas temáticas de delineamentos, inferência, regressão e casos integrados; atualizar as três vinhetas editoriais já adicionadas.
- Criar guias dedicados: bootstrap central e diagnóstico; delineamentos hierárquicos e medidas repetidas; rankings, multiambientes e multirresposta; regressões dose-resposta e platô; regressões dependentes e validação; ótimos agronômicos, econômicos e superfícies; equivalência e contrastes condicionais.
- Para cada função exportada: três exemplos contrastantes (caso regular, cenário desbalanceado/complexo quando admissível, e caso-limite ou erro esperado); exemplos com seed, unidades, delineamento, estimando, interpretação e restrições. Não criar resultados fictícios apresentados como dados reais.
- Separar exemplos rápidos executáveis dos benchmarks pesados; gerar HTML e PDF a partir de fontes comuns em ambiente R/Quarto; conferir caracteres gregos, gráficos e tabelas. Criar guias rápidos PT-BR/EN e infográficos SVG em fase posterior; não contabilizar imagens antes de geração e revisão.
- Gate: todas as chamadas e exemplos executados; nenhum exemplo quebrado; links e índices consistentes; tabelas/figuras reconciliadas com objetos; validar Unicode e acessibilidade; guardar logs, sessionInfo e versões das dependências. Não declarar cobertura completa a partir de contagem textual.

## Próximas subfases propostas

11B: atualização das vinhetas de delineamentos, estimandos e contrastes. 11C: vinhetas de bootstrap e dependência. 11D: vinhetas de regressões e decisões. 11E: apresentação científica, estudos de caso, cheatsheets e infográficos. 11F: auditoria dos exemplos e renderização consolidada HTML/PDF (condicionada a R e ferramentas locais).
