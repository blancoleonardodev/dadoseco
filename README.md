# dadoseco

Scripts para resolver os exercícios da disciplina de Dados em Economia.

## Exercício 1

O script [`R/exercicio1.R`](R/exercicio1.R) baixa a PNAD Contínua do 4º trimestre de 2024 usando o pacote [`PNADcIBGE`](https://cran.r-project.org/package=PNADcIBGE) e produz:

- A taxa de desocupação por cor/raça (arquivo `outputs/exercicio1/taxa_desocupacao_cor.csv`).
- O boxplot das horas trabalhadas por cor/raça (`outputs/exercicio1/boxplot_horas_cor.png`).
- O gráfico de dispersão de rendimento por cor/raça (`outputs/exercicio1/scatter_rendimento_cor.png`).

Para executar:

```r
install.packages(c("PNADcIBGE", "srvyr", "dplyr", "ggplot2", "readr", "scales"))
source("R/exercicio1.R")
```

Os resultados serão salvos na pasta `outputs/exercicio1/`.
