# Validação local do agriRank (Windows 11, Linux, macOS)

1. Extraia o ZIP em pasta nova. Instale R >= 4.1.0 (preferir a versão estável atual), ferramentas de compilação compatíveis (Rtools no Windows), Pandoc e distribuição LaTeX com XeLaTeX. Verifique também Cairo, fontes gregas e dependências opcionais. Use PowerShell ou terminal, com Rscript no PATH.
2. No diretório pai da pasta extraída, execute:

```powershell
Rscript "agriRank-main/audit/13C/validate_local.R" "agriRank-main" "validation-13C" --install-deps --extended
```

Sem `--install-deps`, o script apenas verifica as dependências. Sem `--extended`, os oráculos, benchmarks e exportações visuais ficam explicitamente pendentes. O script instala o pacote em biblioteca nova, mas permite dependências já instaladas nas bibliotecas existentes; não constitui isolamento total de dependências. Não reutilize pasta de resultados. Nenhuma publicação é realizada.

3. Examine ledger.csv, dependencies.csv, sessionInfo.txt, todos os logs, agriRank.Rcheck/00check.log e o tar.gz gerado. O check exige Status: OK para aprovação automática; qualquer NOTE exige revisão documentada. Reexecute após correções em nova pasta. Não suprima warnings nem remova exemplos para obter aprovação.
4. Execute a calibração integral separadamente, com a biblioteca da validação disponível (configure R_LIBS_USER para validation-13C/library):

```powershell
Rscript "agriRank-main/audit/12C/simulate.R" "calibration-12C" 2000 1999
```

O protocolo 12C não cobre todos os delineamentos. Pré-registre tolerâncias, revise MCSE, cobertura, erro tipo I, falhas e amplie a calibração para métodos hierárquicos, não regulares e longitudinais. Revise as 12 verificações visuais de audit/12F/review_checklist.csv e a diversidade dos exemplos. Para as vinhetas HTML e PDF, use audit/11F/validar_documentacao.R na árvore de desenvolvimento, registrando os logs. Nenhum retorno de código 0 isolado autoriza promoção a 1.0.0.
