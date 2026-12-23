# 02A: rankFD, nparcomp e estimandos

Versão 0.15.0.9001. Revisão dirigida em 2026-12-09. Sem alteração dos métodos R públicos.

## Evidência e confronto
- Konietschke, Pauly, Bathke, Friedrich e Brunner (2023), rankFD: https://journal.r-project.org/articles/RJ-2023-029/ ; manual https://cran.r-project.org/web/packages/rankFD/refman/rankFD.html. Distinguir H0F (contrastes entre distribuições) de H0p (contrastes de efeitos relativos). O padrão de rankFD é não ponderado; ponderado usa tamanhos das amostras. WTS/ATS não são intercambiáveis.
- Konietschke, Placzek, Schaarschmidt e Hothorn (2015), nparcomp: https://doi.org/10.18637/jss.v064.i09 ; manual https://cloud.r-project.org/web/packages/nparcomp/refman/nparcomp.html. Comparações e IC simultâneos no delineamento independente de um fator, inclusive desbalanceado. Não extrapolar para parcelas hierárquicas.
- No código R/engines.R, .engine_rankfd encaminha ... mas rotula sempre pseudo-rank; R/effects-contrasts.R, agri_effects calcula efeito ponderado agrupado salvo efeitos do motor. Com desbalanceamento, não equivale necessariamente ao estimando de rankFD. Em R/fit.R, estimand é metadado e não determina hypothesis de rankFD. Não existe chamada nparcomp:: no código R. agri_effects(ci=TRUE) não produz IC genérico. agri_contrast só implementa contrastes gerais no motor wild repetido.
## Decisões para fases 03–06
Registrar explicitamente hipótese, mistura de referência, orientação, pesos e origem de cada estimativa. Oferecer ambos os efeitos; IC e contrastes devem usar a mesma mistura. Não tratar Wilcoxon, efeitos de pares e contrastes de efeitos globais como equivalentes. Validar primeiro DIC; bloquear adaptações a blocos sem teoria. Usar nparcomp/mctp como referências separadas, com correspondência explícita dos estimandos. Não mudar o motor estatístico nesta fase.
## Gate
Oráculo enumerativo de efeitos com empates e desbalanceamento executado em Python. Script R deve conferir o efeito ponderado e guardar objetos externos ponderado/não ponderado e nparcomp para comparação de estimandos. A equivalência inferencial, cobertura simultânea e erro tipo I permanecem pendentes.

R indisponível; scripts não executados. Revisão não sistemática, dirigida a métodos e documentação primária; não certifica validade científica.
