@extends('layouts.app')
@php
  $s = config('site');
  $breadcrumbs = [['Home', '/'], ['Download', '/download']];
  $f = $release['files']['quick-exe'] ?? null;
  // Versioned URL on the Cloudflare-cached download host: a new release gets a new cache key.
  $dlUrl = $f ? $s['download_host'].$f['url'].'?v='.substr($f['sha256'], 0, 12) : null;
  $schema = [[
    '@type' => 'SoftwareApplication',
    'name' => 'InnoDesk Quick Support',
    'applicationCategory' => 'BusinessApplication',
    'operatingSystem' => 'Windows 10, Windows 11',
    'softwareVersion' => $release['version'] ?? $s['version'],
    'offers' => ['@type' => 'Offer', 'price' => '0', 'priceCurrency' => 'PKR'],
    'downloadUrl' => $dlUrl ?? $s['url'].'/download',
    'fileSize' => $f ? round($f['size'] / 1048576, 1).' MB' : null,
    'publisher' => ['@id' => $s['url'].'/#org'],
  ]];
  $schema[0] = array_filter($schema[0]);
@endphp
@section('content')
<section class="page-hero dark grid-bg dl-hero">
  <div class="wrap">
    <nav class="crumbs" aria-label="Breadcrumb"><a href="{{ route('home') }}">Home</a><span aria-hidden="true">/</span><span aria-current="page">Download</span></nav>
    <span class="kicker light">Windows 10 and 11 · 64-bit</span>
    <h1>Download <span class="grad">InnoDesk Quick Support</span></h1>
    <p class="lead">One small program, no installation and no account. Open it, share your ID with Innobrains and approve the request.</p>
  </div>
</section>

<section class="section dl-section">
  <div class="wrap dl-grid">
    <article class="card dl-main">
      <div class="dl-head">
        <img src="/img/icon-quick-support.png" alt="" width="64" height="64">
        <div>
          <h2>InnoDesk Quick Support</h2>
          <span class="tag">For customers · Free</span>
        </div>
      </div>
      <p class="muted">Connects only to the Innobrains server and can only receive support; it cannot be used to connect to other computers.</p>
      @if ($f)
        <a class="btn btn-primary btn-xl" href="{{ $dlUrl }}" download data-dl-size="{{ number_format($f['size'] / 1048576, 1) }} MB">
          <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M12 4v11m0 0-4.5-4.5M12 15l4.5-4.5M5 19h14" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/></svg>
          Download for Windows
        </a>
        <div class="dl-status" role="status" aria-live="polite" hidden>
          <span class="spinner" aria-hidden="true"></span>
          <div><b>Your download has started.</b> <span data-dl-msg></span><br>
          <small>It appears in your browser's downloads (Ctrl + J). On a slow connection it can take a few minutes. Did nothing happen? <a href="{{ $dlUrl }}">Click here to download again</a> or WhatsApp us on {{ $s['phone_display'] }}.</small></div>
        </div>
        <dl class="meta">
          <dt>Version</dt><dd>{{ $release['version'] }}@if(($release['environment'] ?? 'production') !== 'production') ({{ $release['environment'] }})@endif</dd>
          <dt>File</dt><dd>{{ basename($f['url']) }}</dd>
          <dt>Size</dt><dd>{{ number_format($f['size'] / 1048576, 1) }} MB</dd>
          <dt>Released</dt><dd>{{ $release['built'] }}</dd>
          <dt>SHA-256</dt><dd class="hash">{{ $f['sha256'] }}</dd>
        </dl>
      @else
        <p class="notice">The download is being prepared. Please call or WhatsApp Innobrains on <a href="tel:{{ $s['phone_e164'] }}">{{ $s['phone_display'] }}</a>.</p>
      @endif
    </article>

    <aside class="card dl-side">
      <h2>Getting help</h2>
      <ol class="num-list">
        <li><b>Open the downloaded file</b><span>It starts straight away; nothing is installed.</span></li>
        <li><b>Share your support ID</b><span>Call or WhatsApp <a href="tel:{{ $s['phone_e164'] }}">{{ $s['phone_display'] }}</a> and read out the ID.</span></li>
        <li><b>Accept the request</b><span>Check who is asking, choose permissions, press Accept.</span></li>
      </ol>
      <div class="notice">
        <b>If Windows says "Windows protected your PC":</b> this version is not yet code-signed, so Windows does not know the publisher. Click <em>More info</em>, check the file came from innodesk.innobrains.pk, then <em>Run anyway</em>. You can compare the SHA-256 above with your file.
      </div>
    </aside>
  </div>
  <div class="wrap">
    <div class="card staff-strip">
      <span class="icon-badge"><img src="/img/icons/user.svg" alt="" width="20" height="20"></span>
      <div><h3>Innobrains staff</h3><p class="muted">The InnoDesk Support edition for technicians is on the staff download page (staff sign-in required).</p></div>
      <a class="btn btn-outline" href="/admin/downloads">Staff download</a>
    </div>
  </div>
</section>
@include('partials.faq', ['limit' => 4, 'class' => 'tint'])
@endsection
