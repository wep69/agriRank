# agriRank | Subfase 01A: auditoria estática e baseline

Versão 0.14.1.9002, derivada de 0.14.1.9001. A fase é documental e não altera a implementação estatística. Foram mantidos integralmente os arquivos R, NAMESPACE, testes e Rd do snapshot de entrada. Alterações externas à pasta audit: DESCRIPTION (versão), NEWS.md (registro) e .Rbuildignore (exclusão do material de desenvolvimento). O ZIP não foi produzido por R CMD build.

## Resultado estático

- 80 funções exportadas, todas com definição textual e alias Rd encontrado.
- 51 registros S3, todos com definição textual encontrada.
- 260 definições de funções no código-fonte, incluindo o operador entre crases; 38 arquivos R.
- 82 Rd, 28 arquivos test-*.R e 15 vinhetas Rmd. O helper de testes não integra a contagem dos 28.
- Todas as 80 exportações apresentam ao menos uma ocorrência textual de chamada nos testes; somente agri_p não apresenta ocorrência literal de chamada nas vinhetas. Isso não mede cobertura nem garante que as chamadas sejam executadas. A extração de assinaturas é léxica, não é parser R.
- NAMESPACE e todos os arquivos R idênticos byte a byte ao snapshot anterior. A matriz de riscos possui triagem por módulo replicada por função, não laudos independentes de 260 funções.

## Achados confirmados na leitura do código

1. R/effects-contrasts.R: agri_effects() (linha 59) recebe ci/B/seed mas a rota ordinária não calcula intervalos. A expressão atual de efeito relativo pode ser zero para grupo único/todos empatados e não é o efeito relativo usual contra a mistura empírica (que é 0,5 em todos empatados). Revisar ponderação e estimando antes de substituir, inclusive testes da expressão anterior.
2. R/effects-contrasts.R: agri_pairs() (126) não passa B à rotina interna .pair_effect() na rota independente e não produz IC pareado; quando pareamento não é possível, recorre ao teste independente. Bloquear inferência incompatível com unidade experimental e documentar perdas por pares incompletos. No caso pareado, a coluna hodges_lehmann contém mediana das diferenças, não o pseudomediano de Walsh em geral.
3. R/regression-effect-test.R: .np_refit_y() (39) não encaminha pesos; o cabeçalho afirma validade para todos os motores, o que exige restrições e validação. Modelos reduzidos devem preservar hierarquia e termos transformados.
4. R/regression-multiresponse.R: amostragem compartilhada já existe (125), mas a chamada de reajuste repassa ... sem indexar possíveis pesos por observação; requer rota de reajuste fiel e distinção entre alvo marginal/condicional.
5. R/regression.R: agri_integer_bootstrap() (2014) rejeita pesos explicitamente, em vez de descartá-los. Não classificar conjunto de massa bootstrap como IC de cobertura confirmada. agri_np_bootstrap() já contém as melhorias .9001; ainda falta auditoria de configuração completa, falhas e estratos.
6. R/incomplete-wild.R: método nativo rotulado experimental no próprio objeto; mantém pressuposto MCAR e precisa de oráculo independente. Não retirar as proteções existentes de medidas repetidas com bloco adicional.
7. R/regression-longitudinal.R: reconstrução de fórmula por nomes de preditores em agri_np_longitudinal() requer teste de preservação de interações/transformações. Quatro sujeitos não constituem garantia de cobertura.
8. .github/workflows/r.yml: CI inclui R 3.6.3, incompatível com Depends R >= 4.1.0, e verifica apenas macOS. Corrigir em fase de engenharia, testar Windows/Linux/macOS e versões compatíveis; não afirmar que CI foi executada.

## Priorização

P0: possível invalidação do estimando/inferência; P1: risco metodológico ou computacional relevante; P2: apresentação/integração; P3: manutenção. As planilhas CSV indicam alvos de revisão por módulo, não afirmam que cada função tenha defeito. Regressões e bootstrap serão corrigidos nas fases 04–07, CLD tripla em 08, tabelas e figuras em 09–10. A auditoria não altera silenciosamente resultados anteriores.

## Evidência e reprodução

`python audit/01A/audit_inventory.py . audit/01A/recheck` recria inventário e manifesto (exclui audit). Compare CSV e JSON com a linha de base. Em Windows 11, com R >= 4.1, instale dependências do pacote (incluindo pkgload/testthat), abra terminal no diretório extraído e execute `Rscript audit/01A/validate_local.R`. Em seguida, `R CMD build .` e `R CMD check --as-cran agriRank_0.14.1.9002.tar.gz` na pasta onde o tarball for produzido. Guardar logs e sessionInfo. O verificador local foi preparado, não executado aqui. Não é substituto de validação científica ou de simulações. R/Rscript não estão disponíveis neste ambiente.

## Gate e continuidade

01A: inventário e baseline estáticos entregues; validação dinâmica pendente. 01B: congelamento formal da API, contratos de argumentos, classes, campos de retorno, depreciações e compatibilidade. O snapshot é candidato de desenvolvimento, não versão final. A especificação executável do SCIENTIFIC_PACKAGE_BUILDER não foi acessada nesta etapa; segue-se o roadmap consolidado incluído no pacote.
