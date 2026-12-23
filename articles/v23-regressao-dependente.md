# Curvas condicionais, dependência e validação preditiva

**Guia de desenvolvimento.** Dados sintéticos, sem resultados
experimentais reais. Os exemplos são pequenos para fins didáticos, não
certificam cobertura, calibração ou convergência. A execução está
desativada por padrão até a validação local. Para executar, configure
`AGRIRANK_RUN_VIGNETTES=1` antes de renderizar. Dependências opcionais
devem ser instaladas quando necessárias. Consulte o manual da versão
instalada.

## Interação entre cultivar e dose

``` r

if(requireNamespace("mgcv",quietly=TRUE)) {
  d <- expand.grid(x=0:7,g=factor(c("A","B")),r=1:12)
  d$x[d$g=="B"] <- d$x[d$g=="B"]+2
  set.seed(84)
  d$y <- 4+d$x*(1+(d$g=="B"))+rnorm(nrow(d),sd=.3)
  f <- agri_np_regression(y~x+g,d,method="gam",gam_structure="varying",k=4)
  z <- agri_np_group_curves(f,"x","g",n=6)
  z$range; z$contrasts
  if(requireNamespace("multcompView",quietly=TRUE)) {
    c <- agri_np_curve_cld(f,"x","g",n=6,indices=c(2,4),B=99)
    agri_regression_plot(c)
  }
}
```

O suporte comum evita comparações fora do intervalo estudado para um dos
grupos. Letras são obtidas das bandas simultâneas dos contrastes e não
da sobreposição de bandas das curvas.

## Correlação dentro de parcelas

``` r

if(requireNamespace("nlme",quietly=TRUE)) {
  set.seed(21)
  d <- expand.grid(time=0:5,plot=factor(1:12))
  d$y <- 3+d$time+rep(rnorm(12),each=6)+rnorm(nrow(d))
  f <- agri_reg_correlated(y~time,d,group="plot",coordinates="time")
  summary(f)
  tryCatch(agri_reg_correlated(y~time,rbind(d,d[1,]),group="plot",coordinates="time"),error=function(e) conditionMessage(e))
}
```

GLS é paramétrico; a correlação contínua não substitui diagnóstico
residual ou efeitos aleatórios quando necessários. Para campo espacial,
declare coordenadas e agrupamento compatíveis; o adaptador não fornece
bootstrap espacial.

## Validação cruzada

``` r

d <- data.frame(x=rep(0:9,each=3))
d$y <- 3+d$x+sin(seq_len(nrow(d)))/10
z <- agri_np_compare(y~x,d,methods="smoothing_spline",weights=seq_len(nrow(d)),kfold=3)
z
attr(z,"fold_diagnostics")
```

O ajuste pode usar pesos, mas as métricas preditivas atuais são não
ponderadas. Não compare modelos sobre conjuntos distintos de linhas
válidas. Para unidades dependentes, folds devem respeitar o delineamento
e o alvo de previsão.
