# Concordancia con las cifras del artículo.
#
# `datos/referencia/cifras_articulo.csv` tiene una fila por cada cifra del artículo: su clave, cómo aparece en el texto
# (`en_el_articulo`), cuántos decimales lleva al publicarse (`decimales`) y el valor con que se escribió (`valor`).
# `analisis/cifras.R` recalcula todas y las guarda en `salida/cifras.json`; aquí se comparan.
#
# Tolerancia: media unidad de la última cifra publicada (0,05 para "23,5 %"; 0,5 para "44 %" o "Bs 121"; 0,005 para
# "Bs 16,29"). Una cifra coincide si la diferencia con el valor de referencia no pasa de esa tolerancia y si, redondeada
# como en el texto, da lo mismo que el valor de referencia redondeado.

#' Lee las cifras de referencia.
leer_referencia <- function(archivo = "datos/referencia/cifras_articulo.csv") {
  x <- utils::read.csv(archivo, colClasses = "character", encoding = "UTF-8")
  x$decimales <- as.integer(x$decimales)
  x$valor <- as.numeric(x$valor)
  x
}

#' Lee las cifras recalculadas (`salida/cifras.json`) como data.frame de clave y valor.
leer_cifras <- function(archivo = "salida/cifras.json") {
  x <- jsonlite::fromJSON(archivo, simplifyVector = FALSE)$cifras
  data.frame(clave = names(x), valor = vapply(x, function(d) as.numeric(d$valor), numeric(1)), row.names = NULL)
}

#' Compara las cifras recalculadas con las de referencia.
#' @return Una fila por cifra de referencia: valor de referencia, valor recalculado, diferencia, tolerancia y si coincide.
concordancia <- function(cifras = leer_cifras(), ref = leer_referencia()) {
  x <- merge(ref, cifras, by = "clave", all.x = TRUE, suffixes = c("_referencia", "_r"), sort = FALSE)
  x <- x[match(ref$clave, x$clave), ]
  x$tolerancia <- 0.5 * 10^(-x$decimales)
  x$diferencia <- x$valor_r - x$valor_referencia
  x$coincide <- !is.na(x$valor_r) & abs(x$diferencia) <= x$tolerancia + 1e-9 &
    abs(round(x$valor_r, x$decimales) - round(x$valor_referencia, x$decimales)) < 1e-9
  rownames(x) <- NULL
  x[, c("clave", "descripcion", "unidad", "en_el_articulo", "valor_referencia", "valor_r", "diferencia", "tolerancia",
        "coincide")]
}
