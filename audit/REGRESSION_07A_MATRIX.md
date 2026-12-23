# Auditoria dos motores de regressão

- Theil-Sen/Siegel: verificar alinhamento de fórmula e predição, empates e complexidade.
- Quantile/smooth quantile: tau escalar validado; revisar pesos, crossing e distribuição de resíduos.
- LOESS/spline/kernel: revisar fronteiras, extrapolação e seleção de suavização.
- GAM/SCAM: testar convergência, família/link, basis, efeitos de bloco, estrutura espacial.
- COBS/isotonic/unimodal/umbrella: validar restrições e estimandos em fronteiras; reconstrução de fórmula protegida.
- Discrete kernel/integer grid: validar suporte, empates, previsão e replay.
- Novos motores segmentados e dose-resposta: ainda não implementados. Comparar com referências independentes.
- Verificar explicitamente por simulação a adequação de bootstrap e cobertura antes da promoção.
