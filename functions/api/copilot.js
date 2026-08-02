/**
 * Cloudflare Pages Function: /api/copilot
 * 
 * Serverless proxy endpoint for NVIDIA NIM API.
 * Prevents CORS preflight failures on web clients (app.gasofa.tech)
 * and protects the NVIDIA_NIM API key from being exposed to browser clients.
 */

export async function onRequestOptions() {
  return new Response(null, {
    status: 204,
    headers: {
      'Access-Control-Allow-Origin': '*',
      'Access-Control-Allow-Methods': 'GET, POST, OPTIONS',
      'Access-Control-Allow-Headers': 'Content-Type, Authorization, X-App-Token',
      'Access-Control-Max-Age': '86400',
    },
  });
}

export async function onRequestPost(context) {
  const corsHeaders = {
    'Access-Control-Allow-Origin': '*',
    'Access-Control-Allow-Methods': 'GET, POST, OPTIONS',
    'Access-Control-Allow-Headers': 'Content-Type, Authorization, X-App-Token',
  };

  try {
    const request = context.request;

    // Retrieve API key: first check request Authorization header, then Cloudflare env variable
    let apiKey = '';
    const authHeader = request.headers.get('Authorization');
    if (authHeader && authHeader.startsWith('Bearer ') && authHeader.length > 15) {
      apiKey = authHeader.substring(7).trim();
    }

    if (!apiKey && context.env && context.env.NVIDIA_NIM) {
      apiKey = context.env.NVIDIA_NIM;
    }

    if (!apiKey) {
      return new Response(JSON.stringify({ error: 'NVIDIA_NIM API key is missing' }), {
        status: 401,
        headers: {
          ...corsHeaders,
          'Content-Type': 'application/json',
        },
      });
    }

    const bodyText = await request.text();

    const nvidiaResponse = await fetch('https://integrate.api.nvidia.com/v1/chat/completions', {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        'Authorization': `Bearer ${apiKey}`,
      },
      body: bodyText,
    });

    const responseHeaders = new Headers(corsHeaders);
    const contentType = nvidiaResponse.headers.get('content-type');
    if (contentType) {
      responseHeaders.set('Content-Type', contentType);
    }

    return new Response(nvidiaResponse.body, {
      status: nvidiaResponse.status,
      headers: responseHeaders,
    });
  } catch (err) {
    return new Response(JSON.stringify({ error: err.message || 'Internal proxy error' }), {
      status: 500,
      headers: {
        ...corsHeaders,
        'Content-Type': 'application/json',
      },
    });
  }
}
