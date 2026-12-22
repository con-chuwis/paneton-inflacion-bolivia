# Carga las funciones del repositorio y apunta a sus datos (las pruebas corren desde tests/testthat/, sin red).
RAIZ <- normalizePath(file.path("..", ".."))
for (f in list.files(file.path(RAIZ, "R"), pattern = "\\.R$", full.names = TRUE)) source(f, encoding = "UTF-8")
dato <- function(...) file.path(RAIZ, "datos", ...)
leer_csv <- function(...) utils::read.csv(dato(...), colClasses = "character", encoding = "UTF-8")
