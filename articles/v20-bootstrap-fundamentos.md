# Bootstrap: unidade de reamostragem e intervalos

**Guia de desenvolvimento.** Dados sintéticos, sem resultados
experimentais reais. Os exemplos são pequenos para fins didáticos, não
certificam cobertura, calibração ou convergência. A execução está
desativada por padrão até a validação local. Para executar, configure
`AGRIRANK_RUN_VIGNETTES=1` antes de renderizar. Dependências opcionais
devem ser instaladas quando necessárias. Consulte o manual da versão
instalada.

## Escolha da unidade

Use observações independentes para um DIC, estratos de tratamento para
efeitos relativos, blocos completos para um DBC e sujeitos para séries
repetidas. Reamostragem de linhas em dados dependentes compromete a
inferência. Um número baixo de replicações é usado apenas para exemplos.

``` r

d <- data.frame(g=factor(rep(c("A","B"),c(6,8))),y=c(1:6,3:10))
f <- np_crd(y~g,d)
z <- agri_effect_bootstrap(f,B=99,seed=8,keep_replicates=TRUE)
u <- agri_effect_bootstrap(f,estimand="unweighted",B=99,seed=8)
C <- matrix(c(1,-1),1,dimnames=list("A-B",c("A","B")))
s <- agri_effect_bootstrap(f,C,B=99,method="simultaneous",seed=8)
```

Compare os estimandos antes dos intervalos. O Max-T usa a distribuição
conjunta das estatísticas; não equivale a múltiplos intervalos pontuais.

## Cinco intervalos

``` r

x <- c(2,4,5,7,8,10,13,16)
set.seed(42)
b <- replicate(999, { z <- sample(x,replace=TRUE); c(mean(z),sd(z)/sqrt(length(z))) })
j <- matrix(vapply(seq_along(x),function(i) mean(x[-i]),numeric(1)),nrow=1)
for(m in c("percentile","basic","normal")) print(agri_boot_interval(mean(x),b[1,,drop=FALSE],method=m))
agri_boot_interval(mean(x),b[1,,drop=FALSE],method="bca",jackknife=j)
agri_boot_interval(mean(x),b[1,,drop=FALSE],method="studentized",se=sd(x)/sqrt(length(x)),replicate_se=b[2,,drop=FALSE])
```

BCa exige jackknife compatível; studentização exige erros-padrão por
replicação. Não passe jackknife de linhas a um experimento por
conglomerados. Intervalos pontuais não garantem cobertura simultânea.
Registre falhas, seed, número de replicações válidas e o nível de
confiança.

``` r

tryCatch(agri_boot_interval(mean(x),b[1,,drop=FALSE],method="bca"),error=function(e) conditionMessage(e))
```

## Processamento paralelo

Quando `future` e `future.apply` estiverem disponíveis, configure um
plano explícito e compare as replicações de uma execução serial com as
paralelas usando a mesma seed. Não presuma equivalência sem testar. Para
uma publicação, investigue estabilidade Monte Carlo e use orçamento
maior de replicações.
