# ============================================================================
# PASO 9 - AGRUPAMIENTO (CLUSTERING)
# k-means sobre variables numericas escaladas.
# Metricas: inercia (WCSS), metodo del codo, silhouette, Davies-Bouldin.
# Interpretacion: boxplots de variables vs cluster.
# ============================================================================

cat("\n")
cat(strrep("=", 70), "\n")
cat("PASO 9 - AGRUPAMIENTO (k-means)\n")
cat(strrep("=", 70), "\n\n")

df <- read_csv("salidas/dataset_limpio.csv", show_col_types = FALSE)

# Variables numericas del dominio (aqui SI se usan los precios: analisis descriptivo)
vars_num <- c("Volumen", "Precio minimo", "Precio maximo", "log_precio")

df_clu <- df %>%
  select(all_of(vars_num), Subsector, precio_cat) %>%
  drop_na()

# Muestra para k-means (el dataset completo tambien es viable; usamos 30% por consistencia)
set.seed(42)
df_clu <- df_clu %>% slice_sample(n = 30000)

mat <- df_clu %>% select(all_of(vars_num)) %>% as.matrix()
mat_scaled <- scale(mat)

# ---- Elegir k: metodo del codo (inercia) + silhouette -----------------------
cat("--- Metodo del codo y silhouette para elegir k ---\n")

set.seed(42)
ks <- 2:8
inercias <- sapply(ks, function(k) {
  kmeans(mat_scaled, centers = k, nstart = 10, iter.max = 50)$tot.withinss
})
names(inercias) <- ks

# Silhouette sobre submuestra (2000 puntos) para no saturar memoria
set.seed(42)
sub_idx <- sample(nrow(mat_scaled), 2000)
d_sub <- dist(mat_scaled[sub_idx, ])
sils <- sapply(ks, function(k) {
  km <- kmeans(mat_scaled, centers = k, nstart = 10, iter.max = 50)
  sil <- silhouette(km$cluster[sub_idx], d_sub)
  mean(sil[, "sil_width"])
})
names(sils) <- ks

tabla_k <- tibble(k = ks, inercia = inercias, silhouette = sils)
write_csv(tabla_k, "salidas/modelos/tablas/09_eleccion_k.csv")
print(tabla_k)

# Grafico del codo
png("salidas/modelos/graficos/09_codo.png", width = 1000, height = 700, res = 130)
plot(ks, inercias, type = "b", pch = 19, col = "steelblue",
     xlab = "Numero de clusters (k)", ylab = "Inercia (WCSS)",
     main = "Metodo del codo - k-means")
abline(v = which.min(diff(diff(inercias))) + 2, lty = 2, col = "red")
dev.off()

# Grafico silhouette
png("salidas/modelos/graficos/09_silhouette_k.png", width = 1000, height = 700, res = 130)
plot(ks, sils, type = "b", pch = 19, col = "darkgreen",
     xlab = "Numero de clusters (k)", ylab = "Silhouette promedio",
     main = "Silhouette segun k")
dev.off()

# k optimo: mayor silhouette (empate -> menor k)
k_opt <- ks[which.max(sils)]
cat("\nk optimo seleccionado (max silhouette):", k_opt, "\n")

# ---- Modelo final k-means ----------------------------------------------------
set.seed(42)
km_final <- kmeans(mat_scaled, centers = k_opt, nstart = 25, iter.max = 100)
df_clu$cluster <- as.factor(km_final$cluster)

# Davies-Bouldin manual
davies_bouldin <- function(data, km) {
  centers <- km$centers
  S <- sapply(seq_len(nrow(centers)), function(i) {
    idx <- which(km$cluster == i)
    if (length(idx) == 0) return(0)
    mean(sqrt(rowSums((data[idx, , drop = FALSE] -
                         matrix(centers[i, ], nrow = length(idx), ncol = ncol(centers),
                                byrow = TRUE))^2)))
  })
  D <- as.matrix(dist(centers))
  n <- nrow(centers)
  if (n < 2) return(NA)
  db <- 0
  for (i in seq_len(n)) {
    ratios <- sapply(setdiff(seq_len(n), i), function(j) (S[i] + S[j]) / D[i, j])
    db <- db + max(ratios)
  }
  db / n
}
db_index <- davies_bouldin(mat_scaled, km_final)

resumen_clu <- tibble(
  k = k_opt,
  inercia = km_final$tot.withinss,
  silhouette = sils[as.character(k_opt)],
  davies_bouldin = db_index
)
write_csv(resumen_clu, "salidas/modelos/tablas/09_metricas_clustering.csv")
cat("\n--- Metricas de agrupamiento (k optimo) ---\n")
print(resumen_clu)

# Tamano de clusters
cat("\nTamano de clusters:\n")
print(table(df_clu$cluster))

# ---- Interpretacion: boxplots de variables vs cluster ------------------------
df_long <- df_clu %>%
  select(cluster, all_of(vars_num)) %>%
  pivot_longer(-cluster, names_to = "variable", values_to = "valor")

png("salidas/modelos/graficos/09_boxplots_cluster.png", width = 1200, height = 800, res = 130)
print(
  ggplot(df_long, aes(x = cluster, y = valor, fill = cluster)) +
    geom_boxplot(outlier.alpha = 0.05) +
    facet_wrap(~ variable, scales = "free") +
    labs(title = paste0("Perfil de variables por cluster (k = ", k_opt, ")"),
         x = "Cluster", y = "Valor") +
    theme_minimal() + theme(legend.position = "none")
)
dev.off()

# Medias por cluster (insight de negocio)
medias_clu <- df_clu %>%
  group_by(cluster) %>%
  summarise(across(all_of(vars_num), mean), n = n()) %>%
  arrange(desc(log_precio))
write_csv(medias_clu, "salidas/modelos/tablas/09_medias_por_cluster.csv")
cat("\n--- Medias por cluster ---\n")
print(medias_clu)

# Tabla cruzada cluster vs subsector y precio_cat (perfil)
write_csv(df_clu %>% count(cluster, Subsector) %>%
            pivot_wider(names_from = Subsector, values_from = n, values_fill = 0),
          "salidas/modelos/tablas/09_cluster_x_subsector.csv")
write_csv(df_clu %>% count(cluster, precio_cat) %>%
            pivot_wider(names_from = precio_cat, values_from = n, values_fill = 0),
          "salidas/modelos/tablas/09_cluster_x_preciocat.csv")

cat("\n✅ Paso 9 completado: k-means con k optimo, metricas e interpretacion\n")
