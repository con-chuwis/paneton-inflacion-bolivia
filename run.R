#!/usr/bin/env Rscript
# Punto de entrada: verifica los archivos originales del INE, corre los pasos del análisis en orden y compara cada cifra
# recalculada con la del artículo. Corre sin red, con los datos incluidos en el repositorio.
#
#   Rscript run.R
#
# El paso 02 usa el promedio mensual del dólar paralelo incluido en datos/derivados/. Si antes se baja la serie de origen
# con `Rscript captura/dolar_paralelo.R`, además la recalcula y la compara.

raiz <- local({
  f <- sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE))
  if (length(f)) dirname(normalizePath(f)) else getwd()
})
setwd(raiz)
for (f in list.files("R", pattern = "\\.R$", full.names = TRUE)) source(f, encoding = "UTF-8")

message("Verificando el sha256 de los archivos originales...")
v <- verificar_manifiesto("datos/crudo")
if (!all(v$ok)) {
  print(v[!v$ok, c("archivo", "sha256", "sha256_actual")])
  stop("Hay archivos que no cuadran con su sha256 en datos/crudo/fuentes.csv")
}
message("  ", nrow(v), " archivos, todos con su sha256.")

correr <- function(script) {
  message("\n== ", script, " ==")
  st <- system2(file.path(R.home("bin"), "Rscript"), script)
  if (st != 0) stop(script, " falló (estado ", st, ")")
}
correr("analisis/01_ipc.R")
correr("analisis/02_dolar.R")
correr("analisis/cifras.R")

message("\n== Concordancia con el artículo ==")
cc <- concordancia()
dir.create("salida", showWarnings = FALSE)
utils::write.csv(cc, "salida/concordancia.csv", row.names = FALSE, na = "", fileEncoding = "UTF-8")
message(sum(cc$coincide), " de ", nrow(cc), " cifras coinciden.")
if (!all(cc$coincide)) {
  print(cc[!cc$coincide, c("clave", "en_el_articulo", "valor_referencia", "valor_r", "diferencia")], row.names = FALSE)
  stop("Hay cifras que no concuerdan con las del artículo.")
}
message("Listo.")
