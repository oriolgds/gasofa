# 📄 Documentación de APIs Gubernamentales de Precios de Combustible en Europa

> **Última actualización:** Septiembre 2026  
> **Países cubiertos:** Portugal 🇵🇹 | Francia 🇫🇷 | Reino Unido 🇬🇧 | Italia 🇮🇹 | Andorra 🇦🇩

---

## 🇵🇹 Portugal — DGEG (Direção-Geral de Energia e Geologia)

**Portal oficial:** https://precoscombustiveis.dgeg.gov.pt  
**Organismo:** Direção-Geral de Energia e Geologia (DGEG)  
**Autenticación:** Requiere registro/contrato con la DGEG  
**Formato de respuesta:** JSON  

### Endpoint principal

```
GET https://precoscombustiveis.dgeg.gov.pt/api/PrecoComb/PesquisarPostos
```

### Parámetros de filtrado (query parameters)

| Parámetro       | Tipo     | Descripción                                          | Ejemplo        |
|----------------|----------|------------------------------------------------------|----------------|
| `idsTiposComb`  | integer  | ID del tipo de combustible (ej. 3201 = gasolina simple) | `3201`       |
| `idMarca`       | integer  | ID de la marca/operador de la gasolinera             | `1`            |
| `idTipoPosto`   | integer  | Tipo de punto de venta                               | `1`            |
| `idDistrito`    | integer  | ID del distrito (división administrativa)            | `11`           |
| `idsMunicipios` | integer  | ID del municipio                                     | `1105`         |
| `qtdPorPagina`  | integer  | Resultados por página (paginación)                   | `50`           |
| `pagina`        | integer  | Número de página                                     | `1`            |

### Ejemplo de solicitud

```http
GET https://precoscombustiveis.dgeg.gov.pt/api/PrecoComb/PesquisarPostos?idsTiposComb=3201&idMarca=&idTipoPosto=&idDistrito=&idsMunicipios=&qtdPorPagina=50&pagina=1
```

### Datos devueltos

```json
{
  "NomePosto": "Repsol Lisboa Centro",
  "Marca": "Repsol",
  "Distrito": "Lisboa",
  "Municipio": "Lisboa",
  "TipoCombustivel": "Gasolina Simple 95",
  "Preco": 1.789,
  "DataAtualizacao": "2026-04-23T10:00:00"
}
```

**Datos incluidos:** nombre del punto de venta, marca, distrito, municipio, tipo de combustible, precio (€/litro), fecha de actualización.

### API alternativa no oficial (basada en DGEG)

El portal **api.ptdata.org** ofrece una interfaz más amigable sobre los mismos datos DGEG:

```
GET https://api.ptdata.org/fuel
```

Filtros disponibles: tipo de combustible, distrito, municipio, marca. Devuelve resultados ordenados por precio (más barato primero). Cubre más de 3.000 gasolineras portuguesas.

---

## 🇫🇷 Francia — Ministère de l'Économie / data.economie.gouv.fr

**Portal oficial:** https://www.prix-carburants.gouv.fr  
**API de datos abiertos:** https://data.economie.gouv.fr  
**Organismo:** Ministère de l'Économie, des Finances et de la Souveraineté industrielle  
**Autenticación:** No requiere autenticación (open data)  
**Formato de respuesta:** JSON, CSV, XLS  
**Frecuencia de actualización:** Cada 10 minutos (flujo instantáneo) / Datos del día anterior (flujo diario)

### Endpoints disponibles

#### 1. Flujo instantáneo (precios en tiempo real)

```
GET https://data.economie.gouv.fr/api/explore/v2.1/catalog/datasets/prix-des-carburants-en-france-flux-instantane-v2/records
```

#### 2. Flujo diario (datos del día anterior)

```
GET https://data.economie.gouv.fr/api/explore/v2.1/catalog/datasets/prix-carburants-quotidien/records
```

#### 3. Exportación en bloque (CSV/JSON)

```
GET https://data.economie.gouv.fr/api/explore/v2.1/catalog/datasets/prix-des-carburants-en-france-flux-instantane-v2/exports/json
GET https://data.economie.gouv.fr/api/explore/v2.1/catalog/datasets/prix-des-carburants-en-france-flux-instantane-v2/exports/csv
```

### Parámetros de filtrado

