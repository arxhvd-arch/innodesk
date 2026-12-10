@extends('layouts.app')
@php $breadcrumbs = [['Home', '/'], ['Security and privacy', '/security']]; @endphp
@section('content')
@include('partials.page-hero', [
  'crumbs' => [['Security and privacy', '/security']],
  'kicker' => 'Security and privacy',
  'heading' => 'Your computer, <span class="grad">your decision</span>',
  'lead' => 'Every InnoDesk session starts with your approval, is encrypted end to end and runs over the private Innobrains server.',
])

<section class="section">
  <div class="wrap split">
    <div>
      <span class="kicker">Consent</span>
      <h2>A device ID alone opens nothing</h2>
      <p class="muted">Anyone who knows your ID can only send a request. Your computer stays closed until you accept it on the request window.</p>
      <ul class="ticks">
        <li>You see the name the technician entered, marked as not verified</li>
        <li>You see the access type: control, view only or file transfer</li>
        <li>Requests you do not answer are declined after 60 seconds</li>
        <li>No unattended access: there is no saved password that skips approval</li>
      </ul>
    </div>
    <div class="mock-stage">@include('partials.mocks', ['mock' => 'permissions'])</div>
  </div>
</section>

<section class="section dark grid-bg">
  <div class="wrap">
    <div class="head center"><span class="kicker light">Protection</span><h2>How InnoDesk protects a session</h2></div>
    <div class="cards-3 on-dark">
      @foreach ([
        ['lock', 'End-to-end encryption', 'The two computers agree on a session key; the connection is encrypted between them. When traffic goes through the relay, the relay only forwards encrypted data.'],
        ['shield', 'Verified server identity', 'InnoDesk carries the Innobrains server\'s public key and checks it, so it cannot be redirected to an impostor server.'],
        ['network', 'Private network only', 'InnoDesk connects only to the Innobrains server. It never uses RustDesk\'s public servers and has no hidden fallback.'],
        ['unlock', 'Least privilege by default', 'Clipboard, file transfer and audio start switched off. Turn on only what the task needs, and off again at any time.'],
        ['eye', 'Always visible', 'While a session runs, a window on your screen shows who is connected and lets you disconnect immediately.'],
        ['close', 'Close to stop', 'Closing Quick Support ends any session and stops your computer accepting new requests.'],
      ] as [$icon, $title, $text])
        <article class="card dark-card">
          <span class="icon-badge on-dark"><img src="/img/icons/{{ $icon }}.svg" alt="" width="20" height="20" class="invert"></span>
          <h3>{{ $title }}</h3><p>{{ $text }}</p>
        </article>
      @endforeach
    </div>
  </div>
</section>

<section class="section">
  <div class="wrap prose-2">
    <div>
      <span class="kicker">Data</span>
      <h2>What the Innobrains server stores</h2>
    </div>
    <div>
      <p>To make your computer reachable, the server keeps your device ID, its public key and the network address it last connected from. That is all it needs to introduce two computers to each other.</p>
      <p>The server does <b>not</b> record screens, keystrokes, clipboard contents or transferred files. Session content travels encrypted between the two computers.</p>
      <p>Read more on the <a href="{{ route('legal') }}">licence and privacy page</a>.</p>
    </div>
  </div>
</section>
@endsection
