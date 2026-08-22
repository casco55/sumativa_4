# ============================================================================
# PASO 8 - MODELOS DE CLASIFICACION
# Target: precio_cat (4 clases: Bajo, Medio-Bajo, Medio-Alto, Alto)
# Modelos: Regresion Logistica Multinomial vs k-NN
# ============================================================================

cat("\n")
cat(strrep("=", 70), "\n")
cat("PASO 8 - MODELOS DE CLASIFICACION (target: precio_cat)\n")
cat(strrep("=", 70), "\n\n")

df <- read_csv("salidas/dataset_limpio.csv", show_col_types = FALSE)

features_clf <- c("Volumen", "mes", "Subsector", "Producto", "Region")

df_clf <- df %>%
  select(precio_cat, all_of(features_clf)) %>%
  mutate(precio_cat = factor(precio_cat,
         levels = c("Bajo", "Medio-Bajo", "Medio-Alto", "Alto")),
         Producto = fct_lump_n(factor(Producto), n = 15, other_level = "Otros")) %>%
  drop_na()

# Niveles validos para caret (sin guion -> punto)
levels(df_clf$precio_cat) <- make.names(levels(df_clf$precio_cat))

# Muestra estratificada por clase (balanceada, ~30%)
set.seed(42)
df_clf <- df_clf %>%
  group_by(precio_cat) %>%
  slice_sample(prop = 0.30) %>%
  ungroup()

cat("Distribucion de clases (muestra):\n")
print(table(df_clf$precio_cat))
cat("\n")

# Division 80/20 estratificada
set.seed(42)
idx <- createDataPartition(df_clf$precio_cat, p = 0.8, list = FALSE)
train <- df_clf[idx, ]
test  <- df_clf[-idx, ]

ctrl5 <- trainControl(method = "cv", number = 5, classProbs = TRUE)
ctrl7 <- trainControl(method = "cv", number = 7, classProbs = TRUE)

# Funcion helper: macro F1 a partir de matriz de confusion
macro_f1 <- function(cm) {
  # cm: confusionMatrix de caret; extrae sensibilidad/recall y precision por clase
  rec <- cm$byClass[, "Recall"]
  pre <- cm$byClass[, "Precision"]
  rec[is.nan(rec)] <- 0; pre[is.nan(pre)] <- 0
  f1 <- 2 * pre * rec / (pre + rec)
  f1[is.nan(f1)] <- 0
  mean(f1)
}

eval_clf <- function(model, test, label) {
  pred <- predict(model, newdata = test)
  cm <- confusionMatrix(pred, test$precio_cat)
  acc <- cm$overall["Accuracy"]
  mf1 <- macro_f1(cm)
  # AUC multiclase (one-vs-one, metodo Hand-Till)
  prob <- predict(model, newdata = test, type = "prob")
  auc <- tryCatch(
    as.numeric(multiclass.roc(test$precio_cat, prob)$auc),
    error = function(e) NA)
  tibble(modelo = label, Accuracy = acc, Macro_F1 = mf1, AUC = auc)
}

# ---- Modelo 3: Regresion Logistica Multinomial ------------------------------
cat("--- Modelo 3: Regresion Logistica Multinomial ---\n")

t_ml5 <- system.time(m_ml5 <- train(
  precio_cat ~ ., data = train, method = "multinom",
  trControl = ctrl5, trace = FALSE, MaxNWts = 5000))
t_ml7 <- system.time(m_ml7 <- train(
  precio_cat ~ ., data = train, method = "multinom",
  trControl = ctrl7, trace = FALSE, MaxNWts = 5000))

ev_ml5 <- eval_clf(m_ml5, test, "Reg. Logistica Multinomial") %>% mutate(config = "CV 5-fold",  tiempo_s = t_ml5["elapsed"])
ev_ml7 <- eval_clf(m_ml7, test, "Reg. Logistica Multinomial") %>% mutate(config = "CV 7-fold",  tiempo_s = t_ml7["elapsed"])

# Matriz de confusion del mejor
cm_ml <- confusionMatrix(predict(m_ml5, test), test$precio_cat)
write_csv(as.data.frame(cm_ml$table) %>% pivot_wider(names_from = Reference, values_from = Freq),
          "salidas/modelos/tablas/08_matriz_confusion_logistica.csv")

# ---- Modelo 4: k-NN ----------------------------------------------------------
cat("\n--- Modelo 4: k-NN ---\n")

# 2 configuraciones: k=3 vecinos vs k=7 vecinos (ademas de 5 vs 7 folds)
t_knn3 <- system.time(m_knn3 <- train(
  precio_cat ~ ., data = train, method = "knn",
  trControl = ctrl5, tuneGrid = data.frame(k = 3),
  preProcess = c("center", "scale")))
t_knn7 <- system.time(m_knn7 <- train(
  precio_cat ~ ., data = train, method = "knn",
  trControl = ctrl7, tuneGrid = data.frame(k = 7),
  preProcess = c("center", "scale")))

ev_knn3 <- eval_clf(m_knn3, test, "k-NN (k=3)") %>% mutate(config = "CV 5-fold", tiempo_s = t_knn3["elapsed"])
ev_knn7 <- eval_clf(m_knn7, test, "k-NN (k=7)") %>% mutate(config = "CV 7-fold", tiempo_s = t_knn7["elapsed"])

cm_knn <- confusionMatrix(predict(m_knn3, test), test$precio_cat)
write_csv(as.data.frame(cm_knn$table) %>% pivot_wider(names_from = Reference, values_from = Freq),
          "salidas/modelos/tablas/08_matriz_confusion_knn.csv")

# ---- Consolidado clasificacion ----------------------------------------------
tabla_clf <- bind_rows(ev_ml5, ev_ml7, ev_knn3, ev_knn7)
write_csv(tabla_clf, "salidas/modelos/tablas/08_metricas_clasificacion.csv")
cat("\n--- Tabla consolidada de clasificacion ---\n")
print(tabla_clf)

# Matriz de confusion grafica (logistica)
png("salidas/modelos/graficos/08_matriz_confusion_logistica.png", width = 900, height = 750, res = 130)
print(
  as.data.frame(cm_ml$table) %>%
    ggplot(aes(x = Reference, y = Prediction, fill = Freq)) +
    geom_tile(color = "white") +
    geom_text(aes(label = Freq), color = "white", size = 5) +
    scale_fill_gradient(low = "steelblue", high = "darkblue") +
    labs(title = "Matriz de confusion - Regresion Logistica",
         x = "Clase real", y = "Clase predicha") + theme_minimal()
)
dev.off()

cat("\n✅ Paso 8 completado: clasificacion (Logistica vs k-NN) con CV 5 y 7 fold\n")
