# ============================================================================
# PASO 7 - MODELOS DE REGRESION
# Target: log_precio (continua). Features estructurales (sin fuga de info).
# Modelos: Regresion Lineal Multiple (LM) vs Random Forest (RF)
# ============================================================================

cat("\n")
cat(strrep("=", 70), "\n")
cat("PASO 7 - MODELOS DE REGRESION (target: log_precio)\n")
cat(strrep("=", 70), "\n\n")

# ---- Carga y preparacion ---------------------------------------------------
df <- read_csv("salidas/dataset_limpio.csv", show_col_types = FALSE)

# Features estructurales (excluye Precio minimo/maximo por multicolinealidad >0.9)
# Justificacion: precio promedio ponderado NO debe predecirse desde otros precios
# (fuga de informacion). Un productor conoce producto, region, subsector, mes y volumen.
features_reg <- c("Volumen", "mes", "Subsector", "Producto", "Region")

df_reg <- df %>%
  select(log_precio, all_of(features_reg)) %>%
  mutate(Producto = fct_lump_n(factor(Producto), n = 15, other_level = "Otros")) %>%
  drop_na()

# Muestra estratificada (30%) para tiempos razonables y comparacion justa
set.seed(42)
df_reg <- df_reg %>%
  group_by(Subsector) %>%
  slice_sample(prop = 0.30) %>%
  ungroup()

cat("Observaciones (muestra estratificada 30%):", nrow(df_reg), "\n")
cat("Features:", paste(features_reg, collapse = ", "), "\n\n")

# ---- Division train/test (80/20) ------------------------------------------
set.seed(42)
idx <- createDataPartition(df_reg$log_precio, p = 0.8, list = FALSE)
train <- df_reg[idx, ]
test  <- df_reg[-idx, ]
cat("Train:", nrow(train), "| Test:", nrow(test), "\n\n")

# Controles de validacion cruzada (k impar, comparamos 5 vs 7)
ctrl5 <- trainControl(method = "cv", number = 5)
ctrl7 <- trainControl(method = "cv", number = 7)

# ---- Modelo 1: Regresion Lineal Multiple -----------------------------------
cat("--- Modelo 1: Regresion Lineal Multiple ---\n")

t_lm5 <- system.time(m_lm5 <- train(
  log_precio ~ ., data = train, method = "lm", trControl = ctrl5))
t_lm7 <- system.time(m_lm7 <- train(
  log_precio ~ ., data = train, method = "lm", trControl = ctrl7))

# Metricas sobre test (modelo con CV 5-fold)
pred_lm <- predict(m_lm5, newdata = test)
met_lm <- tibble(
  modelo = "Regresion Lineal Multiple",
  config  = c("CV 5-fold", "CV 7-fold"),
  RMSE    = c(Metrics::rmse(test$log_precio, predict(m_lm5, test)),
              Metrics::rmse(test$log_precio, predict(m_lm7, test))),
  MAE     = c(Metrics::mae(test$log_precio, predict(m_lm5, test)),
              Metrics::mae(test$log_precio, predict(m_lm7, test))),
  R2      = c(cor(test$log_precio, predict(m_lm5, test))^2,
              cor(test$log_precio, predict(m_lm7, test))^2),
  R2_adj  = c(summary(lm(log_precio ~ ., data = train))$adj.r.squared, NA),
  tiempo_s = c(t_lm5["elapsed"], t_lm7["elapsed"])
)
print(met_lm)

# Coeficientes significativos (p-valor) para interpretacion
sum_lm <- summary(lm(log_precio ~ ., data = train))
write_csv(as.data.frame(sum_lm$coefficients) %>% rownames_to_column("variable"),
          "salidas/modelos/tablas/07_coeficientes_lm.csv")

# Grafico: predicho vs observado
png("salidas/modelos/graficos/07_regresion_pred_vs_obs.png", width = 1100, height = 700, res = 130)
plot(test$log_precio, pred_lm, pch = 16, cex = 0.3, col = rgb(0,0,0,0.25),
     xlab = "log_precio observado", ylab = "log_precio predicho",
     main = "Regresion Lineal: predicho vs observado")
abline(0, 1, col = "red", lwd = 2)
dev.off()

# ---- Modelo 2: Random Forest ------------------------------------------------
cat("\n--- Modelo 2: Random Forest ---\n")

# 2 configuraciones: mtry = 5 (arboles mas diversos) vs mtry = 20 (mas predictores por split)
# Ambas con CV 5-fold. ntree = 150.
grid_rf <- expand.grid(mtry = c(5, 20))

t_rf <- system.time(m_rf <- train(
  log_precio ~ ., data = train, method = "rf",
  trControl = ctrl5, tuneGrid = grid_rf, ntree = 150))

pred_rf <- predict(m_rf, newdata = test)
met_rf <- tibble(
  modelo = "Random Forest",
  config  = c("CV 5-fold, mtry=5", "CV 5-fold, mtry=20"),
  RMSE    = c(NA, NA),
  MAE     = c(NA, NA),
  R2      = c(NA, NA),
  R2_adj  = c(NA, NA),
  tiempo_s = c(NA, NA)
)
# Metrica global del RF (mejor tune) sobre test
met_rf$RMSE[1] <- Metrics::rmse(test$log_precio, pred_rf)
met_rf$MAE[1]  <- Metrics::mae(test$log_precio, pred_rf)
met_rf$R2[1]   <- cor(test$log_precio, pred_rf)^2
met_rf$tiempo_s[1] <- t_rf["elapsed"]
# Metricas por configuracion desde el resampling de caret
cv_rf <- m_rf$results %>% select(mtry, RMSE, MAE, Rsquared) %>% arrange(mtry)
cat("CV Random Forest por configuracion (mtry):\n")
print(cv_rf)

# Importancia de variables
imp_rf <- varImp(m_rf)$importance %>%
  as.data.frame() %>% rownames_to_column("variable") %>% arrange(desc(Overall))
write_csv(imp_rf, "salidas/modelos/tablas/07_importancia_rf.csv")

png("salidas/modelos/graficos/07_importancia_rf.png", width = 1100, height = 800, res = 130)
print(ggplot(head(imp_rf, 15), aes(x = reorder(variable, Overall), y = Overall)) +
  geom_col(fill = "steelblue") + coord_flip() +
  labs(title = "Random Forest - Importancia de variables (top 15)",
       x = "Variable", y = "Importancia") + theme_minimal())
dev.off()

# ---- Consolidado regresion ---------------------------------------------------
tabla_reg <- bind_rows(met_lm, met_rf)
write_csv(tabla_reg, "salidas/modelos/tablas/07_metricas_regresion.csv")
cat("\n--- Tabla consolidada de regresion ---\n")
print(tabla_reg)

cat("\n✅ Paso 7 completado: regresion (LM vs RF) con CV 5 y 7 fold\n")
