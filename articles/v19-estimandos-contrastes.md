# Delineamentos, estimandos e contrastes agrícolas

**Guia de desenvolvimento.** Dados sintéticos, sem resultados
experimentais reais. Os exemplos são pequenos para fins didáticos, não
certificam cobertura, calibração ou convergência. A execução está
desativada por padrão até a validação local. Para executar, configure
`AGRIRANK_RUN_VIGNETTES=1` antes de renderizar. Dependências opcionais
devem ser instaladas quando necessárias. Consulte o manual da versão
instalada.

## Unidade experimental e estimando

No DIC, a parcela é a unidade independente. No DBC completo, as
comparações devem manter o bloco. Efeitos relativos ponderados e
equiponderados diferem quando os tamanhos dos grupos são distintos. Não
interprete efeito relativo como diferença de produtividade em Mg/ha.

``` r

d <- data.frame(cultivar=factor(rep(c("A","B"),c(6,8))),
                yield=c(1:6,3:10))
f <- np_crd(yield~cultivar,d)
agri_effects(f)
agri_pairs(f)
C <- matrix(c(1,-1),1,dimnames=list("A-B",c("A","B")))
agri_contrast(f,C,B=99,seed=12)
```

``` r

b <- expand.grid(cultivar=factor(c("A","B")), block=factor(1:8))
b$yield <- as.numeric(b$block)/4 + as.numeric(b$cultivar) + sin(seq_len(nrow(b)))
f_b <- np_rcbd(yield~cultivar,b,block,method="friedman")
agri_pairs(f_b)
agri_effects(f_b,ci=TRUE,B=99,seed=12)
```

O teste de Friedman requer uma observação por tratamento dentro de cada
bloco completo. Um bloco incompleto não deve ser analisado como
observações independentes. A interpretação de intervalos bootstrap
depende da população de blocos.

## Equivalência não é ausência de significância

``` r

set.seed(24)
e <- data.frame(cultivar=factor(rep(c("control","new"),each=60)),yield=rnorm(120,5,.8))
f_e <- np_crd(yield~cultivar,e)
agri_equivalence(f_e,"control",-.15,.15)
agri_equivalence(f_e,"control",lower=-.10,type="noninferiority")
```

As margens ilustrativas estão na escala de superioridade estocástica
centrada em 0,5. O pesquisador deve justificar suas margens antes da
análise. A inferência é exploratória enquanto a calibração está
pendente.

## Interação e família de comparações

``` r

if (requireNamespace("ARTool",quietly=TRUE) && requireNamespace("emmeans",quietly=TRUE)) {
  set.seed(25)
  t <- expand.grid(A=factor(c("A1","A2")),B=factor(c("B1","B2")),C=factor(c("C1","C2")),rep=1:8)
  t$yield <- 5+rnorm(nrow(t))+.8*as.numeric(t$A)*as.numeric(t$B)*as.numeric(t$C)
  f_t <- np_factorial(yield~A*B*C,t,method="ART")
  print(f_t)
  agri_pairs(f_t,factor="A",method="artc")
  agri_interaction(f_t)
  agri_factorial_pairs(f_t,method="artc",scope="global")
}
```

Leia primeiro os testes globais; a decisão de desdobrar é científica e
não automática. Ajuste global, por direção ou por estrato define
famílias diferentes. ART-C e comparações de efeitos relativos não são
intercambiáveis. Não produza letras para famílias incompletas.
