# API histórica de precios de carburantes en España por gasolinera

## Objetivo

Obtener el historial de precios de una gasolinera concreta en España usando la API pública del Ministerio. Para hacerlo, hay que consultar los precios históricos por **municipio**, **producto** y **fecha**, y después filtrar la estación deseada mediante su identificador `IDEESS`, ya que la API histórica no dispone de un endpoint directo "por gasolinera". [web:56][web:85]

---

## Base URL

```text
https://sedeaplicaciones.minetur.gob.es/ServiciosRESTCarburantes/PreciosCarburantes/
```

---

## Endpoint recomendado

```http
GET /EstacionesTerrestresByMunicipioProductoPrecio/{idMunicipio}/{idProducto}/{fechaConsulta}
```

Este endpoint devuelve todas las estaciones terrestres de un municipio para un producto concreto en una fecha concreta. Es la opción recomendada cuando el consumo se hace desde móvil, porque reduce mucho el volumen de datos frente a consultar toda España o toda una provincia. [web:85][web:87]

### URL completa

```text
https://sedeaplicaciones.minetur.gob.es/ServiciosRESTCarburantes/PreciosCarburantes/EstacionesTerrestresByMunicipioProductoPrecio/{idMunicipio}/{idProducto}/{fechaConsulta}
```

---

## Parámetros de ruta

### `idMunicipio`
Identificador numérico del municipio donde está la gasolinera. Se obtiene a partir del listado oficial de municipios del servicio. [web:85]

### `idProducto`
Identificador numérico del carburante que quieres consultar. Ejemplos habituales: Gasolina 95, Gasóleo A, etc. Este valor se obtiene desde el listado oficial de productos petrolíferos. [web:85]

### `fechaConsulta`
Fecha histórica que quieres consultar, con formato:

```text
DD-MM-YYYY
```

Ejemplo:

```text
10-03-2026
```

El endpoint devuelve los precios publicados para esa fecha. [web:56]

---

## Endpoints auxiliares necesarios

### 1) Obtener provincias

```http
GET /Listados/Provincias/
```

URL completa:

```text
https://sedeaplicaciones.minetur.gob.es/ServiciosRESTCarburantes/PreciosCarburantes/Listados/Provincias/
```

Devuelve el catálogo de provincias y sus identificadores. [web:85]

### 2) Obtener municipios de una provincia

```http
GET /Listados/MunicipiosPorProvincia/{idProvincia}
```

URL completa:

```text
https://sedeaplicaciones.minetur.gob.es/ServiciosRESTCarburantes/PreciosCarburantes/Listados/MunicipiosPorProvincia/{idProvincia}
```

Sirve para localizar el `idMunicipio` de la gasolinera. [web:85]

### 3) Obtener productos petrolíferos

```http
GET /Listados/ProductosPetroliferos/
```

URL completa:

```text
https://sedeaplicaciones.minetur.gob.es/ServiciosRESTCarburantes/PreciosCarburantes/Listados/ProductosPetroliferos/
```

Sirve para localizar el `idProducto` que necesitas consultar. [web:85]

### 4) Obtener estaciones actuales de un municipio

```http
GET /EstacionesTerrestres/FiltroMunicipio/{idMunicipio}
```

URL completa:

```text
https://sedeaplicaciones.minetur.gob.es/ServiciosRESTCarburantes/PreciosCarburantes/EstacionesTerrestres/FiltroMunicipio/{idMunicipio}
```

Este endpoint es útil para identificar la gasolinera y su `IDEESS` dentro del municipio antes de empezar a consultar el histórico. [web:85]

---

## Flujo recomendado

### Paso 1. Localizar la provincia
Consulta el listado de provincias y anota el identificador de la provincia donde está la gasolinera. [web:85]

### Paso 2. Localizar el municipio
Con el identificador de provincia, consulta los municipios y anota el `idMunicipio` correspondiente. [web:85]

### Paso 3. Localizar el producto
Consulta el listado de productos petrolíferos y anota el `idProducto` del carburante que quieres seguir en el tiempo. [web:85]

### Paso 4. Localizar la estación y su `IDEESS`
Consulta las estaciones actuales del municipio y encuentra la gasolinera deseada por nombre, dirección o rótulo. Guarda su `IDEESS`, porque ese identificador será el que usarás para filtrar los resultados históricos. [web:85]

