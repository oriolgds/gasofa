export async function onRequest(context) {
  const url = new URL(context.request.url);

  // Redirigir únicamente cuando se accede desde gasofa.pages.dev
  if (url.hostname === 'gasofa.pages.dev' || url.hostname.endsWith('.pages.dev')) {
    url.hostname = 'gasofa.tech';
    return Response.redirect(url.toString(), 301);
  }

  // Si se accede desde gasofa.tech, servir la web normalmente
  return context.next();
}
