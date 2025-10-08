# Exercício 1 - PNAD Contínua 4º trimestre de 2024
# Este script baixa a PNAD Contínua, calcula a taxa de desocupação por cor/raça
# e produz os gráficos solicitados.

# Pacotes necessários ------------------------------------------------------
suppressPackageStartupMessages({
  library(PNADcIBGE)
  library(srvyr)
  library(dplyr)
  library(ggplot2)
  library(readr)
  library(scales)
})

# Configuração -------------------------------------------------------------
# Para manter os resultados organizados, salvamos tudo na pasta outputs.
output_dir <- file.path("outputs", "exercicio1")
if (!dir.exists(output_dir)) {
  dir.create(output_dir, recursive = TRUE)
}

# Funções auxiliares -------------------------------------------------------
rotulo_cor <- function(codigo_cor) {
  dplyr::recode(
    as.character(codigo_cor),
    "1" = "Branca",
    "2" = "Preta",
    "3" = "Amarela",
    "4" = "Parda",
    "5" = "Indígena",
    .default = "Sem declaração"
  )
}

# Baixar microdados --------------------------------------------------------
# O argumento design = TRUE já devolve o objeto de survey com os pesos
# calibrados de acordo com a documentação do IBGE.
pnadc_design <- get_pnadc(
  year = 2024,
  quarter = 4,
  vars = c("VD4002", "V2010", "VD4019", "VD4016"),
  design = TRUE
)

# Conversão para o formato srvyr facilita o uso do dplyr -------------------
pnadc_srvyr <- pnadc_design %>%
  as_survey_design() %>%
  mutate(
    cor_raca = rotulo_cor(V2010),
    desocupado = case_when(
      VD4002 == 2 ~ 1,
      VD4002 == 1 ~ 0,
      TRUE ~ NA_real_
    ),
    horas_trabalhadas = VD4019,
    rendimento = VD4016
  )

# a) Taxa de desocupação por cor/raça -------------------------------------
taxa_desocupacao <- pnadc_srvyr %>%
  group_by(cor_raca) %>%
  summarise(
    taxa = survey_mean(desocupado, vartype = c("se", "ci"), na.rm = TRUE)
  ) %>%
  mutate(across(c(taxa, taxa_low, taxa_upp, taxa_se), ~ .x * 100)) %>%
  arrange(desc(taxa))

readr::write_csv(taxa_desocupacao, file.path(output_dir, "taxa_desocupacao_cor.csv"))

# b) Boxplot das horas trabalhadas por cor/raça ----------------------------
# Para gráficos com ggplot2 precisamos de um data frame. Como o objeto de survey
# armazena as variáveis em pnadc_design$variables, usaremos essa base.

dados_variaveis <- pnadc_design$variables %>%
  mutate(
    cor_raca = rotulo_cor(V2010),
    horas_trabalhadas = VD4019,
    rendimento = VD4016
  ) %>%
  filter(!is.na(horas_trabalhadas))

boxplot_horas <- ggplot(dados_variaveis, aes(x = cor_raca, y = horas_trabalhadas, fill = cor_raca)) +
  geom_boxplot(alpha = 0.7, outlier.alpha = 0.2) +
  labs(
    title = "Horas trabalhadas na semana por cor/raça",
    x = "Cor/Raça",
    y = "Horas trabalhadas na semana",
    fill = "Cor/Raça"
  ) +
  theme_minimal() +
  theme(legend.position = "none")

ggsave(filename = file.path(output_dir, "boxplot_horas_cor.png"), plot = boxplot_horas, dpi = 300, width = 10, height = 6)

# c) Gráfico de dispersão do rendimento por cor/raça ----------------------
dados_scatter <- dados_variaveis %>%
  filter(!is.na(rendimento)) %>%
  sample_n(size = min(50000, n()))

scatter_rendimento <- ggplot(dados_scatter, aes(x = horas_trabalhadas, y = rendimento, color = cor_raca)) +
  geom_point(alpha = 0.3, size = 1) +
  scale_y_continuous(labels = label_number_si(prefix = "R$ ")) +
  labs(
    title = "Rendimento x Horas trabalhadas, por cor/raça",
    x = "Horas trabalhadas na semana",
    y = "Rendimento habitual (trabalho principal)",
    color = "Cor/Raça"
  ) +
  theme_minimal()

ggsave(filename = file.path(output_dir, "scatter_rendimento_cor.png"), plot = scatter_rendimento, dpi = 300, width = 10, height = 6)

# Também salvamos uma amostra resumida em CSV para conferência ------------
set.seed(123)

dados_amostra <- dados_variaveis %>%
  select(cor_raca, horas_trabalhadas, rendimento) %>%
  sample_n(size = min(10000, n()))

readr::write_csv(dados_amostra, file.path(output_dir, "amostra_graficos.csv"))

message("Resultados salvos em ", output_dir)
