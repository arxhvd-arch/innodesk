@php
    $s = config('site');
    $canonical = $s['url'].($page['path'] === '/' ? '/' : $page['path']);
    $org = [
        '@type' => 'Organization',
        '@id' => $s['url'].'/#org',
        'name' => $s['company'],
        'url' => $s['company_url'],
        'logo' => $s['url'].'/img/favicon-180.png',
        'contactPoint' => [[
            '@type' => 'ContactPoint',
            'telephone' => $s['phone_e164'],
            'contactType' => 'technical support',
            'areaServed' => 'PK',
            'availableLanguage' => ['English', 'Urdu'],
        ]],
    ];
    $graph = [
        $org,
        [
            '@type' => 'WebSite',
            '@id' => $s['url'].'/#website',
            'url' => $s['url'].'/',
            'name' => $s['name'],
            'publisher' => ['@id' => $s['url'].'/#org'],
            'inLanguage' => 'en',
        ],
        [
            '@type' => 'WebPage',
            '@id' => $canonical.'#webpage',
            'url' => $canonical,
            'name' => $page['title'],
            'description' => $page['description'],
            'isPartOf' => ['@id' => $s['url'].'/#website'],
            'inLanguage' => 'en',
        ],
    ];
    if (! empty($breadcrumbs ?? null)) {
        $items = [];
        foreach ($breadcrumbs as $i => [$label, $url]) {
            $items[] = ['@type' => 'ListItem', 'position' => $i + 1, 'name' => $label, 'item' => $s['url'].$url];
        }
        $graph[] = ['@type' => 'BreadcrumbList', 'itemListElement' => $items];
    }
    foreach (($schema ?? []) as $extra) { $graph[] = $extra; }
@endphp
<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>{{ $page['title'] }}</title>
<meta name="description" content="{{ $page['description'] }}">
<link rel="canonical" href="{{ $canonical }}">
<meta name="robots" content="{{ $robots ?? 'index, follow, max-image-preview:large' }}">
<meta name="theme-color" content="#14213D">
<meta property="og:type" content="website">
<meta property="og:site_name" content="{{ $s['name'] }}">
<meta property="og:locale" content="{{ $s['locale'] }}">
<meta property="og:title" content="{{ $page['title'] }}">
<meta property="og:description" content="{{ $page['description'] }}">
<meta property="og:url" content="{{ $canonical }}">
<meta property="og:image" content="{{ $s['url'] }}/img/og.png">
<meta property="og:image:width" content="1200">
<meta property="og:image:height" content="630">
<meta name="twitter:card" content="summary_large_image">
<meta name="twitter:title" content="{{ $page['title'] }}">
<meta name="twitter:description" content="{{ $page['description'] }}">
<meta name="twitter:image" content="{{ $s['url'] }}/img/og.png">
<link rel="icon" href="/img/favicon.svg" type="image/svg+xml">
<link rel="icon" href="/img/favicon-32.png" sizes="32x32">
<link rel="apple-touch-icon" href="/img/favicon-180.png">
<link rel="alternate" type="text/markdown" href="/llms.txt" title="llms.txt">
<link rel="preload" href="/fonts/PlusJakartaSans-var.woff2" as="font" type="font/woff2" crossorigin>
<link rel="preload" href="/fonts/Inter-var.woff2" as="font" type="font/woff2" crossorigin>
<link rel="stylesheet" href="/fonts/fonts.css">
<link rel="stylesheet" href="/css/site.css?v={{ filemtime(public_path('css/site.css')) }}">
<script type="application/ld+json">{!! json_encode(['@context' => 'https://schema.org', '@graph' => $graph], JSON_UNESCAPED_SLASHES | JSON_UNESCAPED_UNICODE) !!}</script>
</head>
<body class="page-{{ $page['name'] }}">
<a class="skip" href="#main">Skip to content</a>

<div class="topbar" role="note">
  <div class="wrap">
    <span class="pill-new">FREE</span>
    <span>InnoDesk Quick Support is free for every Innobrains customer.</span>
    <a href="{{ route('download') }}">Download Quick Support <span aria-hidden="true">→</span></a>
  </div>
</div>

@include('partials.header')

<main id="main">
@yield('content')
</main>

@include('partials.footer')

<a class="wa-float" href="{{ $s['whatsapp'] }}" rel="noopener" aria-label="WhatsApp Innobrains support">
  <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M12 3a9 9 0 0 0-7.7 13.6L3 21l4.5-1.2A9 9 0 1 0 12 3Z" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linejoin="round"/><path d="M9 8.6c.2-.5.5-.5.8-.5h.5c.2 0 .4.1.5.4l.7 1.6c.1.2 0 .5-.1.6l-.5.6c-.1.2-.1.4 0 .5.6 1 1.4 1.8 2.4 2.3.2.1.4.1.5 0l.6-.6c.2-.2.4-.2.6-.1l1.6.7c.3.1.4.3.4.5v.5c0 .4-.2.7-.6.9-.5.3-1.4.5-2.6.1-2.2-.8-4-2.6-4.8-4.8-.4-1.3-.2-2.2.0-2.8Z" fill="currentColor"/></svg>
</a>
<script src="/js/site.js?v={{ filemtime(public_path('js/site.js')) }}" defer></script>
</body>
</html>
