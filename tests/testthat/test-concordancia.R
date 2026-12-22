# Cada cifra recalculada tiene que ser la del artículo: la diferencia con el valor de referencia no puede pasar de media
# unidad de la última cifra publicada. Requiere haber corrido run.R (escribe salida/cifras.json).
test_that("las cifras recalculadas concuerdan con las publicadas", {
  skip_if_not(file.exists(file.path(RAIZ, "salida", "cifras.json")), "falta salida/cifras.json: correr antes Rscript run.R")
  cc <- concordancia(leer_cifras(file.path(RAIZ, "salida", "cifras.json")),
                     leer_referencia(dato("referencia", "cifras_articulo.csv")))
  expect_false(anyNA(cc$valor_r))
  expect_gt(nrow(cc), 40)
  for (i in seq_len(nrow(cc))) {
    expect_true(cc$coincide[i], info = sprintf("%s: referencia %s, recalculado %s", cc$clave[i], cc$valor_referencia[i],
                                               cc$valor_r[i]))
  }
})

test_that("la comparación detecta una cifra que cambió", {
  ref <- data.frame(clave = "a", descripcion = "", unidad = "%", en_el_articulo = "23,5 %", decimales = 1L, valor = 23.51)
  expect_true(concordancia(data.frame(clave = "a", valor = 23.52), ref)$coincide)
  expect_false(concordancia(data.frame(clave = "a", valor = 23.6), ref)$coincide)
  expect_false(concordancia(data.frame(clave = "b", valor = 23.51), ref)$coincide)
})
