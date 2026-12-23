# Cifras del artículo, cada una con su clave y su cálculo. Lee las salidas de 01 y 02 y los datos de datos/precios,
# datos/prensa y datos/documentales.
# Uso, desde la raíz del repositorio: Rscript analisis/cifras.R  -> salida/cifras.json
#
# Los años del artículo van de noviembre a noviembre: el INE anota el precio del panetón solo en temporada, así que
# "2025" son los doce meses de noviembre de 2024 a noviembre de 2025.

source("R/cifras.R", encoding = "UTF-8")
leer <- function(f) utils::read.csv(f, colClasses = "character", encoding = "UTF-8")
num <- function(x) as.numeric(x)
var <- function(a, b) 100 * (b / a - 1)

ENTRADAS <- c(sel = "datos/procesado/ipc_seleccion.csv", larga = "datos/procesado/ipc_general_mensual.csv",
              nov = "datos/procesado/ipc_noviembre_productos.csv", dolar = "datos/derivados/dolar_paralelo_mensual.csv",
              precios = "datos/precios/precios_panetones.csv", seguimiento = "datos/precios/seguimiento_hipermaxi.csv",
              sucursales = "datos/precios/hipermaxi_sucursales_2026-11-20.csv", prensa = "datos/prensa/precios_prensa.csv",
              documentales = "datos/documentales/cifras_documentales.csv")

sel <- leer(ENTRADAS[["sel"]]); for (k in names(sel)[-1]) sel[[k]] <- num(sel[[k]])
ipc <- function(serie, mes) { v <- sel[[serie]][sel$mes == mes]; stopifnot(length(v) == 1, !is.na(v)); v }
larga <- leer(ENTRADAS[["larga"]]); for (k in names(larga)[-1]) larga[[k]] <- num(larga[[k]])
en <- function(col, mes) { v <- larga[[col]][larga$mes == mes]; stopifnot(length(v) == 1, !is.na(v)); v }

# --- 1. Ocho años de precios (IPC general, noviembre de 2018 a noviembre de 2026) ------------------------------------------
g18 <- ipc("ipc_general", "2018-11"); g24 <- ipc("ipc_general", "2024-11"); g25 <- ipc("ipc_general", "2025-11")
g26 <- ipc("ipc_general", "2026-11")
cifra("ipc.var.2018-2026", var(g18, g26), "%", "IPC general, nov-2018 a nov-2026")
cifra("ipc.var.2018-2024", var(g18, g24), "%", "IPC general, nov-2018 a nov-2024")
cifra("ipc.var.2024-2026", var(g24, g26), "%", "IPC general, nov-2024 a nov-2026")
a1 <- cifra("ipc.anual.2018-2024", 100 * ((g24 / g18)^(1 / 6) - 1), "%", "Promedio anual compuesto, nov-2018 a nov-2024")
a2 <- cifra("ipc.anual.2024-2026", 100 * ((g26 / g24)^(1 / 2) - 1), "%", "Promedio anual compuesto, nov-2024 a nov-2026")
cifra("ipc.ritmo.veces", a2 / a1, "veces", "Cuántas veces más rápido subieron los precios de 2024 a 2026 que de 2018 a 2024")
cifra("ipc.parte.2018-2026", 100 * (g26 - g24) / (g26 - g18), "%",
      "Parte de la subida del IPC de nov-2018 a nov-2026 que llegó de nov-2024 a nov-2026")
cifra("ipc.bs100.2024-2025", 100 * g25 / g24, "Bs", "Lo que costaba Bs 100 en nov-2024, en nov-2025")
cifra("ipc.bs100.2024-2026", 100 * g26 / g24, "Bs", "Lo que costaba Bs 100 en nov-2024, en nov-2026")

# --- 2. El panetón, el pan y la canasta ----------------------------------------------------------------------------------
for (s in c("paneton", "pan_corriente", "ipc_general")) {
  n <- c(paneton = "paneton", pan_corriente = "pan", ipc_general = "ipc")[[s]]
  if (n != "ipc") cifra(sprintf("%s.var.2018-2026", n), var(ipc(s, "2018-11"), ipc(s, "2026-11")), "%", "nov-2018 a nov-2026")
  cifra(sprintf("%s.var.2025", n), var(ipc(s, "2024-11"), ipc(s, "2025-11")), "%", "nov-2024 a nov-2025")
  cifra(sprintf("%s.var.2026", n), var(ipc(s, "2025-11"), ipc(s, "2026-11")), "%", "nov-2025 a nov-2026")
}
INGREDIENTES <- c("harina_trigo", "azucar", "huevos", "mantequilla_margarina", "chocolates", "leche_polvo", "aceite")
cifra("insumos.promedio.2025", mean(sapply(INGREDIENTES, function(s) var(ipc(s, "2024-11"), ipc(s, "2025-11")))), "%",
      "Promedio simple de la subida de siete ingredientes del panetón, nov-2024 a nov-2025")

