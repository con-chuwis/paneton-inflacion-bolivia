# Lectura de los archivos Excel del INE tal como se publican.

MESES <- c("Enero", "Febrero", "Marzo", "Abril", "Mayo", "Junio", "Julio", "Agosto", "Septiembre", "Octubre",
           "Noviembre", "Diciembre")

# Celdas de una hoja con su tipo original (los números quedan como double, sin pasar por texto).
.celdas <- function(archivo, hoja) {
  readxl::read_excel(archivo, sheet = hoja, col_names = FALSE, col_types = "list", .name_repair = "minimal")
}
.texto <- function(col) vapply(col, function(v) if (is.null(v) || length(v) == 0 || is.na(v)) "" else trimws(gsub("\u00a0", "", as.character(v))), "")
.numero <- function(col) vapply(col, function(v) if (is.null(v) || length(v) == 0 || !is.numeric(v)) NA_real_ else as.numeric(v), 0)

#' Índice a nivel productos del IPC base 2016 (hoja "Bolivia"): una fila por mes y producto, y el índice general.
#' @return Lista con `productos` (mes, codigo, producto, indice) y `general` (mes, indice).
leer_ipc_productos <- function(archivo) {
  x <- .celdas(archivo, "Bolivia")
  fila_codigo <- which(.texto(x[[1]]) == "CÓDIGO")[1]
  anios <- .texto(unlist(lapply(x[fila_codigo, -(1:2)], `[`, 1), recursive = FALSE))
  meses <- .texto(unlist(lapply(x[fila_codigo + 1, -(1:2)], `[`, 1), recursive = FALSE))
  anio <- NA_character_; mes <- character(length(meses))
  for (j in seq_along(meses)) {
    if (nzchar(anios[j])) anio <- sub("\\.0$", "", anios[j])
    mes[j] <- if (meses[j] %in% MESES) sprintf("%s-%02d", anio, match(meses[j], MESES)) else NA_character_
  }
  cod <- .texto(x[[1]]); nom <- .texto(x[[2]])
  valores <- function(i) .numero(unlist(x[i, -(1:2)], recursive = FALSE))
  i_gen <- which(nom == "ÍNDICE GENERAL")[1]
  general <- data.frame(mes = mes, indice = valores(i_gen))
  general <- general[!is.na(general$mes) & !is.na(general$indice), ]
  filas <- which(grepl("^[0-9]{8}$", cod))
  productos <- do.call(rbind, lapply(filas, function(i) data.frame(mes = mes, codigo = cod[i], producto = nom[i], indice = valores(i))))
  productos <- productos[!is.na(productos$mes) & !is.na(productos$indice), ]
  rownames(general) <- rownames(productos) <- NULL
  list(productos = productos, general = general)
}

#' Ponderaciones a nivel productos del IPC base 2016 (en %, suman 100).
leer_ponderaciones <- function(archivo) {
  x <- .celdas(archivo, "Bolivia")
  cod <- .texto(x[[1]])
  i <- which(grepl("^[0-9]{8}$", cod))
  data.frame(codigo = cod[i], producto = .texto(x[[2]])[i], ponderacion = .numero(x[[3]])[i])
}

#' Serie histórica empalmada del IPC (hoja "CUADRO Nº 1.1 ÍNDICE MENSUAL"), base 2016 = 100, desde 1937.
leer_ipc_empalmado <- function(archivo) {
  x <- .celdas(archivo, "CUADRO Nº 1.1 ÍNDICE MENSUAL")
  primera <- .texto(x[[1]])
  fila_anios <- which(primera == "MES")[1]
  anios <- .numero(unlist(x[fila_anios, -1], recursive = FALSE))
  filas <- which(primera %in% MESES)
  d <- do.call(rbind, lapply(filas, function(i) data.frame(anio = anios, mes = match(primera[i], MESES),
                                                         ipc = .numero(unlist(x[i, -1], recursive = FALSE)))))
  d <- d[!is.na(d$anio) & !is.na(d$ipc), ]
  d <- d[order(d$anio, d$mes), ]
  data.frame(mes = sprintf("%d-%02d", as.integer(d$anio), d$mes), indice = d$ipc)
}

#' Variación porcentual frente a `k` meses antes (la serie tiene que ser mensual y sin huecos).
variacion <- function(x, k = 1) c(rep(NA_real_, k), 100 * (x[-seq_len(k)] / x[seq_len(length(x) - k)] - 1))
