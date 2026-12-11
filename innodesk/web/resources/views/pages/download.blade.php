@extends('layouts.app')
@php
  $s = config('site');
  $breadcrumbs = [['Home', '/'], ['Download', '/download']];
  $files = $release['files'] ?? [];
  // Versioned URLs on the Cloudflare-cached download host: a new release gets a new cache key.
  $url = fn ($f) => $f ? $s['download_host'].$f['url'].'?v='.substr($f['sha256'], 0, 12) : null;
  $os = [
    'windows' => ['file' => $files['quick-exe'] ?? null, 'name' => 'Windows', 'req' => 'Windows 10 and 11, 64-bit',
                  'icon' => '<path d="M3 5.5 10.5 4.5v7H3zM11.5 4.4 21 3v8.5h-9.5zM3 12.5h7.5v7L3 18.5zM11.5 12.5H21V21l-9.5-1.4z" fill="currentColor"/>'],
    'mac' => ['file' => $files['quick-mac'] ?? null, 'name' => 'Mac', 'req' => 'macOS 11 or later, Intel and Apple silicon',
              'icon' => '<path d="M16.4 12.6c0-2.3 1.9-3.4 2-3.5-1.1-1.6-2.8-1.8-3.4-1.8-1.4-.1-2.8.9-3.5.9-.7 0-1.8-.9-3-.8-1.5 0-3 .9-3.8 2.3-1.6 2.8-.4 7 1.2 9.3.8 1.1 1.7 2.4 2.9 2.3 1.2 0 1.6-.7 3-.7s1.8.7 3 .7c1.3 0 2.1-1.1 2.8-2.3.9-1.3 1.3-2.6 1.3-2.6s-2.5-1-2.5-3.8zM14.1 5.8c.6-.8 1.1-1.8 1-2.8-.9 0-2 .6-2.7 1.4-.6.7-1.1 1.7-1 2.7 1 .1 2-.5 2.7-1.3z" fill="currentColor"/>'],
  ];
  $available = array_filter($os, fn ($o) => $o['file']);
  $primary = isset($available[$platform]) ? $platform : null;
  $onPhone = in_array($platform, ['android', 'ios'], true);
  $schema = [[
    '@type' => 'SoftwareApplication',
    'name' => 'InnoDesk Quick Support',
    'applicationCategory' => 'BusinessApplication',
    'operatingSystem' => implode(', ', array_map(fn ($o) => $o['req'], $available)) ?: 'Windows 10, Windows 11',
    'softwareVersion' => $release['version'] ?? $s['version'],
    'offers' => ['@type' => 'Offer', 'price' => '0', 'priceCurrency' => 'PKR'],
    'downloadUrl' => $url($available['windows']['file'] ?? null) ?? $s['url'].'/download',
    'publisher' => ['@id' => $s['url'].'/#org'],
  ]];
  $schema[0] = array_filter($schema[0]);
  $order = $primary ? array_merge([$primary => $available[$primary]], $available) : $available;
@endphp
@section('content')
<section class="page-hero dark grid-bg dl-hero">
  <div class="wrap">
    <nav class="crumbs" aria-label="Breadcrumb"><a href="{{ route('home') }}">Home</a><span aria-hidden="true">/</span><span aria-current="page">Download</span></nav>
    <span class="kicker light">{{ $primary ? $os[$primary]['req'] : implode(' · ', array_map(fn ($o) => $o['name'], $available)) }}</span>
    <h1>Download <span class="grad">InnoDesk Quick Support</span></h1>
    <p class="lead">One small program, no installation and no account. Open it, share your ID with Innobrains and approve the request.</p>
  </div>
</section>

