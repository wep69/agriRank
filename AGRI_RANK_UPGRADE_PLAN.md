# agriRank: plano de modernização científica e computacional

Base: agriRank 0.14.1, ZIP recebido, commit b5ff50e2a28f6be790c55dc3e55d57bf7dfe72f3.
Snapshot inicial: 0.14.1.9001. Meta proposta: 1.0.0 após aprovação de todos os gates. Nenhuma publicação é pré-requisito.

## Estado e limites

Inspeção estática: 80 exports, 51 registros S3, 38 arquivos R, 82 Rd, 27 arquivos de testes, 15 Rmd. R/Rscript indisponíveis. O snapshot contém alterações de código, testes novos ainda não executados e documentação Rd atualizada para a função alterada; HTML/PDF anteriores ainda representam 0.14.1. O arquivo ZIP é uma árvore de desenvolvimento, não um resultado de R CMD build. Nenhuma simulação, cobertura, equivalência de motores ou R CMD check foi executada. O plano abaixo distingue implementação inicial de expansão futura. A especificação do SCIENTIFIC_PACKAGE_BUILDER foi recuperada de conversas/arquivos do projeto, não executada como skill instalado.

## Fases e critérios

| Fase | Subfases | Entregável e critério de aceitação |
|---|---|---|
| 01 Auditoria | A inventário; B API; C riscos; D correção inicial; E ledger | API congelada, riscos por arquivo e prioridade, baseline reproduzível |
| 02 Pesquisa | A rankFD/nparcomp; B ARTool/coin/permuco; C emmeans/CLD; D boot/wild; E regressão/dose-resposta; F lacunas | referências verificadas, matriz de estimandos, dependências e métodos |
| 03 Delineamentos | A DIC/DBC; B fatoriais; C split/strip/split-split; D medidas repetidas; E ambientes e dependência espacial; F dados faltantes | unidade e estrato de erro explícitos, bloqueio de métodos incompatíveis |
| 04 Inferência | A estimandos de postos; B efeitos e IC; C contrastes; D multiplicidade; E equivalência; F testes de interação | estimandos matematicamente corretos e comparação com oráculos independentes |
| 05 Bootstrap central | A especificação de reamostragem; B índices/pesos; C reajuste fiel; D ledger/convergência; E percentil/basic/normal; F BCa e studentizado; G max-T; H H0; I RNG e paralelismo | rejeitar combinações inválidas; B efetivo, unidade, motivos de falha; cobertura e erro tipo I calibrados |
| 06 Bootstrap por módulo | A efeitos e contrastes; B fatorial; C parcelas hierárquicas; D repetidas; E ranking; F multiambiente; G multivariado; H tempo até evento; I regressão e derivadas; J ótimo discreto/econômico/superfície; K imputação | mesmos índices por respostas e contrastes, preservação de dependência/censura e de estimandos, inferência condicionada ao delineamento |
| 07 Regressão | A auditoria de fórmulas e pesos; B Theil-Sen/Siegel/quantílica; C LOESS/spline/kernel; D GAM/SCAM; E curvas dose-resposta e platôs; F efeitos simples fator-quantitativo; G superfícies; H regressão longitudinal/espacial; I validação externa; J ótimos e incerteza | testes de recuperação, convergência, validação agrupada, sem seleção por R²/p isolado |
| 08 CLD e desdobramento | A pares completos; B alfabeto minúsculo; C maiúsculo; D grego; E interações triplas; F contrastes não estimáveis; G verificação do grafo | todas as direções condicionais válidas; não declarar equivalência pela ausência de significância; chave por família |
| 09 Tabelas | A descritivas; B omnibus; C desdobramentos; D regressão; E bootstrap; F exportação | fonte numérica única, casas decimais, unidades, n, estimando, IC, ajuste, legenda, dados editáveis |
| 10 Figuras | A distribuições; B interação; C efeitos e CLD; D curvas; E derivadas; F ótimo e superfícies; G bootstrap/QC; H exportação | dados e incerteza, leitura em monocromia, SVG/PDF vetorial e PNG/TIFF, comparação com tabela |
| 11 Documentação | A manual/roxygen; B três exemplos contrastantes por função; C vinhetas; D tutoriais; E cheatsheets e infográficos | exemplos executáveis; HTML/PDF atualizados; inglês como idioma do código/documentação, material PT-BR complementar |
| 12 Validação científica | A oráculos; B invariantes; C simulação; D benchmarks; E regressão de API; F testes visuais | taxa de erro e cobertura com incerteza Monte Carlo, falhas e tempo reportados, sem inventar resultados |
| 13 Engenharia | A dependências; B CI; C R CMD build/check; D Windows 11 e instalação limpa; E integridade/manifesto | 0 erros, 0 warnings, notas justificadas; evidência de instalação, exemplos e vinhetas; hashes |
| 14 Liberação | A auditoria final; B promoção; C pacote-fonte e documentação | todos os gates aprovados, versão 1.0.0 local e artefatos finais; publicação separada |

