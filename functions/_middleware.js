export async function onRequest(context) {
  const url = new URL(context.request.url);

  // Redirigir únicamente las peticiones destinadas a gasofa.pages.dev hacia gasofa.tech
  if (url.hostname === 'gasofa.pages.dev' || url.hostname.endsWith('.pages.dev')) {
    url.hostname = 'gasofa.tech';
    return Response.redirect(url.toString(), 301);
  }

  // Para gasofa.tech, continuar normalmente sin redirigir
  return context.next();
}