<section class="section dl-section">
  <div class="wrap dl-grid">
    <article class="card dl-main" data-platform="{{ $platform }}">
      <div class="dl-head">
        <img src="/img/icon-quick-support.png" alt="" width="64" height="64">
        <div>
          <h2>InnoDesk Quick Support</h2>
          <span class="tag">For customers · Free</span>
        </div>
      </div>
      <p class="muted">Connects only to the Innobrains server and can only receive support; it cannot be used to connect to other computers.</p>

      <div class="dl-phone notice" @if (! $onPhone) hidden @endif>
        <b>You are on a phone or tablet.</b> Quick Support runs on the computer that needs help. Open
        <b>{{ preg_replace('#^https?://#', '', $s['url']) }}/download</b> on that Windows PC or Mac, or send yourself this link.
        <a class="dl-share" href="https://wa.me/?text={{ rawurlencode('InnoDesk Quick Support: '.$s['url'].'/download') }}" rel="noopener">Send link with WhatsApp</a>
      </div>

      @forelse ($order as $key => $o)
        @php $f = $o['file']; $isMain = $key === $primary; @endphp
        <div class="dl-option {{ $isMain ? 'is-main' : 'is-alt' }}" data-os="{{ $key }}">
          <a class="btn {{ $isMain ? 'btn-primary btn-xl' : 'btn-outline btn-lg' }}" href="{{ $url($f) }}" download
             data-dl-size="{{ number_format($f['size'] / 1048576, 1) }} MB" data-dl-name="InnoDesk Quick Support for {{ $o['name'] }}">
            <svg viewBox="0 0 24 24" aria-hidden="true">{!! $o['icon'] !!}</svg>
            Download for {{ $o['name'] }}
          </a>
          <span class="dl-req muted">{{ $o['req'] }} · {{ number_format($f['size'] / 1048576, 1) }} MB</span>
          <div class="dl-status" role="status" aria-live="polite" hidden>
            <span class="spinner" aria-hidden="true"></span>
            <div><b>Your download has started.</b> <span data-dl-msg></span><br>
            <small>It appears in your browser's downloads. On a slow connection it can take a few minutes. Did nothing happen? <a href="{{ $url($f) }}">Click here to download again</a> or WhatsApp us on {{ $s['phone_display'] }}.</small></div>
          </div>
        </div>
        @if ($isMain && count($order) > 1)
          <p class="dl-other muted">Need it for another computer?</p>
        @endif
      @empty
        <p class="notice">The download is being prepared. Please call or WhatsApp Innobrains on <a href="tel:{{ $s['phone_e164'] }}">{{ $s['phone_display'] }}</a>.</p>
      @endforelse

      @if (! $primary && ! $onPhone && $available)
        <p class="small muted dl-unsupported">Quick Support is available for {{ implode(' and ', array_map(fn ($o) => $o['name'], $available)) }}.</p>
      @endif

      @if ($available)
        <dl class="meta">
          <dt>Version</dt><dd>{{ $release['version'] }}@if(($release['environment'] ?? 'production') !== 'production') ({{ $release['environment'] }})@endif</dd>
          <dt>Released</dt><dd>{{ $release['built'] }}</dd>
          @foreach ($available as $o)
            <dt>{{ $o['name'] }}</dt><dd>{{ basename($o['file']['url']) }}<br><span class="hash">SHA-256 {{ $o['file']['sha256'] }}</span></dd>
          @endforeach
        </dl>
      @endif
    </article>

    <aside class="card dl-side">
      <h2>Getting help</h2>
      <ol class="num-list">
        <li><b>Open the downloaded file</b><span>On Windows it starts straight away. On a Mac, open the file and drag Quick Support to Applications or open it from there.</span></li>
        <li><b>Share your support ID</b><span>Call or WhatsApp <a href="tel:{{ $s['phone_e164'] }}">{{ $s['phone_display'] }}</a> and read out the ID.</span></li>
        <li><b>Accept the request</b><span>Check who is asking, choose permissions, press Accept.</span></li>
      </ol>
      <div class="notice dl-help" data-os="windows" @if ($primary === 'mac') hidden @endif>
        <b>If Windows says "Windows protected your PC":</b> this version is not yet code-signed, so Windows does not know the publisher. Click <em>More info</em>, check the file came from innodesk.innobrains.pk, then <em>Run anyway</em>. You can compare the SHA-256 with your file.
      </div>
      @if (isset($available['mac']))
        <div class="notice dl-help" data-os="mac" @if ($primary === 'windows') hidden @endif>
          <b>On a Mac, the first time:</b> macOS may say it cannot check the app, because this version is not yet notarised by Apple. Open <em>System Settings → Privacy &amp; Security</em>, scroll down and click <em>Open Anyway</em>. When asked, allow <em>Screen Recording</em> and <em>Accessibility</em> for InnoDesk Quick Support so the technician can see and use the screen. On an Apple silicon Mac, macOS may first offer to install Rosetta: click <em>Install</em>.
        </div>
      @endif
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
