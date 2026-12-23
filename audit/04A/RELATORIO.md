# 04A / 0.17.0.9001

Distinção entre efeitos relativos ponderados e não ponderados; preservação do estimando declarado.

Mantida a coluna histórica relative_effect; nova coluna relative_effect_unweighted. Escopo descritivo: células observadas, não necessariamente estimando do teste global. Sem inferência para células estruturalmente ausentes; o alvo de mistura é o conjunto de células representadas. Para efeitos nativos, preservado o estimando do motor somente quando solicitado.

Referência: https://journal.r-project.org/articles/RJ-2023-029/ e https://search.r-project.org/CRAN/refmans/rankFD/html/rankFD.html.

Validação R não executada.