## Bootstrap: especificação transversal

A unidade de reamostragem depende do estimando e da inferência pretendida. DIC independente: casos dentro de grupos quando grupos fixos. DBC: blocos inteiros quando população de blocos é o alvo; para blocos fixos, considerar teste de randomização ou wild restrito adequado. Parcelas subdivididas: parcelas principais, subparcelas e estratos respeitando o nível de randomização; nunca sortear linhas globalmente. Medidas repetidas: sujeitos/parcelas completos e cronologia preservada; manter método rank wild especializado de Amro et al. quando aplicável. Multiambiente: reamostragem condicionada ao alvo ambientes observados ou população de ambientes; blocos aninhados. Séries/espacial: blocos temporais/espaciais somente após justificar dependência e tamanho de bloco. Rankings: reamostrar blocos inteiros, produzir probabilidade de rank e estabilidade. Sobrevivência: reamostrar unidades com tempos e indicadores de censura conjuntamente. Multivariado: índices compartilhados entre respostas. Imputação: pooling adequado e distinção entre incerteza entre e dentro de imputações.

Métodos previstos: cases, estratificado, cluster, hierárquico, moving/stationary block, residual sob homocedasticidade, paramétrico apenas com gerador válido, wild individual/cluster com hipótese nula e correções adequadas. Nenhum método é universal. Com poucos clusters, diagnosticar número efetivo, alavancagem e resolução discreta; comparar Rademacher/Webb apenas onde a teoria se aplica, não usar arbitrariamente. IC percentil/basic/normal implementados inicialmente na função de curvas e coeficientes; BCa com jackknife na unidade adequada, studentizado com erros-padrão defensáveis, não para qualquer ótimo não regular; bandas simultâneas por máxima discrepância padronizada, max-T para contrastes sob esquema justificável. Distinguir distribuição bootstrap de ótimo inteiro de conjunto com cobertura frequentista validada.

Ledger: ID da réplica, RNG, índices opcionalmente armazenados, estado, erro, aviso, convergência, suporte/estimabilidade, B solicitado/efetivo, unidade, pesos, ajuste, distribuição de resultados e regra de falha. Produção: sugerir B >= 4999; 999 para análise inicial; valores pequenos exclusivamente didáticos. Meta de qualidade inicial: >= 95% válidas em cenários regulares, com sensibilidade a falhas e bloqueio configurável; não interpretar esse limiar como garantia estatística. Aumentar B segundo erro Monte Carlo e caudas relevantes, não somente por convenção. Relatar MCSE dos testes e falhas, e não confundir p=0 com ausência de excedências. Para casos inválidos, não gerar letras nem inferência.

## Riscos específicos encontrados e ainda pendentes

