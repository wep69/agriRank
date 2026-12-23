# Validação local 04A–04C

1. Extrair 04C, executar `python audit/01B/check_api.py .` e instalar dependências.
2. `Rscript -e "testthat::test_local('.', filter='phase-04|phase-01d|author-report-0141|cld-conover|public-workflows|coverage-targets')"` e depois a suíte completa, R CMD build/check.
3. Simular células desbalanceadas e empates; comparar efeitos ponderados e não ponderados com probabilidades de superioridade diretas e rankFD (mesma orientação e alvo).
4. Simular DIC e DBC completo, blocos independentes, efeitos nulos e alternativos; estimar cobertura dos IC pontuais e erro tipo I dos Wald exploratórios com IC Monte Carlo; incluir heterocedasticidade, empates, assimetria, blocos pequenos e respostas ausentes. Não inferir para blocos fixos sem justificar população-alvo.
5. Verificar contrastes triplos em todas as direções e nomes com delimitadores; validar maxT conjunto, replicações não finitas e estatísticas de variância zero. Comparar taxas de erro familiar.
6. ART-C, BCa, studentização geral e calibração inferencial ainda não concluídos.
