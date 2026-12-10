@extends('layouts.app')
@php
  $robots = 'noindex, nofollow';
  $files = $release['files'] ?? [];
@endphp
@section('content')
@include('partials.page-hero', [
  'crumbs' => [['Staff download', '/staff/']],
  'kicker' => 'Innobrains staff only',
  'heading' => 'InnoDesk <span class="grad">Support</span>',
  'lead' => 'The technician edition: connect to customers who approve the session, transfer files and keep recent devices. Do not share these files or this page with customers.',
])
<section class="section dl-section" style="padding-top:48px">
  <div class="wrap cards-2">
    @foreach ([['support-msi', 'Installer (MSI)', 'Recommended', 'Installs InnoDesk Support for all users with a Start menu entry and uninstaller. Needs administrator approval.', 'btn-primary'],
               ['support-exe', 'Portable', 'No installation', 'Runs without installing. It can install itself later from its own window.', 'btn-outline']] as [$key, $title, $tag, $text, $btn])
      <article class="card dl-main">
        <div class="dl-head">
          <img src="/img/icon-support.png" alt="" width="64" height="64">
          <div><h2>{{ $title }}</h2><span class="tag">{{ $tag }}</span></div>
        </div>
        <p class="muted">{{ $text }}</p>
        @if ($f = $files[$key] ?? null)
          <a class="btn {{ $btn }} btn-lg" href="{{ $f['url'] }}" download>Download {{ basename($f['url']) }}</a>
          <dl class="meta">
            <dt>Version</dt><dd>{{ $release['version'] }}</dd>
            <dt>Size</dt><dd>{{ number_format($f['size'] / 1048576, 1) }} MB</dd>
            <dt>Built</dt><dd>{{ $release['built'] }}</dd>
            <dt>SHA-256</dt><dd class="hash">{{ $f['sha256'] }}</dd>
          </dl>
        @else
          <p class="notice">Not uploaded yet.</p>
        @endif
      </article>
    @endforeach
  </div>
</section>
@endsection
