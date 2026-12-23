# Ótimos agronômicos, econômicos e superfícies

**Guia de desenvolvimento.** Dados sintéticos, sem resultados
experimentais reais. Os exemplos são pequenos para fins didáticos, não
certificam cobertura, calibração ou convergência. A execução está
desativada por padrão até a validação local. Para executar, configure
`AGRIRANK_RUN_VIGNETTES=1` antes de renderizar. Dependências opcionais
devem ser instaladas quando necessárias. Consulte o manual da versão
instalada.

## Decisão em suporte discreto

``` r

d <- data.frame(x=rep(0:7,each=3))
d$y <- 2+3*pmin(d$x,4)
f <- agri_np_plateau(y~x,d)
z <- agri_dose_decision(f,0:7,c(agronomic=0,high=4))
z$optima
agri_decision_plot(z,predictors="dose")
```

A razão entre preço do insumo e preço do produto deve ser expressa em
unidades compatíveis com dose e resposta. Cenários não representam risco
de mercado estimado. Mantenha empates; nunca arredonde um ótimo contínuo
para uma decisão inteira sem avaliar os candidatos admissíveis.

## Conjunto candidato ao ótimo

``` r

d <- data.frame(x=rep(1:8,each=3))
d$y <- 20-(d$x-4)^2+rep(c(-1,0,1),8)
f <- agri_np_regression(y~x,d,method="smoothing_spline")
z <- agri_np_optimum_set(f,data.frame(x=1:8),B=99)
z$table
agri_np_derivative_bootstrap(f,B=99,n=15,simultaneous=FALSE)$table
```

A cobertura dos conjuntos depende das bandas e do suporte. Frequências
bootstrap de ótimo não são probabilidades de cobertura. A derivada
estimada requer interpretação da escala da dose e da resposta.

## Superfície factível

``` r

if(requireNamespace("mgcv",quietly=TRUE)) {
  d <- expand.grid(x=0:5,z=0:5,r=1:3)
  d <- subset(d,x+z<=5)
  d$y <- 12-(d$x-2)^2-(d$z-2)^2+sin(d$r)*.1
  f <- agri_np_regression(y~x+z,d,method="gam",k=4)
  o <- agri_np_surface_candidates(f,c("x","z"),support="hull",n=8,price_ratios=c(z=.4,x=.2))
  o$table
}
```

Envoltório convexo é apenas uma aproximação de viabilidade. Restrições
agronômicas adicionais devem ser explicitamente respeitadas. Não
interprete regiões não amostradas como recomendações validadas.