| Parámetro   | Tipo     | Descripción                                        | Ejemplo                   |
|------------|----------|----------------------------------------------------|---------------------------|
| `where`     | string   | Filtro SQL-like sobre cualquier campo              | `ville="Paris"`           |
| `limit`     | integer  | Número máximo de registros a devolver              | `100`                     |
| `offset`    | integer  | Paginación: inicio del conjunto de resultados      | `0`                       |
| `order_by`  | string   | Campo por el que ordenar los resultados            | `gazole_prix asc`         |
| `select`    | string   | Selección de columnas específicas                  | `id,adresse,sp95_prix`    |

### Ejemplo de solicitud

```http
GET https://data.economie.gouv.fr/api/explore/v2.1/catalog/datasets/prix-des-carburants-en-france-flux-instantane-v2/records?where=ville=%22Paris%22&limit=50&order_by=sp95_prix%20asc
```

### Datos devueltos

Cada registro corresponde a un punto de venta y contiene todas las columnas de combustible en una sola fila:

```json
{
  "id": "75001001",
  "adresse": "1 Rue de Rivoli",
  "ville": "Paris",
  "cp": "75001",
  "latitude": 48.8600,
  "longitude": 2.3460,
  "sp95_prix": 1.899,
  "sp95_maj": "2026-04-24T08:30:00",
  "gazole_prix": 1.749,
  "gazole_maj": "2026-04-24T08:30:00",
  "e10_prix": 1.869,
  "sp98_prix": 1.969,
  "e85_prix": 0.889,
  "gplc_prix": 0.969,
  "horaires": {...},
  "services": ["Lavage", "Boutique"]
}
```

**Tipos de combustible disponibles:** SP95, SP98, Gazole (diésel), E10, E85, GPLc  

---

## 🇬🇧 Reino Unido — Fuel Finder (DESNZ)

**Portal oficial:** https://www.gov.uk/guidance/access-the-latest-fuel-prices-and-forecourt-data-via-api-or-email  
**Organismo:** Department for Energy Security and Net Zero (DESNZ)  
**Lanzamiento del servicio:** Febrero 2026  
**Autenticación:** OAuth 2.0 (Client Credentials) — requiere GOV.UK One Login  
**Formato de respuesta:** JSON (REST)  
**Frecuencia de actualización:** Precios publicados en menos de 30 minutos tras cada cambio  

> ⚠️ **Nota:** El acceso a la API requiere registro y autenticación OAuth 2.0. También se puede descargar un CSV público actualizado dos veces al día sin autenticación.

### Acceso sin autenticación (CSV público)

```
GET https://www.gov.uk/fuel-finder (descarga CSV)
```

### Acceso con API autenticada (REST + OAuth 2.0)

El servicio sigue principios REST. Una vez autenticado con las credenciales OAuth 2.0:

```
GET /sites              → Lista todos los puntos de venta (forecourts)
GET /sites/{id}         → Detalle de un punto de venta específico
GET /prices             → Precios actuales por tipo de combustible
GET /prices/{site_id}   → Precios de una gasolinera concreta
```

### Parámetros de filtrado disponibles

| Parámetro    | Descripción                                          |
|-------------|------------------------------------------------------|
| `latitude`   | Latitud del centro de búsqueda geográfica            |
| `longitude`  | Longitud del centro de búsqueda geográfica           |
| `radius`     | Radio de búsqueda en km                              |
| `fuel_type`  | Tipo de combustible (petrol, diesel, E10, etc.)      |
| `brand`      | Marca del operador (BP, Shell, Tesco, etc.)          |

### Datos devueltos

```json
{
  "site_id": "GB-12345",
  "name": "Tesco Petrol Station",
  "brand": "Tesco",
  "address": "123 High Street, London, SW1A 1AA",
  "latitude": 51.5074,
  "longitude": -0.1278,
  "amenities": ["Toilets", "Shop", "Car Wash"],
  "opening_hours": {...},
  "prices": [
    {
      "fuel_type": "E10",
      "price_pence_per_litre": 143.9,
      "updated_at": "2026-04-24T14:20:00Z"
    },
    {
      "fuel_type": "B7",
      "price_pence_per_litre": 152.9,
      "updated_at": "2026-04-24T14:20:00Z"
    }
  ]
}
```

