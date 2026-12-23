# Bootstrap em blocos, sujeitos, ambientes e respostas

**Guia de desenvolvimento.** Dados sintéticos, sem resultados
experimentais reais. Os exemplos são pequenos para fins didáticos, não
certificam cobertura, calibração ou convergência. A execução está
desativada por padrão até a validação local. Para executar, configure
`AGRIRANK_RUN_VIGNETTES=1` antes de renderizar. Dependências opcionais
devem ser instaladas quando necessárias. Consulte o manual da versão
instalada.

## Blocos externos completos

``` r

d <- expand.grid(block=1:8,A=1:2,B=1:2,C=1:2)
d$y <- d$block+d$A+d$B+d$C+sin(seq_len(nrow(d)))
z <- agri_hierarchy_bootstrap(d,"y","block",c("A","B","C"),B=99)
z$table
tryCatch(agri_hierarchy_bootstrap(d[-1,],"y","block",c("A","B","C"),B=99),error=function(e) conditionMessage(e))
```

O procedimento preserva blocos externos completos, não estima
automaticamente todos os estratos de erro de parcelas subsubdivididas ou
faixas.

## Trajetórias completas

``` r

r <- expand.grid(subject=1:12,time=1:4)
r$g <- ifelse(r$subject<=6,"A","B")
r$y <- r$subject/5+r$time+sin(seq_len(nrow(r)))
z <- agri_repeated_bootstrap(r,"y","subject","time","g",B=99)
z$table
```

Ocasiões ausentes requerem método compatível. Não complete trajetórias
com zeros. O bootstrap simples desta função exige trajetórias completas.

## Ambientes observados e população de ambientes

``` r

e <- expand.grid(env=1:5,block=1:6,trt=c("A","B"))
e$y <- 5+e$block/8+(e$trt=="B")*e$env/5+sin(seq_len(nrow(e)))
a <- agri_multienv_bootstrap(e,"y","env","block","trt",scope="observed",B=99)
b <- agri_multienv_bootstrap(e,"y","env","block","trt",scope="population",B=99)
a$table; b$table
```

O alvo observado condiciona aos ambientes estudados; o alvo populacional
requer ambientes independentes representativos. Não há correção espacial
automática.

## Respostas e rankings

``` r

m <- expand.grid(block=1:8,trt=c("A","B"))
m$y <- m$block/3+(m$trt=="B")+sin(seq_len(nrow(m)))
m$z <- 2*m$y+cos(seq_len(nrow(m)))
v <- agri_multivariate_bootstrap(m,c("y","z"),"trt",block="block",simultaneous=TRUE,B=99)
v$table
r <- expand.grid(block=1:8,item=c("A","B","C"))
r$y <- ifelse(r$item=="C",0,1)
x <- agri_rankings(y~item,r,block="block",worth=FALSE)
agri_rankings_bootstrap(x,B=99)$stability
agri_rankings_bootstrap(agri_rankings(y~item,r[-1,],block="block",worth=FALSE),B=99)$stability
```

As respostas são reamostradas conjuntamente. A frequência de primeira
posição não é probabilidade de superioridade populacional; rankings
incompletos não geram classificação global por esta rota.

## Germinação e censura

``` r

g <- data.frame(u=rep(1:3,each=3),s=rep(c(0,2,4),3),e=rep(c(2,4,Inf),3),n=c(2,3,1,1,4,1,2,2,2))
agri_tte_bootstrap(g,"n","s","e","u",B=99)$table
```

A última inspeção registra sementes censuradas; a rota exige calendário
comum e preserva bandejas. Não estima o Turnbull bootstrap geral.
