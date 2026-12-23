# paneton-inflacion-bolivia

Cálculo reproducible, en R, del artículo de Con Chuwis "Lo que el precio del panetón nos enseña sobre la inflación"
(publicado el 23-12-2026 en [conchuwis.com/paneton-pan-crisis](https://conchuwis.com/paneton-pan-crisis/)).

El artículo sigue el precio del panetón, el del pan y el de la canasta del índice de precios al consumidor (IPC) del
Instituto Nacional de Estadística (INE) para ver cuándo se encarecieron los precios en Bolivia, qué empujó la inflación y
cuánto cuesta el kilo de panetón en las tiendas en línea. Este repositorio trae los archivos del INE con que se hizo, los
precios anotados de las tiendas y de la prensa, los scripts que calculan cada cifra y una comprobación que compara cada
cifra recalculada con la publicada. Con los mismos datos, **las 44 cifras del artículo coinciden**
(38 calculadas a partir de los datos y 6 transcritas de documentos, con su enlace).

## Qué encuentra

Los años van de noviembre a noviembre: el INE anota el precio del panetón solo en temporada, así que "2025" son los doce
meses de noviembre de 2024 a noviembre de 2025. El detalle de cada cifra está en `salida/cifras.json`.

- **El panetón tradicional de Hipermaxi** costaba unos Bs 25 en diciembre de 2018 y Bs 36 el 22-12-2026 en La Paz,
  Cochabamba y Santa Cruz: 44 % más. En esos ocho años el IPC general subió 54,6 %.
- **Dos tercios de esa subida (66,1 %) llegaron en los dos últimos años.** De noviembre de 2018 a noviembre de 2024 los
  precios subieron 18,5 % (2,9 % al año); de noviembre de 2024 a noviembre de 2026, 30,4 % (14,2 % al año), casi cinco
  veces más rápido. Lo que costaba Bs 100 en noviembre de 2024 costaba Bs 121 un año después y Bs 130 en noviembre de 2026.
- **El panetón, el pan y la canasta llegaron casi al mismo lugar** (noviembre de 2018 a noviembre de 2026): el panetón
  subió 59,9 %, el pan corriente 52,3 % y el IPC 54,6 %. El panetón saltó en 2025 (23,5 %, con el IPC en 21,0 %); el pan,
  en 2026 (39,1 %, con el panetón en 4,3 % y el IPC en 7,8 %).
- **La inflación a 12 meses** llegó a 24,9 % en julio de 2025, la más alta desde mayo de 1991,
  bajó a 4,9 % en julio de 2026 y volvió a 7,8 % en noviembre. En junio de 2025 los precios subieron 5,2 % en un
  solo mes.
- **Siete ingredientes del panetón** (harina de trigo, azúcar, huevos, mantequilla y margarina, chocolates, leche en
  polvo y aceite) subieron en promedio 29,9 % en 2025, más que el panetón.
- **El dólar paralelo** llegó a Bs 16,29 de promedio en mayo de 2025.
- **El kilo de panetón entero** en las tiendas en línea va de Bs 53,3 a Bs 201,2 (3,8 veces). La mediana de los
  nacionales es Bs 73,3 y la de los importados, Bs 111,9.
- **Para 2027**, el proyecto de Presupuesto General del Estado y el FMI esperan una inflación de 10,7 % a fin de año. Si
  el panetón tradicional de Hipermaxi sube como el promedio, costaría unos Bs 40 en la Navidad de 2027 (es un supuesto,
  no una proyección propia).

## Correrlo

Requisitos: R 4.4 o más (probado con 4.6.0).

```bash
git clone https://github.com/con-chuwis/paneton-inflacion-bolivia.git
cd paneton-inflacion-bolivia
Rscript -e 'install.packages("renv"); renv::restore()'   # las versiones exactas de renv.lock
# o, sin renv: install.packages(c("digest", "jsonlite", "readxl", "testthat"))

Rscript run.R                                          # corre todo con los datos incluidos, sin red (unos segundos)
Rscript -e 'testthat::test_dir("tests/testthat")'      # pruebas
```

`run.R` verifica el sha256 de los archivos del INE, corre los pasos 01, 02 y `cifras.R` y compara las cifras con las del
artículo. Falla si algún archivo no coincide con su sha256, si una comprobación interna no se cumple (por ejemplo, que el
promedio pesado de los 397 productos reproduzca el índice general del INE) o si alguna cifra difiere de la publicada.
Los resultados se escriben en `datos/procesado/` (que en el repositorio ya están calculados: si el cálculo es
reproducible, `git status` queda limpio después de correr) y en `salida/`.

Para recalcular también el dólar paralelo desde su fuente (necesita red):

```bash
Rscript captura/dolar_paralelo.R   # baja la serie a datos/crudo/dolarbluebolivia/all.csv
Rscript run.R                      # el paso 02 recalcula cada mes y lo compara con el promedio incluido
```

## Qué hay

| Ruta | Qué |
|---|---|
| `run.R` | Punto de entrada: verificar sha256, pasos del análisis, concordancia |
| `analisis/01_ipc.R` | Lee los archivos del INE; comprueba que los productos reproducen el índice general y que la serie empalmada coincide con la base 2016; escribe `datos/procesado/` |
| `analisis/02_dolar.R` | Dólar paralelo mensual (recalcula y compara si se bajó la serie de origen) |
| `analisis/cifras.R` | Cada cifra del artículo, con su clave, a `salida/cifras.json` |
| `R/` | Funciones: lectura de los Excel del INE, dólar mensual, registro de cifras, manifiesto y concordancia |
| `captura/dolar_paralelo.R` | Baja la serie del dólar paralelo de su fuente |
| `datos/crudo/` | Archivos originales del INE y `fuentes.csv`, con url, fecha de descarga y sha256 de cada uno |
| `datos/derivados/` | Dólar paralelo, promedio mensual, y `fuentes.csv` con el origen y el sha256 de la serie de la que sale |
| `datos/precios/` | Precios de panetones en las tiendas en línea (ver abajo) |
| `datos/prensa/` | Precios de panetones citados por la prensa de 2003 a 2025, con el enlace a cada nota |
| `datos/documentales/` | Cifras que el artículo toma de documentos (exportaciones de gas, financiamiento del Banco Central, precio de la gasolina, pan de batalla, decomisos), con su fuente, su página y su enlace |
| `datos/procesado/` | Tablas que producen los scripts (ver abajo) |
| `datos/referencia/` | `cifras_articulo.csv`: las 44 cifras del artículo, cómo aparecen en el texto, su redondeo y el valor con que se escribieron |
| `salida/` | `cifras.json` (cifras recalculadas) y `concordancia.csv` (la comparación) |
| `tests/testthat/` | Pruebas: manifiesto, IPC, precios, dólar y concordancia |

### Los datos

- `datos/crudo/ine/Nal-2026_11_3_IPC_Producto.xlsx`: IPC base 2016, índice mensual de los 397 productos y el índice
  general, de enero de 2018 a noviembre de 2026 (INE, descargado el 13-12-2026).
- `datos/crudo/ine/Nal-2026_11_4_Ponderaciones.xlsx`: ponderación de cada producto (en %, suman 100).
- `datos/crudo/ine/ine_ipc_serie_historica_empalmada_2026_08.xlsx`: serie histórica empalmada del IPC, índice general
  mensual desde enero de 1937 hasta agosto de 2026, en base 2016. Sirve para la inflación a 12 meses anterior a 2018.
- `datos/derivados/dolar_paralelo_mensual.csv`: dólar paralelo (precio del USDT en bolivianos en el mercado P2P),
  promedio mensual de julio de 2024 a noviembre de 2026 (`mes`, `paralelo` en Bs por dólar, `dias` con registros).
- `datos/precios/precios_panetones.csv`: una fila por panetón, tienda y ciudad. Hipermaxi, del 22-12-2026; Amarket,
  Farmacorp y el catálogo de El Ceibo, del 20-11-2026. Precio (el de oferta, si había), peso declarado, precio por kilo,
  marca, origen (nacional, importado o por confirmar) y si es mini (menos de 200 gramos).
- `datos/precios/seguimiento_hipermaxi.csv`: los mismos panetones de Hipermaxi el 20-11, el 13-12 y el 22-12-2026, una
  sucursal por ciudad, con su variación frente al 20-11.
- `datos/precios/hipermaxi_sucursales_2026-11-20.csv`: precios de las 22 sucursales de Hipermaxi en línea el 20-11-2026.
  Muestra que en Hipermaxi el precio de cada panetón es el mismo en toda la ciudad.
- `datos/prensa/precios_prensa.csv`: precios citados por la prensa, con año, lugar, marca o tipo, peso, precio, una frase
  corta de la nota, el medio, la fecha y el enlace. De aquí salen el precio de 2018 del tradicional de Hipermaxi y los de
  2014, 2016 y 2019 que lo acompañan.

### Las tablas de `datos/procesado/`

- `ipc_seleccion.csv`: índice mensual (base 2016 = 100) del IPC general, el panetón, el pan corriente y siete
  ingredientes del panetón.
- `ipc_noviembre_productos.csv`: cada producto del IPC, con su ponderación y su índice de noviembre de cada año.
- `ipc_general_mensual.csv`: índice general mensual desde 1937, con su variación mensual y a 12 meses.

## Método

- **Inflación.** Variación del índice de noviembre frente al de noviembre del año anterior (o a 12 meses, cuando el texto
  habla de la inflación de un mes). Los promedios anuales son compuestos: (índice final / índice inicial)^(1/años) − 1.
- **Ingredientes.** Siete productos del IPC: harina de trigo, azúcar, huevos, mantequilla y margarina, chocolates, leche
  en polvo y aceite. Es el precio que paga un hogar, no el que paga una fábrica, y su subida es un promedio simple.
- **Desde cuándo.** La inflación a 12 meses de julio de 2025 se compara con toda la serie empalmada desde 1937: el último
  mes con una mayor fue mayo de 1991.
- **Dólar paralelo.** Punto medio entre compra y venta de cada registro, mediana de cada día y promedio de las medianas
  del mes.
- **El panetón de 2018.** El Deber del 5-12-2018 da entre Bs 25 y 35 para las cinco variedades de Hipermaxi, "según peso y
  variedad", y el mismo diario da Bs 25 para el tradicional el 2-12-2019: se toma Bs 25.
- **Precio por kilo.** Precio de la etiqueta (el de oferta, si había) dividido por el peso declarado. El rango y las
  medianas dejan fuera los minis y los panetones sin peso declarado. El origen viene de la marca: nacional, importado o
  por confirmar (estos no entran en ninguna de las dos medianas).

## Concordancia

`datos/referencia/cifras_articulo.csv` guarda, para cada cifra del artículo, cómo aparece en el texto, el valor con que se
escribió y su redondeo. `run.R` recalcula todas y las compara: una cifra coincide si la diferencia no pasa de media unidad
de la última cifra publicada (0,05 para "23,5 %"; 0,5 para "44 %"; 0,005 para "Bs 16,29") y, redondeada igual, es el
mismo número. Resultado: 44 de 44. Las pocas diferencias que no son cero vienen de que el cálculo
original redondeaba algunas tablas intermedias (el dólar mensual a dos decimales, la inflación a 12 meses a cuatro) y son
mucho menores que esa tolerancia.

Las cifras de documentos (exportaciones de gas, financiamiento del Banco Central, precio de la gasolina) no se calculan:
se transcriben de su fuente en `datos/documentales/cifras_documentales.csv`, donde está la página y el enlace para
verificarlas.

## Límites

- **El IPC mide el precio que paga un hogar**, en mercados y tiendas de las principales ciudades, y es un promedio: cada
  hogar siente la inflación distinto, según lo que compra.
- **El precio del pan corriente del IPC es nacional**: incluye ciudades fuera del pan de batalla, como Santa Cruz.
- **El precio de 2018 es una estimación** con lo que Hipermaxi dio a la prensa ese año y el siguiente, y la receta y el
  peso pudieron cambiar.
- **Los precios de panetones son de supermercados en línea**, no de mercados populares.
- **El IPC de diciembre de 2026** todavía no estaba publicado al escribir el artículo.

## Fuentes

- Instituto Nacional de Estadística (INE), IPC base 2016: índice y ponderaciones a nivel productos
  (<https://www.ine.gob.bo/index.php/nacional/>) y serie histórica empalmada
  (<https://www.ine.gob.bo/index.php/serie-historica-empalmada/>).
- dolarbluebolivia.click, serie histórica del USDT/BOB P2P (<https://api.dolarbluebolivia.click/v1/chart/all.csv>). Sus
  términos de uso no permiten copiar su contenido: el repositorio trae solo el promedio mensual calculado y el script que
  baja la serie.
- Tiendas en línea de Hipermaxi, Amarket y Farmacorp, y catálogo de panetones 2026 de El Ceibo
  (<https://www.elceibo.com/doc/CAT_PANETONES_2026.pdf>).
- Notas de prensa enlazadas en `datos/prensa/precios_prensa.csv`; la página de El Deber del 5-12-2018 está en
  <https://archive.org/details/eldeber-19318>.
- Documentos de `datos/documentales/cifras_documentales.csv`: INE (exportaciones de gas), FMI (Country Report 26/259),
  Decreto Supremo 5503 y notas de prensa.

## Licencia y cómo citar

El código, bajo [MIT](LICENSE). Los textos, las tablas propias y derivadas y las cifras de referencia, bajo
[CC BY 4.0](LICENSE-datos). Los archivos de `datos/crudo/` son publicaciones del INE y conservan los términos de su fuente.

Cómo citar: Con Chuwis, "Lo que el precio del panetón nos enseña sobre la inflación", 2026,
<https://github.com/con-chuwis/paneton-inflacion-bolivia>.
