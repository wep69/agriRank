# Validação 03A–03C

1. Extraia o snapshot 03C, instale dependências e execute `R CMD INSTALL .` em biblioteca isolada.
2. Execute `Rscript -e "testthat::test_local('.', filter='phase-03|strata-df|design|coverage-guards')"` e depois todos os testes.
3. Execute `python audit/01B/check_api.py .` e R CMD build/check.
4. Verifique os graus de liberdade por estrato com os testes de referência aov já presentes. Acrescente simulações de erro tipo I e potência para ART em parcelas subdivididas e faixas antes de certificação.
5. Confirme que os bloqueios de layouts incompletos e replicados não são contornados pelos módulos de contrastes e reamostragem. Permuco com bloco fixo não certifica permutações restritas.
6. A validação estática não comprova independência nem a randomização efetivamente realizada. A identificação física de unidades adicionais e os métodos hierárquicos de bootstrap continuam pendentes.
