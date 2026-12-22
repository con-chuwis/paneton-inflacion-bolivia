# Registro de cifras: cada `cifra(clave, valor, unidad, nota)` queda en salida/cifras.json con su valor sin redondear.
# La clave no cambia si cambia el número; el valor va en la unidad en que lo dice el artículo (si dice "23,5 %", 23.5).

.cifras <- new.env()
.cifras$datos <- list()

#' Registra una cifra y la devuelve.
cifra <- function(clave, valor, unidad = NULL, nota = NULL) {
  if (!is.character(clave) || length(clave) != 1L) stop("cifra(): la clave es un texto, p. ej. \"ipc.var.2025\".")
  if (!is.numeric(valor) || length(valor) != 1L || is.na(valor)) stop("cifra(", clave, "): el valor es un solo número.")
  .cifras$datos[[clave]] <- list(valor = valor, unidad = unidad, nota = nota)
  invisible(valor)
}

#' Escribe las cifras registradas, con el sha256 de los archivos de entrada.
guardar_cifras <- function(ruta, entradas = character()) {
  dir.create(dirname(ruta), recursive = TRUE, showWarnings = FALSE)
  x <- list(
    entradas = lapply(entradas, function(e) list(ruta = e, sha256 = digest::digest(file = e, algo = "sha256"))),
    cifras = .cifras$datos)
  writeLines(jsonlite::toJSON(x, auto_unbox = TRUE, digits = NA, pretty = TRUE, null = "null"), ruta, useBytes = TRUE)
  invisible(ruta)
}
