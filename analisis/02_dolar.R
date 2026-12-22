# 02. Dólar paralelo mensual.
#
# La serie de origen (all.csv de dolarbluebolivia.click) no viene en el repositorio: sus términos de uso no permiten
# copiarla. Viene su promedio mensual, calculado con R/dolar.R: datos/derivados/dolar_paralelo_mensual.csv.
#
# Si se baja la serie con `Rscript captura/dolar_paralelo.R` (queda en datos/crudo/dolarbluebolivia/all.csv), este paso
# recalcula el promedio de cada mes y lo compara con el incluido. La serie se actualiza cada día: los meses cerrados
# deberían dar lo mismo, salvo que la fuente corrija registros viejos.

source("R/dolar.R", encoding = "UTF-8")
incluido <- utils::read.csv("datos/derivados/dolar_paralelo_mensual.csv", colClasses = c(mes = "character"))
crudo <- "datos/crudo/dolarbluebolivia/all.csv"

if (!file.exists(crudo)) {
  message("  Sin datos/crudo/dolarbluebolivia/all.csv: se usa el promedio mensual incluido (",
          incluido$mes[1], " a ", tail(incluido$mes, 1), ").")
} else {
  nuevo <- paralelo_mensual(crudo)
  z <- merge(incluido, nuevo, by = "mes", suffixes = c("_incluido", "_recalculado"))
  z$diferencia <- z$paralelo_recalculado - z$paralelo_incluido
  distintos <- z[abs(z$diferencia) > 0.005, c("mes", "paralelo_incluido", "paralelo_recalculado", "dias_incluido", "dias_recalculado")]
  message(sprintf("  Serie bajada: %d meses en común con el promedio incluido; %d difieren en más de medio centavo.",
                  nrow(z), nrow(distintos)))
  if (nrow(distintos)) print(distintos, row.names = FALSE)
}
