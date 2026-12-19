fetch("https://geoportalgasolineras.es/geoportal/rest/getMunicipios", {
  "headers": {
    "accept": "application/json, text/plain, */*",
    "accept-language": "es-ES,es;q=0.8",
    "cache-control": "no-cache",
    "content-type": "application/x-www-form-urlencoded",
    "pragma": "no-cache"
  },
  "referrer": "https://geoportalgasolineras.es/geoportal-instalaciones/Inicio",
  "body": "idProvincia=08",
  "method": "POST",
  "mode": "cors",
  "credentials": "include"
});
fetch("https://geoportalgasolineras.es/geoportal/rest/busquedaEstaciones", {
  "headers": {
    "accept": "application/json, text/plain, */*",
    "accept-language": "es-ES,es;q=0.8",
    "cache-control": "no-cache",
    "content-type": "application/json; charset=UTF-8",
    "pragma": "no-cache"
  },
  "referrer": "https://geoportalgasolineras.es/geoportal-instalaciones/Inicio",
  "body": "{\"tipoEstacion\":\"EESS\",\"idProvincia\":\"08\",\"idMunicipio\":\"\",\"idProducto\":\"1\",\"rotulo\":\"\",\"eessEconomicas\":false,\"conPlanesDescuento\":false,\"horarioInicial\":\"\",\"horarioFinal\":\"\",\"calle\":\"\",\"numero\":\"\",\"codPostal\":\"\",\"tipoVenta\":\"P\",\"tipoServicio\":null,\"idOperador\":\"\",\"nombrePlan\":\"\",\"idTipoDestinatario\":null,\"x0\":\"\",\"y0\":\"\",\"x1\":\"\",\"y1\":\"\"}",
  "method": "POST",
  "mode": "cors",
  "credentials": "include"
});
fetch("https://geoportalgasolineras.es/geoportal/rest/2354/busquedaEstacion", {
  "headers": {
    "accept": "application/json, text/plain, */*",
    "accept-language": "es-ES,es;q=0.8",
    "cache-control": "no-cache",
    "pragma": "no-cache"
  },
  "referrer": "https://geoportalgasolineras.es/geoportal-instalaciones/Inicio",
  "body": null,
  "method": "GET",
  "mode": "cors",
  "credentials": "include"
});
fetch("https://geoportalgasolineras.es/geoportal/rest/1639/busquedaEstacionPrecio", {
  "headers": {
    "accept": "application/json, text/plain, */*",
    "accept-language": "es-ES,es;q=0.8",
    "cache-control": "no-cache",
    "pragma": "no-cache"
  },
  "referrer": "https://geoportalgasolineras.es/geoportal-instalaciones/Inicio",
  "body": null,
  "method": "GET",
  "mode": "cors",
  "credentials": "include"
});
fetch("https://geoportalgasolineras.es/geoportal/rest/1639/planesDescuentoEstacion", {
  "headers": {
    "accept": "application/json, text/plain, */*",
    "accept-language": "es-ES,es;q=0.8",
    "cache-control": "no-cache",
    "pragma": "no-cache"
  },
  "referrer": "https://geoportalgasolineras.es/geoportal-instalaciones/Inicio",
  "body": null,
  "method": "GET",
  "mode": "cors",
  "credentials": "include"
});

fetch("https://geoportalgasolineras.es/geoportal/rest/busquedaEstacionesMapa", {
  "headers": {
    "accept": "application/json, text/plain, */*",
    "accept-language": "es-ES,es;q=0.8",
    "cache-control": "no-cache",
    "content-type": "application/json; charset=UTF-8",
    "pragma": "no-cache"
  },
  "referrer": "https://geoportalgasolineras.es/geoportal-instalaciones/Inicio",
  "body": "{\"tipoEstacion\":\"EESS\",\"idProvincia\":null,\"idMunicipio\":null,\"idProducto\":null,\"rotulo\":\"\",\"eessEconomicas\":false,\"conPlanesDescuento\":false,\"horarioInicial\":\"\",\"horarioFinal\":\"\",\"calle\":\"\",\"numero\":\"\",\"codPostal\":\"\",\"tipoVenta\":null,\"tipoServicio\":null,\"idOperador\":null,\"nombrePlan\":\"\",\"idTipoDestinatario\":null,\"x0\":2.007921661315918,\"y0\":41.30112184118652,\"x1\":2.023800338684082,\"y1\":41.323266158813475}",
  "method": "POST",
  "mode": "cors",
  "credentials": "include"
});
fetch("https://geoportalgasolineras.es/geoportal/rest/busquedaEstacionesInfo", {
  "headers": {
    "accept": "application/json, text/plain, */*",
    "accept-language": "es-ES,es;q=0.8",
    "cache-control": "no-cache",
    "content-type": "application/json; charset=UTF-8",
    "pragma": "no-cache"
  },
  "referrer": "https://geoportalgasolineras.es/geoportal-instalaciones/Inicio",
  "body": "{\"x0\":2.007921661315918,\"y0\":41.30112184118652,\"x1\":2.023800338684082,\"y1\":41.323266158813475,\"tipoEstacion\":\"EESS\"}",
  "method": "POST",
  "mode": "cors",
  "credentials": "include"
});