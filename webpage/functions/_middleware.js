export async function onRequest(context) {
  const url = new URL(context.request.url);

  // Redirigir únicamente cuando se accede desde gasofa.pages.dev
  if (url.hostname === 'gasofa.pages.dev' || url.hostname.endsWith('.pages.dev')) {
    url.hostname = 'gasofa.tech';
    return Response.redirect(url.toString(), 301);
  }

  const response = await context.next();
  const acceptHeader = context.request.headers.get('accept') || '';
  const contentType = response.headers.get('content-type') || '';
  const isHtml = contentType.includes('text/html') || url.pathname.endsWith('.html') || url.pathname === '/';

  // Handle Accept: text/markdown content negotiation for HTML pages
  if (isHtml && acceptHeader.includes('text/markdown')) {
    const htmlText = await response.text();
    const markdownText = htmlToMarkdown(htmlText);
    const tokenCount = Math.max(1, Math.ceil(markdownText.length / 4));

    const headers = new Headers(response.headers);
    headers.set('Content-Type', 'text/markdown; charset=utf-8');
    headers.set('x-markdown-tokens', tokenCount.toString());
    headers.append('Vary', 'Accept');

    if (url.pathname === '/' || url.pathname === '/index.html') {
      headers.append('Link', '</.well-known/api-catalog>; rel="api-catalog"');
    }

    return new Response(markdownText, {
      status: response.status,
      statusText: response.statusText,
      headers: headers,
    });
  }

  // Standard HTML response
  if (url.pathname === '/' || url.pathname === '/index.html') {
    const headers = new Headers(response.headers);
    headers.append('Link', '</.well-known/api-catalog>; rel="api-catalog"');
    headers.append('Vary', 'Accept');
    return new Response(response.body, {
      status: response.status,
      statusText: response.statusText,
      headers: headers,
    });
  }

  return response;
}

function htmlToMarkdown(html) {
  if (!html) return '';

  let title = '';
  const titleMatch = html.match(/<title[^>]*>([\s\S]*?)<\/title>/i);
  if (titleMatch) {
    title = decodeHTMLEntities(titleMatch[1].trim());
  }

  let clean = html
    .replace(/<script[\s\S]*?<\/script>/gi, '')
    .replace(/<style[\s\S]*?<\/style>/gi, '')
    .replace(/<svg[\s\S]*?<\/svg>/gi, '')
    .replace(/<noscript[\s\S]*?<\/noscript>/gi, '');

  clean = clean.replace(/<h1[^>]*>([\s\S]*?)<\/h1>/gi, (_, content) => `\n\n# ${cleanInline(content)}\n\n`);
  clean = clean.replace(/<h2[^>]*>([\s\S]*?)<\/h2>/gi, (_, content) => `\n\n## ${cleanInline(content)}\n\n`);
  clean = clean.replace(/<h3[^>]*>([\s\S]*?)<\/h3>/gi, (_, content) => `\n\n### ${cleanInline(content)}\n\n`);
  clean = clean.replace(/<h4[^>]*>([\s\S]*?)<\/h4>/gi, (_, content) => `\n\n#### ${cleanInline(content)}\n\n`);
  clean = clean.replace(/<h5[^>]*>([\s\S]*?)<\/h5>/gi, (_, content) => `\n\n##### ${cleanInline(content)}\n\n`);
  clean = clean.replace(/<h6[^>]*>([\s\S]*?)<\/h6>/gi, (_, content) => `\n\n###### ${cleanInline(content)}\n\n`);

  clean = clean.replace(/<a\s+[^>]*href=["']([^"']+)["'][^>]*>([\s\S]*?)<\/a>/gi, (_, href, text) => {
    const linkText = cleanInline(text);
    if (!linkText) return '';
    return `[${linkText}](${href})`;
  });

  clean = clean.replace(/<img\s+[^>]*alt=["']([^"']*)["'][^>]*src=["']([^"']+)["'][^>]*>/gi, '![$1]($2)');
  clean = clean.replace(/<img\s+[^>]*src=["']([^"']+)["'][^>]*alt=["']([^"']*)["'][^>]*>/gi, '![$2]($1)');

  clean = clean.replace(/<li[^>]*>([\s\S]*?)<\/li>/gi, (_, content) => `\n- ${cleanInline(content)}`);
  clean = clean.replace(/<p[^>]*>([\s\S]*?)<\/p>/gi, (_, content) => `\n\n${cleanInline(content)}\n\n`);
  clean = clean.replace(/<br\s*\/?>/gi, '\n');
  clean = clean.replace(/<blockquote[^>]*>([\s\S]*?)<\/blockquote>/gi, (_, content) => `\n\n> ${cleanInline(content)}\n\n`);

  clean = clean.replace(/<[^>]+>/g, ' ');
  clean = decodeHTMLEntities(clean);

  const lines = clean.split('\n').map(l => l.trim()).filter(Boolean);
  let md = lines.join('\n\n');

  if (title && !md.startsWith('# ')) {
    md = `# ${title}\n\n${md}`;
  }

  return md;
}

function cleanInline(str) {
  return str
    .replace(/<strong[^>]*>([\s\S]*?)<\/strong>/gi, '**$1**')
    .replace(/<b[^>]*>([\s\S]*?)<\/b>/gi, '**$1**')
    .replace(/<em[^>]*>([\s\S]*?)<\/em>/gi, '*$1*')
    .replace(/<i[^>]*>([\s\S]*?)<\/i>/gi, '*$1*')
    .replace(/<code[^>]*>([\s\S]*?)<\/code>/gi, '`$1`')
    .replace(/<[^>]+>/g, '')
    .replace(/\s+/g, ' ')
    .trim();
}

function decodeHTMLEntities(text) {
  return text
    .replace(/&amp;/g, '&')
    .replace(/&lt;/g, '<')
    .replace(/&gt;/g, '>')
    .replace(/&quot;/g, '"')
    .replace(/&#39;/g, "'")
    .replace(/&nbsp;/g, ' ');
}
