# 02C: Contrastes, multiplicidade e letras

Versão 0.15.0.9003. Revisão dirigida em 2026-12-09. Sem alteração dos métodos R públicos.

## Evidência e confronto
- Piepho (2004), algoritmo de letras para comparações de todos os pares: https://doi.org/10.1198/1061860043515.
- emmeans, análise de interação: https://rvlenth.github.io/emmeans/articles/interactions.html ; CLD: https://rvlenth.github.io/emmeans/reference/CLD.emmGrid.html. Contrastes condicionais e famílias explícitas; letras tradicionais expressam ausência de rejeição, não equivalência. Equivalência exige margem e teste próprio. emmeans é referência de interface/modelo, não motor universal de postos.
- R/effects-contrasts.R: agri_pairs ajusta conjuntamente os p-valores de todos os estratos na rota Wilcoxon genérica; .cld_from_pairs separa estratos, mas retorna apenas stratum/group/letter e alpha; faltam fator comparado, escala, estimando, ajuste e identificadores de família. A rota wild reconstrói grupos a partir de rótulos; isso é frágil com delimitadores nos níveis. A validação de todos os pares usa níveis observados nos pares, não a grade declarada. Um nível ausente de todos os pares não é identificado. Não há três alfabetos nem desdobramento automático. Verificar regra no limite p=alpha, sem arredondar antes da decisão.
## Contrato proposto para fase 08
Para A:B:C, comparar A dentro de B:C (minúsculas), B dentro de A:C (maiúsculas), C dentro de A:B (gregas); cada direção tem famílias identificadas por tuplas de níveis, não por texto colado. Manter colunas de letras e decisões separadas e metadados do estimando, ajuste e escopo; se exibir as três juntas, usar separadores inequívocos. Definir política de multiplicidade antes da análise: dentro da família, por direção ou global; não reajustar p ajustado. Sem família completa ou estimabilidade, não emitir CLD. Para fator quantitativo preferir curvas/contrastes de tendências. Testar letras estendidas, Unicode, ordenação, valores limítrofes e coerência com a matriz de decisões. Não ordenar por mediana como se fosse o estimando do teste.
## Gate
Oráculo de pares com não transitividade e valores limítrofes; script R valida grafo de letras e rejeição de pares incompletos/indefinidos, registra contrastes emmeans de três direções e respectivas famílias. Não certifica o desdobramento triplo no agriRank (ainda não implementado).

R indisponível; scripts não executados. Revisão não sistemática, dirigida a métodos e documentação primária; não certifica validade científica.
