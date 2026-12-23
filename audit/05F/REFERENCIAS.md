# Referência metodológica

R package boot, documentação de boot.ci: https://cran.rstudio.org/web/packages/boot/refman/boot.html (consultado nesta etapa). Os cinco métodos são distintos; BCa requer influências ou jackknife adequado e studentizado requer variâncias por replicação. O agriRank usa quantis tipo 7, não a interpolação de boot.ci.

Comparar resultados por simulação com boot::boot.ci, sem exigir igualdade exata de interpolação. Verificar cobertura, assimetria, degeneração, dependência, pequena amostra e caudas; não usar BCa automaticamente em ótimos não regulares, ranks discretos ou restrições de forma.
