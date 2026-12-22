# Dólar paralelo mensual a partir de la serie de dolarbluebolivia.click (all.csv: cotización del USDT en bolivianos en el
# mercado P2P, cada pocos minutos desde el 21-07-2024).
#
# Método: punto medio entre compra y venta de cada registro; mediana de cada día; promedio de las medianas del mes.

#' @param archivo Ruta de all.csv (columnas datetime, blue_buy, blue_sell).
#' @return data.frame con mes, paralelo (Bs por dólar) y dias (días con registros).
paralelo_mensual <- function(archivo) {
  x <- utils::read.csv(archivo, colClasses = "character")
  compra <- suppressWarnings(as.numeric(x$blue_buy)); venta <- suppressWarnings(as.numeric(x$blue_sell))
  ok <- !is.na(compra) & !is.na(venta) & compra != 0 & venta != 0
  d <- data.frame(dia = substr(x$datetime[ok], 1, 10), medio = (compra[ok] + venta[ok]) / 2)
  dias <- stats::aggregate(medio ~ dia, d, stats::median)
  dias$mes <- substr(dias$dia, 1, 7)
  m <- stats::aggregate(medio ~ mes, dias, mean)
  n <- stats::aggregate(dia ~ mes, dias, length)
  data.frame(mes = m$mes, paralelo = m$medio, dias = n$dia[match(m$mes, n$mes)])
}
