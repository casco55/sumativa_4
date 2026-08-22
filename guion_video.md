# Guion del video — Sumativa 4 (presentación grupal 10–15 min)

**Instrucciones:** duración total 12–13 minutos. Cada bloque corresponde a un integrante
(participación equitativa). Si el grupo tiene 4 integrantes, el bloque 5 se reparte entre el
integrante 1 y el 4. Los textos son guía; pueden decirlos con sus propias palabras.

---

## Bloque 1 — Introducción, objetivo y contexto del caso (≈ 2 min)

> "Hola, somos el grupo 5 y hoy presentamos la evaluación de nuestros modelos de minería de datos
> sobre el caso organizacional de precios mayoristas de frutas y hortalizas de ODEPA, año 2025.
>
> El aprendizaje esperado es examinar la calidad de los modelos supervisados y no supervisados
> mediante métricas estadísticas de evaluación. Para eso entrenamos modelos de los tres tipos:
> regresión, clasificación y agrupamiento.
>
> La pregunta de negocio que nos guía es: ¿podemos predecir el precio de una transacción, y su
> categoría de precio, a partir de variables que el productor conoce antes de vender — producto,
> región, subsector, mes y volumen — y segmentar las transacciones en perfiles homogéneos?
>
> Nuestro dataset tiene 113.511 registros y 18 variables, que ya habíamos depurado en la Sumativa 2
> con winsorización, imputación y transformación logarítmica del precio."

**Apoyo visual:** mostrar la Tabla 1 del informe (estructura) y las variables objetivo.

---

## Bloque 2 — Metodología y justificación de métricas (≈ 3 min)

> "Una decisión metodológica clave fue evitar la fuga de información: los precios mínimo y máximo
> tienen correlación mayor a 0,9 con el precio promedio, así que NO los usamos como predictores.
> Si lo hiciéramos, el modelo reportaría un R cuadrado de casi 0,99 de forma artificial.
>
> Para cada tipo de modelo elegimos al menos dos métricas y las justificamos:
>
> En regresión usamos RMSE, MAE y R cuadrado. El RMSE penaliza los errores grandes, que importan
> porque nuestro dataset tiene precios extremos. El MAE es robusto a outliers y de interpretación
> directa. El R cuadrado mide la varianza explicada.
>
> En clasificación usamos accuracy, F1 macro y AUC, además de la matriz de confusión. Como nuestras
> cuatro clases están balanceadas por cuartiles, el accuracy es confiable. El F1 macro equilibra
> precisión y recall, y el AUC mide la discriminación global independiente del umbral.
>
> En agrupamiento usamos inercia, silhouette y Davies-Bouldin: la inercia alimenta el método del
> codo, y la silhouette mide cohesión y separación para elegir el número óptimo de clusters.
>
> Aplicamos validación cruzada k-fold con k impar, 5 y 7, para evitar empates, y comparamos
> configuraciones: en Random Forest el parámetro mtry y en k-NN el número de vecinos."

**Apoyo visual:** mostrar la sección 4 del informe (justificación) y la tabla de modelos.

---

## Bloque 3 — Resultados: regresión y clasificación (≈ 3 min)

> "En regresión comparamos regresión lineal múltiple contra Random Forest. El Random Forest gana
> claramente: explica el 81,8% de la variación del log-precio, frente al 46,7% del modelo lineal,
> y reduce el RMSE de 1,02 a 0,60, es decir, un 41% menos de error. El precio se equivoca en promedio
> en 0,37 unidades de log-precio. El Volumen resultó la variable más importante, seguido del
> subsector y del producto, lo que tiene todo el sentido comercial.
>
> En clasificación comparamos regresión logística multinomial contra k-NN para predecir la categoría
> de precio en 4 niveles. El k-NN con 7 vecinos es el mejor: accuracy de 0,688, F1 macro de 0,688 y
> un AUC de 0,90, superando a la logística en todas las métricas. En la matriz de confusión se ve
> que los errores se concentran en categorías adyacentes, que son los errores menos costosos."

**Apoyo visual:** mostrar Figuras 1, 2 y 3 y las Tablas 1 y 2 del informe.

---

## Bloque 4 — Resultados: agrupamiento (≈ 2 min)

> "En agrupamiento aplicamos k-means y evaluamos k entre 2 y 8. El método del codo y la silhouette
> coinciden en que k igual a 3 es el óptimo, con una silhouette de 0,826 y un Davies-Bouldin de
> 0,379, lo que indica clusters compactos y bien separados.
>
> Los tres clusters tienen una lectura de negocio muy clara:
>
> El cluster 1 agrupa frutas de precio alto y poco volumen — productos premium o escasos.
>
> El cluster 2 reúne hortalizas de volumen masivo y precio unitario muy bajo — commodities a granel.
>
> El cluster 3 concentra el grueso de las transacciones, con precio y volumen intermedios.
>
> Esta segmentación permite estrategias diferenciadas de precios, logística y abastecimiento."

**Apoyo visual:** mostrar Figuras 4, 5 y 6 (codo, silhouette y boxplots por cluster).

---

## Bloque 5 — Matriz comparativa, interpretación y conclusiones (≈ 2–3 min)

> "Todo esto lo sintetizamos en una matriz comparativa que relaciona cada modelo con sus métricas,
> su objetivo analítico, su desempeño y el criterio de comparación. Destacamos tres hallazgos clave:
>
> Primero, para predecir el precio continuo el mejor modelo es el Random Forest, con R cuadrado de
> 0,818; la regresión lineal queda como alternativa interpretable y de bajo costo computacional.
>
> Segundo, para clasificar la categoría de precio el mejor es el k-NN con 7 vecinos, con AUC de 0,90.
>
> Tercero, la segmentación óptima tiene 3 clusters con perfiles comerciales diferenciados.
>
> Concluimos que la elección del modelo depende del objetivo: precisión predictiva o
> interpretabilidad y costo. Nuestra evidencia cuantitativa respalda el Random Forest y el k-NN como
> los modelos más adecuados para este problema. Gracias."

**Apoyo visual:** mostrar la Tabla 5 (matriz comparativa).

---

## Resumen de reparto equitativo

| Bloque | Contenido | Duración | Integrante |
|---|---|---|---|
| 1 | Introducción, objetivo, contexto | 2 min | Integrante A |
| 2 | Metodología y justificación de métricas | 3 min | Integrante B |
| 3 | Resultados regresión y clasificación | 3 min | Integrante C |
| 4 | Resultados agrupamiento | 2 min | Integrante D |
| 5 | Matriz, interpretación y conclusiones | 2–3 min | Integrante E (o repartir) |
