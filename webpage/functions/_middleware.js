export async function onRequest(context) {
  const url = new URL(context.request.url);

  // Redirigir únicamente cuando se accede desde gasofa.pages.dev
  if (url.hostname === 'gasofa.pages.dev' || url.hostname.endsWith('.pages.dev')) {
    url.hostname = 'gasofa.tech';
    return Response.redirect(url.toString(), 301);
  }

  // Si se accede desde gasofa.tech, servir la web normalmente
  const response = await context.next();

  if (url.pathname === '/' || url.pathname === '/index.html') {
    const headers = new Headers(response.headers);
    headers.append('Link', '</.well-known/api-catalog>; rel="api-catalog"');
    return new Response(response.body, {
      status: response.status,
      statusText: response.statusText,
      headers: headers,
    });
  }

  return response;
}
