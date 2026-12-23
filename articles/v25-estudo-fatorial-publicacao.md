# Estudo de caso: cultivar, irrigação e adubação

**Guia de desenvolvimento.** Dados sintéticos, sem resultados
experimentais reais. Os exemplos são pequenos para fins didáticos, não
certificam cobertura, calibração ou convergência. A execução está
desativada por padrão até a validação local. Para executar, configure
`AGRIRANK_RUN_VIGNETTES=1` antes de renderizar. Dependências opcionais
devem ser instaladas quando necessárias. Consulte o manual da versão
instalada.

## Dados sintéticos

Um DIC fatorial de três fatores qualitativos é utilizado para demonstrar
a apresentação. Cada linha representa uma parcela independente; não há
medidas repetidas. As doses são tratadas como classes neste exemplo; um
gradiente quantitativo requer avaliação das curvas.

``` r

set.seed(82)
d <- expand.grid(cultivar=factor(c("C1","C2")),irrigacao=factor(c("I1","I2")),adubacao=factor(c("N1","N2")),rep=1:8)
d$yield <- 5+rnorm(nrow(d),sd=.8)+.6*as.numeric(d$cultivar)*as.numeric(d$adubacao)
agri_descriptive_table(d,"yield",by=c("cultivar","irrigacao","adubacao"),response_unit="Mg/ha")
```

## Decisão inferencial e apresentação

``` r

if(requireNamespace("ARTool",quietly=TRUE) && requireNamespace("emmeans",quietly=TRUE) && requireNamespace("multcompView",quietly=TRUE)) {
  fit <- np_factorial(yield~cultivar*irrigacao*adubacao,d,method="ART")
  print(fit)
  agri_omnibus_table(fit)
  # Demonstração da API, não decisão automática pós-teste.
  z <- agri_factorial_cld(fit,method="artc",scope="global")
  tab <- agri_comparison_table(z,layout="wide",decimal_mark=",",response_unit="Mg/ha")
  tab$display
  g <- agri_factorial_plot(z,response_unit="Mg/ha")
  print(g)
  agri_export_table(tab,tempfile(fileext=".html"))
  agri_save_plot(g,tempfile(fileext=".png"),width=180,height=120,dpi=300)
}
```

Minúsculas comparam cultivares dentro de irrigação e adubação;
maiúsculas comparam irrigações dentro de cultivar e adubação; gregas
comparam adubação dentro de cultivar e irrigação. Letras iguais não
provam equivalência. A legenda precisa indicar famílias e ajuste. As
medianas e quartis são descritivos, enquanto ART-C usa a escala de
postos alinhados. Não se deve confundir estas escalas.

## Reprodutibilidade editorial

Preserve o objeto de comparação, tabela numérica e metadados; não edite
letras no Word sem atualizar o objeto de origem. Use PDF/SVG para
vetores e TIFF/PNG quando solicitado. Verifique fontes gregas,
legibilidade, unidades, cortes e correspondência entre tabela e figura.
Os exemplos não representam um ensaio real nem garantem interação
significativa.