# --- 3. La inflación a 12 meses ------------------------------------------------------------------------------------------
crisis <- larga[larga$mes >= "2023-01" & !is.na(larga$var_12m), ]
mes_pico <- crisis$mes[which.max(crisis$var_12m)]
pico <- cifra("ipc.12m.pico", max(crisis$var_12m), "%", "Inflación a 12 meses más alta desde 2023 (julio de 2025)")
stopifnot(mes_pico == "2025-07")
antes <- larga[larga$mes < mes_pico & !is.na(larga$var_12m) & larga$var_12m > pico, ]
ultimo_mayor <- tail(antes$mes, 1)
stopifnot(ultimo_mayor == "1991-05")   # "la más alta en 34 años, desde mayo de 1991"
cifra("ipc.12m.1991-05", en("var_12m", ultimo_mayor), "%", "Último mes con inflación a 12 meses mayor que la de julio de 2025")
cifra("ipc.12m.anios_desde_1991", as.numeric(substr(mes_pico, 1, 4)) - as.numeric(substr(ultimo_mayor, 1, 4)), "años")
cifra("ipc.12m.2026-07", en("var_12m", "2026-07"), "%", "Inflación a 12 meses, julio de 2026")
cifra("ipc.12m.2026-11", en("var_12m", "2026-11"), "%", "Inflación a 12 meses, noviembre de 2026")
cifra("ipc.mes.2025-06", en("var_mensual", "2025-06"), "%", "Variación mensual del IPC, junio de 2025")
stopifnot(en("var_mensual", "2026-07") < 0)   # "un mes en que los precios cayeron"

# Productos con índice y ponderación en el IPC (los que el INE anota cada mes)
nov <- leer(ENTRADAS[["nov"]])
cifra("ipc.productos", sum(nzchar(nov$ponderacion) & !is.na(num(nov$nov_2024)) & !is.na(num(nov$nov_2025))), "productos",
      "Productos del IPC con índice en nov-2024 y nov-2025")

# --- 4. El dólar paralelo ------------------------------------------------------------------------------------------------
dol <- leer(ENTRADAS[["dolar"]]); dol$paralelo <- num(dol$paralelo)
hasta25 <- dol[dol$mes < "2026-01", ]
stopifnot(hasta25$mes[which.max(hasta25$paralelo)] == "2025-05")   # "en mayo de 2025"
cifra("paralelo.pico.2025", max(hasta25$paralelo), "Bs/USD", "Promedio mensual más alto del dólar paralelo (mayo de 2025)")

# --- 5. El panetón tradicional de Hipermaxi, de 2018 a 2026 --------------------------------------------------------------
prensa <- leer(ENTRADAS[["prensa"]])
p18 <- num(prensa$precio_bs[prensa$anio == "2018" & startsWith(prensa$marca_o_tipo, "Hipermaxi") &
                            grepl("mínimo", prensa$marca_o_tipo)])
p19 <- num(prensa$precio_bs[prensa$anio == "2019" & startsWith(prensa$marca_o_tipo, "Hipermaxi tradicional")])
stopifnot(length(p18) == 1, length(p19) == 1, p18 == p19)   # 2018: el más barato de la marca; 2019: el tradicional, igual
cifra("hipermaxi600.precio.2018", p18, "Bs", "Tradicional de Hipermaxi, dic-2018 (El Deber: entre Bs 25 y 35; 2019: tradicional a Bs 25)")
seg <- leer(ENTRADAS[["seguimiento"]])
ult <- seg[seg$fecha == max(seg$fecha) & seg$producto == "Paneton Hipermaxi Tradicional 600 gr", ]
stopifnot(max(seg$fecha) == "2026-12-22", setequal(ult$ciudad, c("La Paz", "Cochabamba", "Santa Cruz")),
          length(unique(num(ult$precio_bs))) == 1)
p26 <- cifra("hipermaxi600.precio.2026-12", num(ult$precio_bs[1]), "Bs", "Tradicional de 600 g de Hipermaxi, 22-12-2026, en las tres ciudades")
cifra("hipermaxi600.var.2018-2026", var(p18, p26), "%", "Tradicional de Hipermaxi, dic-2018 a dic-2026")

# En Hipermaxi el precio es el mismo en toda la ciudad: el 20-11-2026, en las 22 sucursales, cada panetón tenía un solo precio
suc <- leer(ENTRADAS[["sucursales"]])
stopifnot(length(unique(suc$sucursal)) == 22,
          all(tapply(suc$precio_bs, paste(suc$ciudad, suc$sku), function(v) length(unique(v))) == 1))

