# Validação local 03D–03F

1. Extrair o snapshot 03F. Executar `python audit/01B/check_api.py .`.
2. Instalar dependências e executar `Rscript -e "testthat::test_local('.', filter='phase-03|incomplete-wild|integration-012|public-workflows|regression-waves-5-6')"`. Executar depois toda a suíte e R CMD build/check.
3. Comparar os efeitos e testes do motor wild em dois conjuntos idênticos, um com NAs explícitos e outro com linhas ausentes; manter as mesmas unidades e ocasiões registradas. Verificar calibração MCAR por simulação; MAR e MNAR exigem metodologia adicional.
4. Verificar modelos por ambiente com blocos aninhados; ausência de ajuste espacial não é ausência de dependência. `source('audit/03E/spatial_layout.R')` fornece diagnóstico descritivo de coordenadas projetadas, sem inferência. Validar alternativas espaciais e bootstrap em fases posteriores.
5. Verificar comparadores de sujeitos completos quando uma célula perde todas as unidades; não comparar estimandos diferentes. Testar fórmulas longitudinais e a preservação de unidades na reamostragem.
6. As verificações estáticas e ZIP não certificam resultados em R. Não promover à versão 1.0.0 até os gates científicos e computacionais.
