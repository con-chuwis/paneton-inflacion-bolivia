# Baja la serie histórica del dólar paralelo (USDT/BOB P2P) de dolarbluebolivia.click a datos/crudo/dolarbluebolivia/.
#
#   Rscript captura/dolar_paralelo.R
#
# No viene en el repositorio porque los términos de uso del sitio no permiten copiar su contenido; cada persona la baja
# de la fuente. La versión con que se hizo el artículo es la del 22-12-2026 (sha256 en datos/derivados/fuentes.csv). La
# serie se actualiza cada pocos minutos, así que una descarga posterior tiene más filas y otro sha256.
# El pedido sale con el User-Agent de un navegador común y sin datos de quien lo hace.

url <- "https://api.dolarbluebolivia.click/v1/chart/all.csv"
destino <- "datos/crudo/dolarbluebolivia/all.csv"
dir.create(dirname(destino), recursive = TRUE, showWarnings = FALSE)
options(HTTPUserAgent = paste("Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36",
                              "(KHTML, like Gecko) Chrome/131.0.0.0 Safari/537.36"))
utils::download.file(url, destino, mode = "wb", quiet = TRUE)
message("Bajado: ", destino, " (", format(file.size(destino), big.mark = ".", decimal.mark = ","), " bytes, sha256 ",
        digest::digest(file = destino, algo = "sha256"), ")")
