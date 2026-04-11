# Caché de histórico de precios en Isar

Este documento explica cómo funciona la caché del historial de precios en Gasofa, usando [Isar](https://isar.dev/) como base de datos local.

---

## Por qué se cachea el histórico

Los datos de precios históricos publicados por el Ministerio de Industria son **inmutables**: el precio del Gasóleo A en la estación X el 5 de marzo de 2025 nunca va a cambiar. Esto hace que los históricos sean candidatos perfectos para una caché agresiva.

La única excepción son los **últimos 2 días**, donde el Ministerio puede no haber publicado aún los datos del día anterior. La caché trata estos días como potencialmente incompletos y los descarta para permitir que se re-intente la descarga.

---

## Entidad de caché: `HistoricalPriceEntity`

Cada registro en Isar representa un día + estación + precios de todos los combustibles disponibles ese día.

```dart
@collection
class HistoricalPriceEntity {
  Id id = Isar.autoIncrement;

  @Index()
  late String stationId;       // IDEESS de la estación
  late DateTime date;          // Fecha normalizada a medianoche

  double? priceGasolina95;
  double? priceGasolina98;
  double? priceDieselA;
  double? priceDieselB;
  double? priceDieselPremium;
  double? priceGlp;
  double? priceGnc;

  // Índice único compuesto: garantiza que no haya duplicados por (estación, día)
  @Index(unique: true, replace: true, composite: [CompositeIndex('date')])
  late String stationIdWithDate;  // "${stationId}_YYYY-MM-DD"
}
```

El índice `stationIdWithDate` con `replace: true` hace que guardar el mismo `(stationId, date)` dos veces simplemente sobreescriba el registro existente, evitando duplicados de forma automática.

---

## Flujo de trabajo del servicio

Cuando el widget de gráfico pide los precios de una estación para un rango de fechas, el servicio sigue estos pasos:

```
getPrices(station, startDate, endDate)
│
├─ 1. Cargar registros existentes de Isar para (stationId, startDate..endDate)
│
├─ 2. Descartar registros vacíos de los últimos 2 días
│      (por si el Ministerio aún no publicó los datos)
│
├─ 3. Calcular fechas faltantes: fechas del rango SIN registro en Isar
│
├─ 4. Resolver idMunicipio (del modelo o del MunicipalityService como fallback)
│
├─ 5. Para cada (fecha faltante × tipo de combustible de la estación):
│      └─ GET /EstacionesTerrestresByMunicipioProductoPrecio
│              /{idMunicipio}/{idProducto}/{DD-MM-YYYY}
│         (máximo 15 peticiones en paralelo)
│
├─ 6. Fusionar respuestas en memoria:
│      - Para CADA estación devuelta en la respuesta (no solo la consultada):
│          Crear/actualizar HistoricalPriceEntity con el precio de ese combustible
│
├─ 7. Guardar todo en Isar en un solo batch (incluye otras estaciones del municipio)
│
└─ 8. Devolver los registros de la estación consultada, ordenados por fecha
```

---

## Caché cruzada entre estaciones del mismo municipio

Esta es la optimización más importante.

La API del Ministerio no filtra por estación: cuando pides los precios del municipio `2890` para Gasolina 95 el `10-03-2025`, te devuelve **todas las estaciones** de ese municipio ese día. En vez de descartar esa información y guardar solo la estación objetivo, el servicio persiste los precios de **todas** las estaciones devueltas.

**Resultado**: si el usuario consulta el historial de la estación B después de haber consultado la estación A (siendo A y B del mismo municipio), todos los datos ya están en Isar y la segunda carga es instantánea, sin ninguna petición de red.

```
Usuario consulta estación A (municipio M):
  → Descarga: M × G95 × enero, M × G95 × febrero, ...
  → Isar guarda: A, B, C, D, E (todas las estaciones de M) para esas fechas

Usuario consulta estación B (mismo municipio M):
  → Isar ya tiene todos los datos de B
  → 0 peticiones de red
```

---

## Escalado de peticiones de red

Para un rango de fechas con `N` días y `K` tipos de combustible en la estación:

| Escenario | Peticiones | Con 15 workers |
|---|---|---|
| 1 semana, 2 combustibles | 14 | ~1 batch |
| 1 mes, 2 combustibles | 60 | ~4 batches |
| 3 meses, 4 combustibles | 360 | ~24 batches |
| 1 año, 4 combustibles | 1.460 | ~98 batches |

Cada "batch" ejecuta hasta 15 peticiones en paralelo. El tiempo real depende de la latencia de la API del Ministerio (~200–500 ms por petición en condiciones normales).

**Importante**: estas peticiones solo se hacen una vez. En consultas posteriores del mismo rango (o de subrangos), todos los datos ya están en Isar.

---

## Registros vacíos como marcadores de "ya intentado"

Cuando la API devuelve una respuesta vacía para una fecha (la estación no tenía precio ese día), el servicio crea igualmente un `HistoricalPriceEntity` con todos los precios a `null` para esa (estación, fecha). Esto actúa como un marcador que le dice al servicio "ya intentamos cargar esta fecha y no había datos, no hace falta volver a pedir".

Sin este mecanismo, cada apertura del gráfico volvería a intentar descargar fechas que nunca van a tener datos.

---

## Persistencia entre sesiones

Isar persiste los datos en disco (`applicationSupportDirectory`). Al cerrar y volver a abrir la app, todos los históricos descargados siguen disponibles. El usuario solo paga el coste de la descarga inicial; todas las siguientes aperturas son instantáneas para los rangos ya consultados.

---

## Resolución del `idMunicipio`

El endpoint histórico requiere el ID numérico del municipio, no su nombre. Este valor (`IDMunicipio`) se almacena en el modelo `GasStation` cuando se descarguen los datos de estaciones de la API actual del Ministerio.

Para estaciones en la caché local que aún no tengan este campo (migración desde versiones anteriores), el `MunicipalityService` lo resuelve automáticamente:

1. Obtiene el código de provincia a partir del nombre mediante el mapa `provincesCodes` en `constants.dart`.
2. Llama a `/Listados/MunicipiosPorProvincia/{idProvincia}` para obtener todos los municipios de esa provincia.
3. Hace una búsqueda fuzzy por nombre (insensible a mayúsculas y acentos).
4. Cachea el resultado en memoria para el resto de la sesión.
