# ============================================================================
# SUMATIVA 4 - MODELADO Y EVALUACION DE MODELOS
# Pipeline de modelado: regresion, clasificacion y agrupamiento
# Grupo 5 - Precios mayoristas frutas y hortalizas ODEPA 2025
# ============================================================================

# Asegurar que R encuentre la libreria personal del usuario
.libPaths(c("~/R/x86_64-pc-linux-gnu-library/4.5", .libPaths()))

library(dplyr)
library(readr)
library(tidyr)
library(ggplot2)
library(purrr)
library(stringr)
library(forcats)
library(tibble)
library(caret)
library(randomForest)
library(e1071)
library(nnet)
library(pROC)
library(Metrics)
library(cluster)

options(scipen = 999)
options(stringsAsFactors = FALSE)

dir.create("salidas/modelos/graficos", showWarnings = FALSE, recursive = TRUE)
dir.create("salidas/modelos/tablas",  showWarnings = FALSE, recursive = TRUE)

source("R/07_modelos_regresion.R")
source("R/08_modelos_clasificacion.R")
source("R/09_clustering.R")

cat("\n✅ Pipeline de modelado completo. Revisar carpeta 'salidas/modelos/'.\n")