**Datos incluidos:** dirección, operador, marca, servicios y horarios del punto de venta; precios por tipo de combustible en peniques/litro; timestamp de cada actualización de precio.

---

## 🇮🇹 Italia — MIMIT (Ministero delle Imprese e del Made in Italy)

**Portal oficial open data:** https://www.mimit.gov.it/it/open-data/elenco-dataset/carburanti-prezzi-praticati-e-anagrafica-degli-impianti  
**Organismo:** Ministero delle Imprese e del Made in Italy (MIMIT)  
**Autenticación:** No requiere autenticación (open data descargable)  
**Formato de datos originales:** CSV (descarga directa)  
**Nota:** El MIMIT no expone una REST API directa; los datos se publican como archivos CSV en abierto, que terceros convierten en APIs.

### Descarga directa de datos (CSV oficial)

```
GET https://www.mimit.gov.it/images/exportCSV/prezzo_alle_8.csv   → Precios del día (snapshot 8:00)
GET https://www.mimit.gov.it/images/exportCSV/anagrafica_impianti_attivi.csv  → Directorio de estaciones
```

### API no oficial basada en open data MIMIT

El proyecto open source **prezzi-carburante** (GitHub: marcodestefano/prezzi-carburante) expone una REST API sobre estos datos:

```
GET https://prezzi-carburante.onrender.com/api/distributori
```

#### Parámetros de filtrado

| Parámetro   | Tipo    | Descripción                                          | Ejemplo         |
|------------|---------|------------------------------------------------------|-----------------|
| `latitude`  | float   | Latitud del punto de búsqueda                        | `45.4642`       |
| `longitude` | float   | Longitud del punto de búsqueda                       | `9.1900`        |
| `distance`  | integer | Radio de búsqueda en km                              | `5`             |
| `fuel`      | string  | Tipo de combustible (`benzina`, `gasolio`, `metano`) | `benzina`       |
| `results`   | integer | Número de resultados a devolver (default: 5)         | `10`            |

#### Ejemplo de solicitud

```http
GET https://prezzi-carburante.onrender.com/api/distributori?latitude=45.14&longitude=7.007&distance=5&fuel=benzina&results=3
```

#### Datos devueltos

```json
{
  "total": 3,
  "results": {
    "1": {
      "gestore": "ENI",
      "indirizzo": "Via Roma 12, Torino",
      "prezzo": 1.759,
      "self": 1,
      "data_aggiornamento": "2026-04-24",
      "distanza_km": 1.2,
      "latitude": 45.142,
      "longitude": 7.009
    }
  }
}
```

**Datos incluidos:** nombre del operador/gestore, dirección, precio (€/litro), indicador self-service (0/1), fecha de actualización, distancia en km, coordenadas GPS.

---

---

## 🇦🇩 Andorra — Govern d'Andorra (Oficina de l'Energia i del Canvi Climàtic)

**Portal oficial:** https://sig.govern.ad/IPE/PreusCarburants  
**Organismo:** Govern d'Andorra — Ministeri de Medi Ambient, Agricultura i Sostenibilitat (Oficina de l'Energia i del Canvi Climàtic)  
**Marco legal:** Llei 27/2008, del 20 de novembre, d'impostos especials  
**Autenticación:** No requiere autenticación (open data / pública)  
**Formato de respuesta:** JSON (ArcGIS REST) / HTML (Portal IPE)  
**Frecuencia de actualización:** Tiempo real / Diaria según reporte de las estaciones  

### 1. Endpoint principal: Precios actuales (ArcGIS FeatureServer Layer 1)

El visor SIG del Govern d'Andorra expone una API REST ArcGIS con los precios vigentes en tiempo real:

```
GET https://sig.govern.ad/server/rest/services/CARBURANTS/CARBURANTS/FeatureServer/1/query?where=1=1&outFields=idIPE,NOM,Marca_importador,Parroquia,idProducte,Tipus_carburant,PREU,DataInici&outSR=4326&f=json
```

#### Parámetros recomendados

| Parámetro     | Tipo    | Descripción                                                       | Valor recomendado |
|--------------|---------|-------------------------------------------------------------------|-------------------|
| `where`      | string  | Condición de filtrado SQL (ej. `1=1` para todas las estaciones)   | `1=1`             |
| `outFields`  | string  | Columnas solicitadas                                              | `idIPE,NOM,Marca_importador,Parroquia,idProducte,Tipus_carburant,PREU,DataInici` |
| `outSR`      | integer | Sistema de referencia espacial (4326 = coordenadas GPS WGS84)     | `4326`            |
| `f`          | string  | Formato de salida                                                 | `json`            |