- `agri_effects()` recebe ci/B/seed, mas a documentação chama ci de reservado e a implementação geral não calcula IC. A expressão `(mean_rank - (n+1)/2)/N` subtrai a contribuição intragrupo e não coincide com o efeito relativo usual a uma mistura de distribuições; revisar estimando e respectivos testes (há teste que fixa a expressão antiga). Distinguir efeito relativo ponderado e não ponderado e HL independente versus pareado.
- `agri_np_effect_test()` reconstrói modelos reduzidos com adição de nomes de preditores, podendo perder interações, transformações e bloco sob nulo constante. Auditar hierarquia, nulidade, pesos e famílias; não generalizar bootstrap de resíduos a famílias discretas ou quantis sem teoria.
- `agri_integer_bootstrap()` rejeita pesos (corretamente, em vez de descartar), reajusta por caminho próprio, e a distribuição de frequência de ótimo não garante cobertura de conjunto. Revisar relabel de blocos, suporte e empates.
- `agri_np_bootstrap()` ainda precisa capturar todos os argumentos de backend em `...`, reconhecer convergência por motor e lidar com alvo marginal vs condicional a blocos fixos, não apenas alvo finito. Intervalos são condicionais aos reajustes válidos; valores não finitos já são excluídos de modo uniforme nesta primeira correção. Ledger de avisos não prova convergência.
- `agri_np_optimum_economic()`, `agri_np_optimum_surface()` e `agri_np_optimum_test()` dependem da matriz de réplicas; migrar controle de falha, otimização e incerteza conjunta. `agri_np_multiresponse()` necessita auditoria própria de reajuste compartilhado. `agri_np_impute()` exige verificação de pooling. `agri_np_quantile_curves()` exige bootstrap conjunto e diagnóstico de cruzamento.
- `agri_cld()` deixa de aceitar comparações não finitas/duplicadas no snapshot, mas ainda não tem alfabetos múltiplos nem desdobramento completo automático; implementar Fase 08.
- `agri_table(..., what='predictions')` usa agora os valores ajustados armazenados, com verificação de comprimento; `augment` aceita tabela de predição com fit/limites. Não foi reproduzido erro de grade na rota padrão de `agri_table`.

## CLD tripla: contrato

Para A × B × C, realizar A dentro de B × C (a,b,c), B dentro de A × C (A,B,C), C dentro de A × B (α,β,γ). Letras são independentes por direção e família; guardar colunas `cld_A`, `cld_B`, `cld_C`, `family_id` e `p_adjustment`. Não comparar letras de famílias distintas. Definir alfabeto extensível, ordem estável e legenda inequívoca. Mostrar estimativa e IC do mesmo estimando usado na inferência; se descritiva for mediana e teste for distribuição/efeito relativo, explicitar. Para mais de três fatores ou grande número de níveis, preferir painéis/tabelas longas e matrizes de contrastes. Quando um fator é quantitativo, considerar tendência/curvas no lugar de CLD de doses.

## Referências verificadas para aprofundamento

- boot: documentação de boot.ci, https://cran.r-project.org/web/packages/boot/refman/boot.html
- MacKinnon, J. G.; Nielsen, M. Ø.; Webb, M. D. (2023). Cluster-robust inference: A guide to empirical practice. https://doi.org/10.1016/j.jeconom.2022.04.001
- Amro, L.; Konietschke, F.; Pauly, M. (2024). Incompletely Observed Nonparametric Factorial Designs With Repeated Measurements: A Wild Bootstrap Approach. https://doi.org/10.1002/bimj.70008
- emmeans: Comparisons and contrasts, https://cran.r-project.org/web/packages/emmeans/vignettes/comparisons.html
- emmeans: reference manual, https://cran.r-project.org/web/packages/emmeans/refman/emmeans.html
- agriReg: reference manual, https://cran.r-project.org/web/packages/agriReg/refman/agriReg.html (benchmark de interface e dose-resposta; não demonstra equivalência científica).

## Validação local imediata

Extrair ZIP em pasta limpa. No R, instalar dependências, depois executar `devtools::load_all('.')`, `testthat::test_file('tests/testthat/test-bootstrap-hardening-0141.R')` e `devtools::test()`. Regenerar documentação com `roxygen2::roxygenise()` somente após auditar os Rd e NAMESPACE existentes para evitar perder documentação manual; comparar API e diferenças. Em terminal, no diretório pai, `R CMD build agriRank-main` e `R CMD check --as-cran agriRank_0.14.1.9001.tar.gz`. Regenerar vinhetas e documentação de site, executar testes de simulação e registrar logs. O ZIP de desenvolvimento não está certificado para distribuição final.