# --- 6. Cuánto cuesta el kilo de panetón (tiendas en línea) ---------------------------------------------------------------
pr <- leer(ENTRADAS[["precios"]])
pr$precio <- num(pr$precio_bs); pr$peso <- num(pr$peso_g); pr$kg <- num(pr$bs_kg)
con_peso <- !is.na(pr$peso)
stopifnot(all(abs(pr$kg[con_peso] - round(pr$precio[con_peso] / pr$peso[con_peso] * 1000, 1)) < 1e-9))
enteros <- pr[con_peso & pr$es_mini == "False", ]
cifra("comparador.kg.min", min(enteros$kg), "Bs/kg", "Panetones enteros con peso, todas las tiendas y ciudades")
cifra("comparador.kg.max", max(enteros$kg), "Bs/kg", "Panetones enteros con peso, todas las tiendas y ciudades")
cifra("comparador.kg.veces", max(enteros$kg) / min(enteros$kg), "veces", "El kilo más caro frente al más barato")
cifra("comparador.kg.mediana.nacional", stats::median(enteros$kg[enteros$origen == "nacional"]), "Bs/kg", "Mediana, panetones nacionales")
cifra("comparador.kg.mediana.importado", stats::median(enteros$kg[enteros$origen == "importado"]), "Bs/kg", "Mediana, panetones importados")

fila <- function(tienda, ciudad, producto) {
  f <- pr[pr$tienda == tienda & pr$ciudad == ciudad & pr$producto == producto, ]
  stopifnot(nrow(f) == 1); f
}
chico <- fila("Hipermaxi", "Santa Cruz", "Paneton Hipermaxi Arandanos Nuez 400 gr")
grande <- fila("Hipermaxi", "Santa Cruz", "Paneton Hipermaxi Tradicional 750 gr")
cifra("ejemplo.chico.precio", chico$precio, "Bs", "Hipermaxi arándanos y nuez, 400 g, Santa Cruz")
cifra("ejemplo.chico.kg", chico$kg, "Bs/kg", "Hipermaxi arándanos y nuez, 400 g, Santa Cruz")
cifra("ejemplo.grande.precio", grande$precio, "Bs", "Hipermaxi tradicional, 750 g, Santa Cruz")
cifra("ejemplo.grande.kg", grande$kg, "Bs/kg", "Hipermaxi tradicional, 750 g, Santa Cruz")
CATALOGO <- "El Ceibo (catálogo)"
cifra("ceibo.chocolate.bolsa", fila(CATALOGO, "La Paz", "Panettone de Chocolate (Bolsa), con chips de chocolate 750 g")$precio, "Bs",
      "Catálogo de El Ceibo, 20-11-2026")
cifra("ceibo.chocolate.caja", fila(CATALOGO, "La Paz", "Panettone de Chocolate (Caja), con chips de chocolate 750 g")$precio, "Bs",
      "Catálogo de El Ceibo, 20-11-2026")
cifra("ceibo.chocolate.hipermaxi_lp", fila("Hipermaxi", "La Paz", "Paneton El Ceibo Chips de Chocolate 750 gr")$precio, "Bs",
      "El Ceibo chips de chocolate, 750 g, Hipermaxi La Paz, 22-12-2026")

# --- 7. Cifras de documentos (exportaciones de gas, financiamiento del BCB, precio de la gasolina) -----------------------
# No se calculan: se transcriben de su fuente, con el enlace y la página en datos/documentales/cifras_documentales.csv.
doc <- leer(ENTRADAS[["documentales"]])
for (i in which(nzchar(doc$clave))) cifra(doc$clave[i], num(doc$valor[i]), doc$unidad[i], paste0(doc$fuente[i], " (documento)"))

# El tradicional de Hipermaxi en la Navidad de 2027, si sube como la inflación esperada a fin de 2027 (supuesto)
inf27 <- num(doc$valor[doc$clave == "inflacion.2027.fin"])
stopifnot(length(inf27) == 1)
cifra("hipermaxi600.precio.2027", p26 * (1 + inf27 / 100), "Bs", "Tradicional de Hipermaxi en dic-2027 si sube como la inflación esperada a fin de año")

guardar_cifras("salida/cifras.json", entradas = unname(ENTRADAS))
x <- jsonlite::fromJSON("salida/cifras.json")$cifras
for (k in names(x)) cat(sprintf("  %-34s %14s %s\n", k, format(round(x[[k]]$valor, 3), big.mark = ".", decimal.mark = ","),
                                if (is.null(x[[k]]$unidad)) "" else x[[k]]$unidad))
