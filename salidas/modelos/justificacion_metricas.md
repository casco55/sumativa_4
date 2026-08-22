# Justificación técnica de métricas — Sumativa 4 (insumo para el informe)

## 1. Regresión (target: log_precio — continua)
Objetivo analítico: predecir el precio promedio ponderado (en escala logarítmica) de frutas y
hortalizas a partir de variables estructurales (producto, región, subsector, mes, volumen).

- **RMSE (raíz del error cuadrático medio):** penaliza de forma cuadrática los errores, por lo que
  castiga con más fuerza las desviaciones grandes. Es pertinente porque el dataset presenta
  transacciones con precios extremos (cola pesada, CV > 200% documentado en la Sumativa 2), y nos
  interesa detectar si el modelo "se escapa" en esos casos. Al estar el target en log, el RMSE se
  interpreta en la misma escala logarítmica (dato citado por la profesora: "RMSE 2.43 → el modelo
  se equivoca en 2.43 unidades del target").
- **MAE (error absoluto medio):** no eleva al cuadrado, por lo que es más robusto a outliers y su
  interpretación es directa (unidades promedio de error). Complementa al RMSE: si RMSE >> MAE hay
  evidencia de errores grandes concentrados en pocas observaciones.
- **R² y R² ajustado:** miden la proporción de varianza explicada por el modelo. El R² ajustado
  penaliza el número de predictores, lo que es clave aquí porque el modelo incluye dummies de
  Producto (81 niveles); evita que se sobrevalore el ajuste por añadir variables irrelevantes.

## 2. Clasificación (target: precio_cat — 4 clases)
Objetivo analítico: clasificar una transacción en su categoría de precio (Bajo, Medio-Bajo,
Medio-Alto, Alto). Clases balanceadas (~25% c/u por construcción por cuartiles).

- **Accuracy:** proporción de aciertos global. Pertinente porque las 4 clases están balanceadas
  (no hay riesgo de "accuracy engañosa" por desbalance, riesgo que la profesora señaló para datos
  desbalanceados). Se usa como punto de partida, no como métrica única.
- **Matriz de confusión:** visión detallada de aciertos/errores por clase; permite identificar si
  el modelo confunde categorías de precio adyacentes (Bajo↔Medio-Bajo), error menos costoso que
  confundir Bajo↔Alto.
- **Precisión, Recall (sensibilidad) y F1 (macro):** la precisión mide cuántas predicciones
  positivas fueron correctas; el recall cuántos casos reales de cada clase se detectaron. El F1
  macro (promedio entre clases) es robusto a desbalance residual entre las 4 categorías y resume
  el trade-off precisión/recall en un solo número.
- **AUC (multiclase, método Hand-Till):** mide la capacidad de discriminación global del modelo
  independiente del umbral de decisión; útil para comparar modelos en términos de "qué tan bien
  separa las 4 categorías".

## 3. Agrupamiento (k-means)
Objetivo analítico: descubrir perfiles o segmentos de transacciones (comportamiento homogéneo)
sin etiquetas previas, a partir de variables numéricas escaladas (Volumen, precios, log_precio).

- **Inercia (WCSS):** suma de distancias al cuadrado al centroide; mide compacidad intra-cluster.
  Es la base del método del codo para elegir k (punto donde la ganancia marginal de añadir un
  cluster deja de ser relevante).
- **Silhouette:** combina cohesión y separación en un índice entre -1 y 1; valores altos indican
  clusters compactos y bien separados. Se usa para seleccionar k (k con mayor silhouette
  promedio).
- **Davies-Bouldin:** ratio entre dispersión intra-cluster y distancia entre centroides; menor
  valor indica mejor agrupamiento. Complementa silhouette con una medida relativa entre clusters.

## Criterios de comparación (para la matriz)
- **Mejor / segundo / peor desempeño** en cada métrica por tipo de modelo.
- **Tiempo de entrenamiento** (métrica de negocio: costo computacional de llevar el modelo a
  producción).
- **Interpretabilidad** (regresión lineal y logística son interpretables por coeficientes; RF y
  k-NN son caja negra).

## Supuestos y condiciones
- Muestra estratificada al 30% por Subsector (y por clase en clasificación) para tiempos
  razonables manteniendo representatividad; set.seed(42) para reproducibilidad.
- División train/test 80/20 con createDataPartition (estratificada).
- Validación cruzada k-fold con k impar (5 y 7) para evitar empates en la comparación.
- Exclusión de Precio mínimo/máximo como predictores (fuga de información: correlación >0,9 con
  el target documentada en la Sumativa 2). Solo se usan en clustering (descriptivo).
