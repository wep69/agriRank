# 02E: Regressões e ótimos agronômicos
Versão 0.15.0.9005; revisão dirigida em 2026-12-09. Sem alteração do código estatístico.

## Referências verificadas
- Ritz, Baty, Streibig e Gerhard (2015), Dose-Response Analysis Using R. https://doi.org/10.1371/journal.pone.0146021. Referência drc para curvas não lineares e ED relativa/absoluta; ED não é necessariamente dose economicamente ótima.
- Pya e Wood (2015), Shape constrained additive models. https://doi.org/10.1007/s11222-013-9448-7. Restrições de forma e suavização; incerteza deve considerar restrições ativas.
- quantreg, manual boot.rq: https://cran.r-project.org/web/packages/quantreg/refman/quantreg.html. Métodos de bootstrap específicos para quantis, inclusive agrupamento; não aplicar wild de resíduos médios indiscriminadamente.
- agriReg, versão 0.1.0 consultada: https://cran.r-project.org/web/packages/agriReg/index.html (DOI https://doi.org/10.32614/CRAN.package.agriReg). Benchmark de interface para modelos lineares mistos, platôs, crescimento e log-logística; não prova equivalência ao agriRank.
- mgcv, documentação HTML: https://stat.ethz.ch/R-manual/R-devel/library/mgcv/html/choose.k.html (referência complementar; verificar localmente). Diagnóstico de dimensão da base, resíduos, concurvidade, extrapolação e seleção por validação agrupada.

## Lacunas verificadas no código
R/regression.R, agri_np_regression: 15 opções concretas de motor/estratégia (além de auto), incluindo quantílica, GAM/SCAM, kernel, suporte discreto e unimodal. Não existe motor explícito de platô linear/quadrático, Mitscherlich, Emax, log-logística, logística/Gompertz/Richards nessa assinatura. Não substituir o núcleo não paramétrico; novos adaptadores paramétricos são opcionais e precisam de contratos próprios.
R/regression.R, agri_np_compare: encaminha `...` sem subsetar pesos vetoriais por treino; métricas podem ser comparadas em subconjuntos de predições diferentes; failures conta mensagens distintas, não número de folds. Exigir mesmas partições, previsões avaliáveis e cobertura por fold; seleção por RMSE/MAE/MedAE, pinball loss para quantis, escores apropriados à família; validação externa por bloco/ano/ambiente e espacial quando necessário.
R/regression-quantile-curves.R: rota por objeto extrai data/formula/block/k mas não pesos; ajusta quantis separadamente, informa cruzamentos, não produz bandas conjuntas. Preservar pesos, configurações, usar índices comuns; não chamar faixa entre quantis de IC. R/regression-effect-test.R: preservar hierarquia de termos e ajustes de bloco sob nulo; restringir teste aos motores calibrados.
R/regression-conformal.R: separação de previsão em bloco observado ou novo; avaliar troca de unidade, escore de calibração e cobertura marginal, sem promessa por dose. R/regression-optimum-*.R: distinguir ponto ótimo, conjunto de doses quase ótimas, recomendação discreta, ótimo econômico, ED, limiar e incerteza; testar empates e fronteiras. R/regression-longitudinal.R: preservar fórmulas e dependência por sujeito, diferenciar tendência de efeito de tratamento. R/regression-impute.R: pesos, pooling e desenho de imputação devem ser validados em conjunto.

## Expansão proposta
Consolidar Theil-Sen/Siegel, regressão por postos, quantis lineares/não lineares, LOESS/spline/kernel, GAM/SCAM; adicionar platôs, Mitscherlich/Emax, log-logísticas, crescimento e superfícies como adaptadores opcionais. Modelo de média, mediana e quantil têm alvos distintos; não ranquear todos por um único R². Restringir domínio à faixa experimental e suporte inteiro; trabalhar com unidades e preço da produção/custo de insumo. Diagnosticar convergência, parâmetros na fronteira, resíduos, dependência, cruzamento de quantis, sensibilidade à suavização e extrapolação. Fator quantitativo com interação: curvas por nível, contrastes de curvas/derivadas e comparação de ótimos; letras apenas para famílias adequadas.

## Gate
Oráculo Python com platôs, ótimo econômico contínuo/discreto, ED e empate. Benchmark R com regressão quantílica de referência, recuperação de curva GAM e drc em cenário sintético. R indisponível: não executado. Os oráculos verificam valores de referência, não a implementação futura.
