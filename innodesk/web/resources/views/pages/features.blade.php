@extends('layouts.app')
@php $breadcrumbs = [['Home', '/'], ['Features', '/features']]; @endphp
@section('content')
@include('partials.page-hero', [
  'crumbs' => [['Features', '/features']],
  'kicker' => 'Features',
  'heading' => 'Everything a support session <span class="grad">needs</span>',
  'lead' => 'InnoDesk is built on the open-source RustDesk engine and configured for Innobrains: private server, consent first, nothing to set up.',
])

<section class="section">
  <div class="wrap">
    @foreach ([
      ['Remote control', 'Your technician sees your screen and, if you allow it, uses the mouse and keyboard to fix the problem while you watch.', ['Full mouse and keyboard control, only when you allow it', 'Multiple monitors: switch between your screens', 'Fit to window or original size for small details'], 'shot', 'shot-support-home-light.png'],
      ['View only', 'Sometimes seeing is enough. In view-only mode the technician watches your screen and guides you, without controlling anything.', ['Chosen by the technician before connecting', 'Mouse and keyboard stay with you', 'Ideal for training and showing how a task is done'], 'mock', 'permissions'],
      ['File transfer', 'Send logs, backups and installers between the two computers, in both directions, when you switch on the file transfer permission.', ['Upload and download with progress', 'Off by default on every session', 'Files are never opened or run automatically'], 'mock', 'transfer'],
      ['Chat and session controls', 'Type to each other during the session, and end it from the session window on your screen at any time.', ['Chat inside the session', 'Visible session window with Disconnect', 'Permissions can be changed mid-session'], 'mock', 'chat'],
      ['Works on any connection', 'InnoDesk connects directly between the two computers when the network allows it and through the Innobrains relay when it does not, adapting image quality to the connection.', ['Direct peer-to-peer when possible', 'Automatic relay fallback', 'Adaptive image quality'], 'mock', 'connection'],
    ] as [$title, $text, $points, $kind, $media])
      <div class="split feature-row @if($loop->even) reverse @endif">
        <div>
          <span class="kicker">{{ sprintf('%02d', $loop->iteration) }}</span>
          <h2>{{ $title }}</h2>
          <p class="muted">{{ $text }}</p>
          <ul class="ticks">@foreach($points as $pt)<li>{{ $pt }}</li>@endforeach</ul>
        </div>
        <div class="feature-media">
          @if ($kind === 'shot')
            <div class="shot-frame"><img src="/img/{{ $media }}" alt="InnoDesk Support app" width="1000" height="660" loading="lazy"></div>
          @else
            <div class="mock-stage">@include('partials.mocks', ['mock' => $media])</div>
          @endif
        </div>
      </div>
    @endforeach
  </div>
</section>

<section class="section tint">
  <div class="wrap">
    <div class="head center"><span class="kicker">Two editions</span><h2>One for customers, one for our team</h2></div>
    <div class="cards-2">
      <article class="card edition">
        <img src="/img/icon-quick-support.png" alt="" width="56" height="56">
        <h3>InnoDesk Quick Support</h3>
        <p class="muted">For Innobrains customers. Runs without installation, needs no account and can only receive support. It cannot be used to connect to other computers.</p>
        <a class="btn btn-primary" href="{{ route('download') }}">Download</a>
      </article>
      <article class="card edition">
        <img src="/img/icon-support.png" alt="" width="56" height="56">
        <h3>InnoDesk Support</h3>
        <p class="muted">For Innobrains technicians. Connects to customers who approve the session, with recent devices, file transfer and view-only mode.</p>
        <a class="btn btn-outline" href="/admin/downloads">Staff download</a>
      </article>
    </div>
  </div>
</section>
@endsection
