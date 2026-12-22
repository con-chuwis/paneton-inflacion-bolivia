# Las tablas de precios son coherentes por dentro.
pr <- leer_csv("precios", "precios_panetones.csv")

test_that("el precio por kilo es el precio dividido por el peso", {
  con <- nzchar(pr$peso_g)
  expect_equal(as.numeric(pr$bs_kg[con]), round(as.numeric(pr$precio_bs[con]) / as.numeric(pr$peso_g[con]) * 1000, 1))
  expect_true(all(!nzchar(pr$bs_kg[!con])))
})

test_that("cada panetón tiene tienda, ciudad, origen y precio", {
  expect_true(all(nzchar(pr$tienda) & nzchar(pr$ciudad) & nzchar(pr$origen)))
  expect_true(all(as.numeric(pr$precio_bs) > 0))
  expect_true(all(pr$origen %in% c("nacional", "importado", "por confirmar")))
})

test_that("en Hipermaxi cada panetón tenía un solo precio por ciudad el 20-11-2026", {
  s <- leer_csv("precios", "hipermaxi_sucursales_2026-11-20.csv")
  expect_equal(length(unique(s$sucursal)), 22)
  expect_true(all(tapply(s$precio_bs, paste(s$ciudad, s$sku), function(v) length(unique(v))) == 1))
})

test_that("el seguimiento compara cada precio con el del 20-11-2026", {
  s <- leer_csv("precios", "seguimiento_hipermaxi.csv")
  expect_setequal(unique(s$fecha), c("2026-11-20", "2026-12-13", "2026-12-22"))
  v <- s[nzchar(s$var_vs_20nov_pct), ]
  ref <- as.numeric(v$precio_20nov_bs); act <- as.numeric(ifelse(nzchar(v$precio_oferta_bs), v$precio_oferta_bs, v$precio_bs))
  expect_lt(max(abs(round(100 * (act / ref - 1), 1) - as.numeric(v$var_vs_20nov_pct))), 0.051)
})
