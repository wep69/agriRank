# Regressões dose-resposta, quantis e platôs

**Guia de desenvolvimento.** Dados sintéticos, sem resultados
experimentais reais. Os exemplos são pequenos para fins didáticos, não
certificam cobertura, calibração ou convergência. A execução está
desativada por padrão até a validação local. Para executar, configure
`AGRIRANK_RUN_VIGNETTES=1` antes de renderizar. Dependências opcionais
devem ser instaladas quando necessárias. Consulte o manual da versão
instalada.

## Ajustes resistentes e quantílicos

Use a dose em unidade física; não a transforme automaticamente em
categoria quando a pergunta é quantitativa. O Rfit retorna um objeto
nativo e não possui integração automática ao bootstrap central.

``` r

d <- data.frame(x=rep(0:8,each=3))
d$y <- 2+1.3*d$x+sin(seq_len(nrow(d)))*.4
d$y[5] <- d$y[5]+5
if(requireNamespace("Rfit",quietly=TRUE)) print(agri_rank_linear(y~x,d))
if(requireNamespace("mblm",quietly=TRUE)) {
  agri_np_regression(y~x,d,method="theil_sen")
  agri_np_regression(y~x,d,method="siegel")
}
if(requireNamespace("quantreg",quietly=TRUE)) agri_np_regression(y~x,d,method="quantile",tau=.5)
```

``` r

if(requireNamespace("quantreg",quietly=TRUE)) {
  set.seed(31)
  q <- data.frame(x=rep(1:12,each=8))
  q$y <- 2+8*q$x/(3+q$x)+rnorm(nrow(q),sd=.25)
  agri_np_nonlinear_quantile(y~a+b*x/(c+x),q,c(a=2,b=8,c=3),tau=.5)
  agri_np_nonlinear_quantile(y~a+b*x/(c+x),q,c(a=2,b=8,c=3),tau=.75)
  tryCatch(agri_np_nonlinear_quantile(y~a+b*x/(c+x),q,c(a=2,b=8,c=3),tau=1),error=function(e) conditionMessage(e))
}
```

Examine identificação e convergência; quantis diferentes não estimam a
média. Não use o adaptador nlrq com pesos ou dependência entre parcelas.

## Platôs e modelos de crescimento

``` r

p <- data.frame(x=rep(0:8,each=4))
p$y <- 3+2*pmin(p$x,4)+sin(seq_len(nrow(p)))*.2
l <- agri_np_plateau(y~x,p,B=99)
q <- agri_np_plateau(y~x,p,model="quadratic_plateau")
agri_regression_table(l,"coefficients")
agri_regression_plot(l,predictor_unit="kg/ha",response_unit="Mg/ha")
```

``` r

g <- data.frame(x=rep(0:10,each=4))
g$y <- 2+8*g$x/(2+g$x)+sin(seq_len(nrow(g)))*.1
fit <- agri_np_dose_growth(y~x,g,model="emax")
predict(fit,c(0,2,8))
g$y <- 1+10*plogis(g$x-4)+sin(seq_len(nrow(g)))*.1
for(m in c("logistic","gompertz","richards")) {
  print(tryCatch(agri_np_dose_growth(y~x,g,model=m),error=function(e) conditionMessage(e)))
}
```

Os motores implementados são para curvas crescentes e unidades
independentes. Um ótimo de fronteira ou platô não identifica uma dose
única. Compare modelos com critérios preditivos, plausibilidade
biológica e diagnóstico, não apenas ajuste interno.
