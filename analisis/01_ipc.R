# 01. IPC del INE: índice a nivel productos (base 2016, desde enero de 2018), ponderaciones y serie histórica empalmada.
#
# Entradas (datos/crudo/ine/):
#   Nal-2026_11_3_IPC_Producto.xlsx                  índice mensual de los 397 productos y el índice general
#   Nal-2026_11_4_Ponderaciones.xlsx                 ponderación de cada producto (Encuesta de Presupuestos Familiares)
#   ine_ipc_serie_historica_empalmada_2026_08.xlsx   índice general mensual desde 1937, empalmado a base 2016
# Salidas (datos/procesado/):
#   ipc_seleccion.csv            mes, índice general, panetón, pan corriente y siete ingredientes del panetón
#   ipc_noviembre_productos.csv  cada producto: ponderación e índice de noviembre de cada año (2018 a 2026)
#   ipc_general_mensual.csv      índice general mensual desde 1937 (empalmado hasta 2017, base 2016 desde 2018),
#                                con su variación mensual y a 12 meses
#
# Comprueba que el promedio de los productos, pesado por su ponderación, reproduce el índice general del INE, y que la
# serie empalmada coincide con el índice general base 2016 en los meses que comparten.

source("R/ine.R", encoding = "UTF-8")
CRUDO <- "datos/crudo/ine"
dir.create("datos/procesado", showWarnings = FALSE, recursive = TRUE)

ipc <- leer_ipc_productos(file.path(CRUDO, "Nal-2026_11_3_IPC_Producto.xlsx"))
pond <- leer_ponderaciones(file.path(CRUDO, "Nal-2026_11_4_Ponderaciones.xlsx"))
stopifnot(nrow(pond) == 397, abs(sum(pond$ponderacion) - 100) < 1e-6)
stopifnot(setequal(unique(ipc$productos$codigo), pond$codigo))

# El IPC es un índice de Laspeyres: el general es el promedio de los productos pesado por su ponderación.
p <- merge(ipc$productos, pond[, c("codigo", "ponderacion")], by = "codigo")
lasp <- sapply(split(p, p$mes), function(d) sum(d$ponderacion * d$indice) / sum(d$ponderacion))
dif <- max(abs(lasp[ipc$general$mes] - ipc$general$indice))
message(sprintf("  Promedio pesado de los productos frente al índice general del INE: diferencia máxima %.5f", dif))
stopifnot(dif < 0.01)

# Panetón, pan corriente y los siete ingredientes del panetón que tienen precio en el IPC.
SELECCION <- c(paneton = "01110201", pan_corriente = "01110101", harina_trigo = "01110401", azucar = "01180101",
               huevos = "01140401", mantequilla_margarina = "01150201", chocolates = "01180401",
               leche_polvo = "01140103", aceite = "01150101")
sel <- data.frame(mes = ipc$general$mes, ipc_general = ipc$general$indice)
for (n in names(SELECCION)) {
  d <- ipc$productos[ipc$productos$codigo == SELECCION[[n]], ]
  sel[[n]] <- d$indice[match(sel$mes, d$mes)]
}
utils::write.csv(sel, "datos/procesado/ipc_seleccion.csv", row.names = FALSE, fileEncoding = "UTF-8")

nov <- ipc$productos[endsWith(ipc$productos$mes, "-11"), ]
ancho <- stats::reshape(nov[, c("codigo", "mes", "indice")], idvar = "codigo", timevar = "mes", direction = "wide")
names(ancho) <- sub("^indice\\.", "nov_", sub("-11$", "", names(ancho)))
ancho <- merge(pond, ancho, by = "codigo", all.x = TRUE)
ancho <- ancho[order(ancho$codigo), ]
utils::write.csv(ancho, "datos/procesado/ipc_noviembre_productos.csv", row.names = FALSE, fileEncoding = "UTF-8")

# Serie larga: empalmada hasta diciembre de 2017 y base 2016 desde enero de 2018 (coinciden donde se solapan).
emp <- leer_ipc_empalmado(file.path(CRUDO, "ine_ipc_serie_historica_empalmada_2026_08.xlsx"))
comun <- intersect(emp$mes, ipc$general$mes)
dif_emp <- max(abs(emp$indice[match(comun, emp$mes)] - ipc$general$indice[match(comun, ipc$general$mes)]))
message(sprintf("  Serie empalmada frente al índice base 2016 (%s a %s): diferencia máxima %.2g", comun[1], tail(comun, 1), dif_emp))
stopifnot(length(comun) >= 100, dif_emp < 0.001)
larga <- rbind(emp[emp$mes < "2018-01", ], ipc$general)
# Sin huecos ni meses repetidos: la variación a 12 meses compara cada mes con el de 12 filas antes.
stopifnot(identical(larga$mes, format(seq(as.Date(paste0(larga$mes[1], "-01")), by = "month", length.out = nrow(larga)), "%Y-%m")))
larga$var_mensual <- variacion(larga$indice, 1)
larga$var_12m <- variacion(larga$indice, 12)
utils::write.csv(larga, "datos/procesado/ipc_general_mensual.csv", row.names = FALSE, fileEncoding = "UTF-8")
message("  ", nrow(sel), " meses (", sel$mes[1], " a ", tail(sel$mes, 1), "); serie larga desde ", larga$mes[1])
