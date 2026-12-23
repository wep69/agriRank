# 02D: Bootstrap e inferência simultânea
Versão 0.15.0.9004; revisão dirigida em 2026-12-09. Sem alteração do código estatístico.

## Referências verificadas
- boot 1.3-32, manual `boot.ci`, `empinf`, `tsboot`, `censboot`: https://cran.r-project.org/web/packages/boot/refman/boot.html. Percentil, básico, normal, BCa e studentizado; BCa exige influências apropriadas, studentizado exige variância por réplica. Não usar BCa automaticamente para ótimos em fronteira ou estimadores não regulares.
- MacKinnon, Nielsen e Webb (2023), Cluster-robust inference: A guide to empirical practice. https://doi.org/10.1016/j.jeconom.2022.04.001. Número de clusters, desequilíbrio e alavancagem importam; wild restrito em modelos compatíveis, não extensão automática a todo motor de postos.
- MacKinnon, Nielsen e Webb, Fast and reliable jackknife and bootstrap methods for cluster-robust inference. https://doi.org/10.1002/jae.2969. Referência de jackknife por cluster e métodos wild para regressão linear.
- Amro, Konietschke e Pauly (2024), wild bootstrap de postos com medidas repetidas incompletas. https://doi.org/10.1002/bimj.70008. Preservar algoritmo e pressupostos específicos; validar contra artigo, não substituir por resíduos genéricos.
- Hothorn, Bretz e Westfall (2008), Simultaneous inference in general parametric models. https://doi.org/10.1002/bimj.200810425. Referência para famílias, max-T e IC compatíveis, não prova de validade para estimadores de postos arbitrários.
- Fang e Santos (2019), Inference on directionally differentiable functions. https://doi.org/10.1093/restud/rdy049. Bootstrap convencional pode falhar para funcionais não regulares; ótimos, empates e fronteiras exigem validação própria.

## Confronto do código
- R/regression.R: agri_np_bootstrap já possui ledger, substreams, percentil/básico/normal, banda por desvio máximo padronizado e índices de pesos. Não confundir a banda com max-T studentizado por réplica. O reamostrador de curvas usa relabel=FALSE: é preciso separar inferência condicional a blocos fixos de população de blocos, inclusive níveis ausentes e duplicados. Refit não persiste todos os argumentos de backend.
- R/regression-effect-test.R: wild com sinais por cluster, resíduos aditivos sob nulo; não generalizar para quantis, respostas discretas e restrições. A resolução por padrões de sinais não é um limite universal de p para toda estatística; registrar contagem de padrões e regra de cauda, simetria e denominador efetivo.
- R/regression-optimum-*.R: consumidores da matriz de réplicas; supressão de avisos pode ocultar falhas; frequência do ótimo, casco convexo e percentil não garantem cobertura de região. R/regression.R agri_integer_bootstrap usa rota própria; alinhar suporte e pesos.
- R/effects-contrasts.R: IC genérico de efeitos ainda ausente; bootstrap de pares independentes não substitui pareamento; corrigir antes de ampliar alfabetos. R/regression-multiresponse.R: índices compartilhados já existem, porém inferência conjunta requer mesmos alvos finitos e denominadores. R/regression-impute.R: separar variância dentro e entre imputações, incorporar estrutura de agrupamento no modelo de imputação.

## Contrato
Especificação explícita de unidade, estrato, pesos, alvo, nulo, RNG e método; preservar índices conjuntos de respostas/quantis/contrastes. Com poucos clusters, informar alavancagem e resolução; bloquear métodos incompatíveis. BCa exige jackknife na unidade de reamostragem e aceleração estimável; studentizado exige erros-padrão válidos por réplica. Max-T exige distribuição conjunta coerente e calibração do controle de erro familiar. Separar IC da curva e intervalo preditivo. Relatar B solicitado e válido, falhas, motivos, convergência, Monte Carlo e escopo. Não condicionar silenciosamente a amostras bem-sucedidas. Aumentar B não resolve viés nem pseudorreplicação.

## Gate
Oráculo Python independente com enumeração de clusters, quantis e intervalos e desvio máximo. Script R compara intervalos e ledger do agriRank em um exemplo independente de regressão quantílica; boot.ci como referência separada para média regular. Simulações posteriores devem variar G, desequilíbrio, ICC, heterocedasticidade, distribuição, falhas e tamanho de efeito. R indisponível: execução pendente. Não é revisão sistemática.
