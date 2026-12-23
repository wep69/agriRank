# 02B: ARTool, coin e permuco

Versão 0.15.0.9002. Revisão dirigida em 2026-12-09. Sem alteração dos métodos R públicos.

## Evidência e confronto
- Wobbrock et al. (2011), ART: https://doi.org/10.1145/1978942.1978963 ; Elkin, Kay, Higgins e Wobbrock (2021), ART-C: https://doi.org/10.1145/3472749.3474784 ; manual https://cran.r-project.org/web/packages/ARTool/refman/ARTool.html. ART para omnibus; art.con seleciona alinhamento apropriado para contrastes de células ou de interação. Verificar diagnóstico de alinhamento; validação para delineamentos complexos não é automática.
- Hothorn et al. (2008), coin: https://doi.org/10.18637/jss.v028.i08 ; manual https://cran.r-project.org/web/packages/coin/refman/coin.html. Inferência condicional e independência dentro dos blocos; permutabilidade deve corresponder à randomização e hipótese.
- Frossard e Renaud (2021), permuco: https://www.jstatsoft.org/article/view/v099i15 ; https://jaromilfrossard.github.io/permuco/. Métodos de permutação com variáveis de perturbação e medidas repetidas; não equivalem a permutar irrestritamente linhas ou a testar sempre efeitos relativos.
- R/engines.R constrói efeitos aleatórios ART para estratos de campo; mantém proibição de permuco em split_plot/split_split/strip_plot. Em R/effects-contrasts.R, agri_pairs apenas alerta sobre ART-C e usa Wilcoxon genérico. Se pareamento de blocos falha, recorre à comparação independente: risco crítico. O argumento factor não dirige a rota genérica, somente a rota wild; usar by completo. coin está em Suggests, sem chamada coin:: nos fontes. rank_response=TRUE em permuco muda a escala e não assegura a mesma hipótese de rankFD. A mensagem de erro de permuco menciona wild nativo como alternativa de campo, embora sua aplicabilidade deva ser verificada; corrigir posteriormente.
## Decisões para fases 03–08
ART-C deve ser rota explícita com chave estruturada dos contrastes; não extrair níveis dividindo rótulos ambíguos. Diferenciar efeito simples e diferença de diferenças. Manter bloqueio dos estratos de campo não suportados. Considerar coin para DIC e DBC admissíveis, exato em exemplos pequenos; permuco somente sob hipótese e transformação justificadas. Não substituir blocos incompletos por independência. Calibrar tipo I sob heterogeneidade, desbalanceamento, interação e dependência.
## Gate
Enumeração Python de 32 atribuições em cinco blocos pareados, com estatística de soma de diferenças e teste bilateral. Script R confere coin com a mesma estatística, guarda diagnósticos e ART-C, e compara execução do adaptador permuco com chamada direta na mesma escala. Validação de delineamentos complexos e simulações pendentes.

R indisponível; scripts não executados. Revisão não sistemática, dirigida a métodos e documentação primária; não certifica validade científica.
