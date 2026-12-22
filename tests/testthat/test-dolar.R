# El promedio mensual del dólar paralelo: mediana de cada día, promedio de los días del mes.
test_that("paralelo_mensual promedia las medianas diarias del punto medio", {
  f <- tempfile(fileext = ".csv")
  writeLines(c("datetime,official_buy,official_sell,blue_buy,blue_sell",
               "2025-05-01 10:00:00,6.86,6.96,16,16.2",   # punto medio 16,1
               "2025-05-01 11:00:00,6.86,6.96,16.2,16.4", # 16,3
               "2025-05-01 12:00:00,6.86,6.96,0,0",       # sin cotización: no cuenta
               "2025-05-02 10:00:00,6.86,6.96,17,17",     # 17
               "2025-06-01 10:00:00,6.86,6.96,15,15"), f)
  m <- paralelo_mensual(f)
  expect_equal(m$mes, c("2025-05", "2025-06"))
  expect_equal(m$paralelo, c(mean(c(16.2, 17)), 15))
  expect_equal(m$dias, c(2L, 1L))
})

test_that("el promedio incluido cubre los meses del artículo", {
  d <- leer_csv("derivados", "dolar_paralelo_mensual.csv")
  expect_true(all(c("2025-05", "2026-11") %in% d$mes))
  expect_false(anyDuplicated(d$mes) > 0)
})