### Paso 5. Consultar el histórico día a día
Haz una petición por cada fecha del rango que te interese usando el endpoint `EstacionesTerrestresByMunicipioProductoPrecio/{idMunicipio}/{idProducto}/{fechaConsulta}`. Después, en la respuesta, quédate solo con el registro cuyo `IDEESS` coincida con el de tu gasolinera. [web:56][web:85]

---

## Ejemplo real de petición

Ejemplo para consultar un día concreto de Gasóleo A en un municipio:

```http
GET https://sedeaplicaciones.minetur.gob.es/ServiciosRESTCarburantes/PreciosCarburantes/EstacionesTerrestresByMunicipioProductoPrecio/2890/3/10-03-2026
```

Interpretación del ejemplo:

- `2890` = identificador del municipio. [web:85]
- `3` = identificador del producto. [web:86]
- `10-03-2026` = fecha histórica consultada. [web:56]

La respuesta incluirá todas las estaciones de ese municipio para ese producto y esa fecha. Después debes filtrar por `IDEESS`. [web:85]

---

## Ejemplo de uso para histórico de una sola gasolinera

Si ya sabes que la gasolinera tiene `IDEESS = 12345`, el proceso sería:

1. Consultar una fecha:
   ```text
   GET /EstacionesTerrestresByMunicipioProductoPrecio/2890/3/10-03-2026
   ```
2. Buscar en la respuesta el objeto con `IDEESS = 12345`. [web:85]

3. Repetir para cada fecha del rango:
   ```text
   GET /EstacionesTerrestresByMunicipioProductoPrecio/2890/3/11-03-2026
   GET /EstacionesTerrestresByMunicipioProductoPrecio/2890/3/12-03-2026
   GET /EstacionesTerrestresByMunicipioProductoPrecio/2890/3/13-03-2026
   ...
   ```

La API no permite pedir un rango completo de fechas en una sola llamada ni filtrar directamente por gasolinera en el histórico, así que el histórico se construye agregando respuestas diarias. [web:56][web:85]

---

## Estructura esperada de la respuesta

La respuesta es JSON e incluye, entre otros, los datos de identificación y precio de cada estación devuelta por la consulta. El campo importante para reconstruir el histórico de una gasolinera es `IDEESS`, que permite identificar siempre la misma estación entre distintas fechas. [web:56][web:81]

Campos habituales de interés:

- `IDEESS`: identificador único de la estación. [web:81]
- `Rótulo`: marca o nombre comercial de la gasolinera. [web:81]
- `Dirección`: ubicación de la estación. [web:81]
- `Municipio`: municipio de la estación. [web:81]
- `Provincia`: provincia de la estación. [web:81]
- `PrecioProducto`: precio del carburante consultado para esa fecha, según el producto y endpoint usado. [web:56]

---

## Estrategia recomendada para móvil

Para clientes móviles, no es recomendable usar endpoints generales con grandes volúmenes de datos. La estrategia más eficiente es:

1. Resolver una sola vez `idMunicipio`, `idProducto` e `IDEESS`. [web:85]
2. Pedir solo el municipio de la estación. [web:85][web:87]
3. Pedir solo el producto que interesa. [web:85]
4. Hacer una llamada por fecha y filtrar por `IDEESS` en cliente o en backend. [web:56][web:85]

Consultar por municipio reduce mucho el payload frente a consultar por provincia o por todo el país. [web:85][web:87]

---

## Limitaciones de la API

- No existe un endpoint histórico directo por `IDEESS`. [web:56][web:85]
- No existe un endpoint histórico por rango de fechas en una sola petición. [web:56][web:85]
- La unidad mínima práctica para histórico es **municipio + producto + fecha**. [web:85]
- Para reconstruir el histórico de una estación hay que iterar fechas y filtrar por `IDEESS`. [web:56][web:85]

---

## Resumen mínimo de implementación

Para obtener el historial de precios de una gasolinera:

1. Obtener `idMunicipio`. [web:85]
2. Obtener `idProducto`. [web:85]
3. Obtener el `IDEESS` de la gasolinera. [web:81][web:85]
4. Hacer:
   ```http
   GET /EstacionesTerrestresByMunicipioProductoPrecio/{idMunicipio}/{idProducto}/{fechaConsulta}
   ```
   una vez por cada día del periodo deseado. [web:56][web:85]
5. Filtrar cada respuesta por `IDEESS`. [web:56][web:85]

Ese es el método correcto y más acotado para construir el histórico de precios de una gasolinera en España con la API oficial. [web:56][web:85]