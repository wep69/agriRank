# agriRank | Guia rápido de desenvolvimento

**0.24.0.9005 · exemplos não executados nesta revisão**

| Objetivo | Entrada e função |
|---|---|
| Declarar DIC/DBC | `np_crd`, `np_rcbd`, `agri_design` |
| Testar interação | `np_factorial`, `agri_interaction` |
| Estimar efeitos | `agri_effects`, `agri_effect_bootstrap` |
| Desdobrar interação | `agri_factorial_pairs`, `agri_factorial_cld` |
| Avaliar dose | `agri_np_regression`, `agri_np_plateau`, `agri_np_dose_growth` |
| Estimar incerteza | `agri_np_bootstrap`, `agri_boot_interval` |
| Avaliar decisões | `agri_dose_decision`, `agri_np_optimum_set` |
| Apresentar | `agri_comparison_table`, `agri_factorial_plot` |
| Exportar | `agri_export_table`, `agri_save_plot` |

**Unidade de reamostragem:** DIC: unidade independente; DBC: bloco completo; longitudinal: sujeito; multiambiente: alvo observado ou populacional. BCa exige jackknife apropriado; studentização exige erros-padrão por réplica. Não misture famílias de comparação.

**Três alfabetos:** a, b, c: primeiro fator; A, B, C: segundo; α, β, γ: terceiro. Condicionar pelos demais fatores. Letras iguais não significam equivalência. Para doses quantitativas, priorize curvas e contrastes de tendências.

**Checklist:** identificar delineamento, estimando, escala, dados ausentes, ajuste múltiplo, IC, replicações válidas, seed, diagnóstico e suporte experimental. Preservar RDS, dados e código. A calibração dos métodos exploratórios permanece pendente.
