# agriRank | 01B: congelamento formal da API

Versão 0.14.1.9003, derivada de 0.14.1.9002. As 80 funções exportadas e os 51 métodos S3 tiveram suas assinaturas congeladas, incluindo ordem, argumentos e valores-padrão. Foram preservados 80 registros de contratos documentais (uso, argumentos e retorno). Seis esquemas mínimos de retorno foram explicitados: delineamento, ajuste por postos, regressão, bootstrap de curvas, bootstrap de coeficientes e tabela de predições. São contratos estruturais, não certificação de validade estatística.

A comparação estática passou. O controle negativo em cópia temporária detectou alteração de assinatura, remoção de registro S3 e exportação sem definição. Os 38 arquivos R e NAMESPACE permanecem idênticos aos da versão anterior. Somente DESCRIPTION e NEWS foram modificados entre os arquivos preexistentes; foram adicionados os artefatos de auditoria e um arquivo de testes com três casos de teste de esquema.

A política de compatibilidade não impede correções de estimandos inválidos. Mudanças científicas justificadas exigirão registro, migração, documentação e testes. O comparador estático é léxico e não substitui o parser R. Os contratos documentais ainda não foram verificados em todas as rotas e motores. O verificador em R e os testes de retorno não foram executados porque R/Rscript estão indisponíveis. Não foi realizado R CMD build/check. Não se certifica compatibilidade de objetos serializados. O SCIENTIFIC_PACKAGE_BUILDER foi seguido pelo roadmap existente, sem execução direta.

Próxima subfase: 01C, consolidação de riscos científicos, versão 0.14.1.9004.