#### Identificadores de combustible (`idProducte`)

| `idProducte` | Denominación oficial                 | Mapeo Gasofa (`FuelType`)   |
|--------------|--------------------------------------|-----------------------------|
| `4`          | Gasolina sense plom 95 octans        | `gasolina95`                |
| `5`          | Gasolina sense plom 98 octans        | `gasolina98`                |
| `6`          | Gasoil de locomoció                  | `dieselA`                   |
| `8`          | Gasoil de locomoció millorat         | `dieselPremium`             |
| `7`          | Gasoil de calefacció domicili        | `gasoilCalefaccio`          |
| `10`         | Gasoil calefacció botiga             | `gasoilCalefaccio`          |
| `11`         | GLP                                  | `glp`                       |

#### Ejemplo de registro devuelto

```json
{
  "attributes": {
    "idIPE": 67,
    "NOM": "BP Sant Marc II",
    "Marca_importador": "BP",
    "Parroquia": "Sant Julià de Lòria",
    "idProducte": 6,
    "Tipus_carburant": "Gasoil de locomoció",
    "PREU": 1.598,
    "DataInici": 1788255000000
  },
  "geometry": {
    "rings": [
      [
        [1.487765, 42.458897],
        [1.488116, 42.458741],
        [1.488044, 42.458652]
      ]
    ]
  }
}
```

> **Cálculo de coordenadas:** Las coordenadas de la estación se obtienen calculando el centroide (media aritmética) de los vértices del polígono devuelto en `geometry.rings[0]`.

---

### 2. Endpoint de Precios Históricos (ArcGIS FeatureServer Layer 2)

El Govern d'Andorra publica también la serie histórica completa (*Històric preu carburants*) con más de 149.000 registros desde 2009:

```
GET https://sig.govern.ad/server/rest/services/CARBURANTS/CARBURANTS/FeatureServer/2/query?where=idIPE={idIPE}+AND+DataInici>={timestamp}&outFields=DataInici,idProducte,PREU&orderByFields=DataInici+ASC&returnGeometry=false&f=json
```

---

## 📊 Resumen comparativo

| País       | Organismo          | Autenticación       | Formato      | Actualización   | Filtros destacados                        |
|------------|-------------------|---------------------|--------------|-----------------|-------------------------------------------|
| 🇵🇹 Portugal | DGEG              | Sí (registro)       | JSON         | Tiempo real     | Combustible, marca, distrito, municipio   |
| 🇫🇷 Francia  | Min. Economía     | No (open data)      | JSON/CSV/XLS | Cada 10 min     | Ciudad, precio, tipo combustible, columnas|
| 🇬🇧 RU       | DESNZ             | Sí (OAuth 2.0)      | JSON (REST)  | < 30 min        | Geolocalización, marca, tipo combustible  |
| 🇮🇹 Italia   | MIMIT             | No (descarga CSV)   | CSV / JSON*  | Diario (8:00h)  | Geolocalización, tipo combustible, radio  |
| 🇦🇩 Andorra  | Govern d'Andorra  | No (open data)      | JSON (REST)  | Tiempo real     | Estación, parroquia, tipo combustible, histórico |

> *JSON disponible a través de API de terceros basada en open data oficial.

---

## 🔗 Referencias oficiales

- **Portugal DGEG:** https://precoscombustiveis.dgeg.gov.pt/apresentacao/
- **Francia data.economie.gouv.fr:** https://data.economie.gouv.fr/explore/dataset/prix-des-carburants-en-france-flux-instantane-v2/api/
- **Francia prix-carburants.gouv.fr:** https://www.prix-carburants.gouv.fr
- **Reino Unido Fuel Finder:** https://www.gov.uk/guidance/access-the-latest-fuel-prices-and-forecourt-data-via-api-or-email
- **Italia MIMIT Open Data:** https://www.mimit.gov.it/it/open-data/elenco-dataset/carburanti-prezzi-praticati-e-anagrafica-degli-impianti
- **Andorra Govern d'Andorra (SIG):** https://sig.govern.ad/IPE/PreusCarburants

