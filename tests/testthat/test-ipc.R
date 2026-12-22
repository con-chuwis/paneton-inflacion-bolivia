# El IPC del INE: los productos, sus ponderaciones y el índice general cuadran entre sí.
ipc <- leer_ipc_productos(dato("crudo", "ine", "Nal-2026_11_3_IPC_Producto.xlsx"))
pond <- leer_ponderaciones(dato("crudo", "ine", "Nal-2026_11_4_Ponderaciones.xlsx"))

test_that("hay 397 productos con ponderación, que suman 100", {
  expect_equal(nrow(pond), 397)
  expect_equal(sum(pond$ponderacion), 100, tolerance = 1e-6)
  expect_setequal(unique(ipc$productos$codigo), pond$codigo)
})

test_that("el promedio pesado de los productos reproduce el índice general", {
  p <- merge(ipc$productos, pond[, c("codigo", "ponderacion")], by = "codigo")
  lasp <- sapply(split(p, p$mes), function(d) sum(d$ponderacion * d$indice) / sum(d$ponderacion))
  expect_lt(max(abs(lasp[ipc$general$mes] - ipc$general$indice)), 0.01)
})

test_that("la serie empalmada coincide con el índice base 2016 desde 2018", {
  emp <- leer_ipc_empalmado(dato("crudo", "ine", "ine_ipc_serie_historica_empalmada_2026_08.xlsx"))
  comun <- intersect(emp$mes, ipc$general$mes)
  expect_gt(length(comun), 100)
  expect_lt(max(abs(emp$indice[match(comun, emp$mes)] - ipc$general$indice[match(comun, ipc$general$mes)])), 0.001)
  expect_equal(emp$mes[1], "1937-01")
})

test_that("la variación compara con k meses antes", {
  expect_equal(variacion(c(100, 110, 121), 1), c(NA, 10, 10))
  expect_equal(variacion(c(100, 110, 121), 2), c(NA, NA, 21))
})
