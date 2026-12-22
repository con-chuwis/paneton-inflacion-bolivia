# Los archivos originales son los que se bajaron del INE.
test_that("cada archivo de datos/crudo/ tiene el sha256 del manifiesto", {
  v <- verificar_manifiesto(dato("crudo"))
  expect_equal(nrow(v), 3)
  expect_true(all(v$existe))
  expect_true(all(v$ok))
})

test_that("cada fuente de los datos tiene su enlace", {
  expect_true(all(grepl("^https?://", leer_csv("crudo", "fuentes.csv")$url)))
  expect_true(all(grepl("^https?://", leer_csv("derivados", "fuentes.csv")$url)))
  expect_true(all(grepl("^https?://", leer_csv("prensa", "precios_prensa.csv")$url)))
  expect_true(all(grepl("^https?://", leer_csv("documentales", "cifras_documentales.csv")$url)))
})
