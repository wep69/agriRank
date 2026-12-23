# 05F | 0.18.0.9006

Nova função pública agri_boot_interval() para os cinco intervalos, com BCa por jackknife fornecido e studentização por erros-padrão observados e por replicação.

Exige alinhamento das matrizes; rejeita aceleração degenerada, caudas não resolvidas, erros-padrão inválidos e alvos não finitos. BCa restrito ao contrato de unidades independentes e intercambiáveis declarado pelo usuário; nenhuma certificação automática de delineamento. Integração automática em regressões e efeitos complexos fica para a fase 06. Não é intervalo simultâneo.

Validação em R pendente; auditoria estática não certifica cobertura ou convergência.
