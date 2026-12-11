@extends('layouts.app')
@php
  $s = config('site');
  $schema = [[
    '@type' => 'SoftwareApplication',
    'name' => 'InnoDesk Quick Support',
    'applicationCategory' => 'BusinessApplication',
    'applicationSubCategory' => 'Remote support',
    'operatingSystem' => $s['has_mac'] ? 'Windows 10, Windows 11, macOS 11+' : 'Windows 10, Windows 11',
    'softwareVersion' => $s['version'],
    'offers' => ['@type' => 'Offer', 'price' => '0', 'priceCurrency' => 'PKR'],
    'downloadUrl' => $s['url'].'/download',
    'publisher' => ['@id' => $s['url'].'/#org'],
    'description' => $page['description'],
  ]];
@endphp

@section('content')
<section class="hero dark">
  <div class="wrap hero-grid">
    <div class="hero-copy">
      <div class="chips">
        <span class="chip"><span class="dot"></span>Remote support by Innobrains</span>
        <span class="chip chip-outline">Private and encrypted</span>
      </div>
      <h1>Expert help, <span class="grad">right on your screen.</span></h1>
      <p class="lead">InnoDesk connects your computer to the Innobrains support team over our own private network. Share your ID, approve the request and watch the problem get fixed.</p>
      <div class="actions">
        <a class="btn btn-primary btn-lg" href="{{ route('download') }}">
          <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M12 4v11m0 0-4.5-4.5M12 15l4.5-4.5M5 19h14" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/></svg>
          Download Quick Support
        </a>
        <a class="btn btn-ghost-light btn-lg" href="{{ route('how') }}">See how it works</a>
      </div>
      <p class="hero-alt">Prefer to talk first? <a href="{{ $s['whatsapp'] }}" rel="noopener">WhatsApp us</a> or call <a href="tel:{{ $s['phone_e164'] }}">{{ $s['phone_display'] }}</a></p>
    </div>
    @include('partials.mocks', ['mock' => 'hero'])
  </div>
  <div class="wrap">
    <ul class="facts">
      <li><b class="num">9-digit</b><span>support ID: all a technician needs to ask</span></li>
      <li><b>Approval</b><span>required from you for every session</span></li>
      <li><b class="num">60 sec</b><span>until an unanswered request is declined</span></li>
      <li><b>0 setup</b><span>no installation, no account, no settings</span></li>
    </ul>
  </div>
</section>

<section class="section">
  <div class="wrap">
    <div class="head center">
      <span class="kicker">Built for Innobrains software</span>
      <h2>Which Innobrains product do you use?</h2>
      <p>The same InnoDesk gets you help with all of them. Pick yours to see what our technicians usually sort out remotely.</p>
    </div>
    <div class="tabs" data-tabs>
      <div class="tab-list" role="tablist">
        @foreach ($s['products'] as $slug => $p)
          <button role="tab" id="tab-{{ $slug }}" aria-controls="panel-{{ $slug }}" aria-selected="{{ $loop->first ? 'true' : 'false' }}" @class(['tab', 'active' => $loop->first])>{{ $p['name'] }}</button>
        @endforeach
      </div>
      @foreach ($s['products'] as $slug => $p)
        <div class="tab-panel" role="tabpanel" id="panel-{{ $slug }}" aria-labelledby="tab-{{ $slug }}" @if(!$loop->first) hidden @endif>
          <div class="split">
            <div>
              <span class="eyebrow">{{ strtoupper($p['kind']) }}</span>
              <h3 class="h-lg">{{ $p['name'] }} support, on your screen</h3>
              <p class="muted">{{ $p['summary'] }} When something needs fixing, an Innobrains technician connects with your permission and solves it with you watching.</p>
              <ul class="ticks">
                @foreach ($p['help'] as $h)<li>{{ $h }}</li>@endforeach
              </ul>
              <div class="actions">
                <a class="btn btn-primary" href="{{ route('download') }}">Get Quick Support</a>
                <a class="link-arrow" href="{{ route('product', $slug) }}">{{ $p['name'] }} remote support <span aria-hidden="true">→</span></a>
              </div>
            </div>
            <div class="shot-frame">
              <img src="/img/shot-support-home-light.png" alt="InnoDesk Support app used by Innobrains technicians" width="1000" height="660" loading="lazy">
              <div class="float-card fc-note"><b>Live help</b><small>Share your ID, we connect</small></div>
            </div>
          </div>
        </div>
      @endforeach
    </div>
  </div>
</section>

<section class="section dark grid-bg">
  <div class="wrap split">
    <div>
      <span class="kicker light">Consent first</span>
      <h2>Nothing is shared until <span class="grad">you say yes.</span></h2>
      <p class="lead-sm">When a technician asks to connect, InnoDesk shows you who is asking and what they want to do. You choose the permissions, then accept or decline.</p>
      <ul class="ticks light">
        <li>Every session needs your approval; an ID alone opens nothing</li>
        <li>Clipboard, file transfer and audio start switched off</li>
        <li>A session window stays visible with a Disconnect button</li>
        <li>Names typed by the requester are marked as not verified</li>
      </ul>
      <a class="btn btn-primary" href="{{ route('security') }}">Security and privacy <span aria-hidden="true">→</span></a>
    </div>
    @include('partials.mocks', ['mock' => 'permissions'])
  </div>
</section>

<section class="section">
  <div class="wrap">
    <div class="head center">
      <span class="kicker">Common problems</span>
      <h2>What do you need help with?</h2>
      <p>Tell us on WhatsApp, open Quick Support, and a technician takes it from there.</p>
    </div>
    <div class="cards-3">
      @foreach ([
        ['download', 'Printer or scanner not working', 'Receipt printers, barcode scanners and cash drawers, set up and tested with you.'],
        ['refresh', 'Installing or updating software', 'New PC, new counter or a new version: installed and checked on your screen.'],
        ['folder', 'Moving to a new computer', 'Your data and settings moved across while you watch.'],
        ['warning', 'An error message appeared', 'Show us the error live instead of describing it on the phone.'],
        ['user', 'Training a new staff member', 'We walk them through tasks on their own screen while they follow along.'],
        ['settings', 'Something just looks wrong', 'Reports, settings or totals that do not add up, checked together.'],
      ] as [$icon, $title, $text])
        <article class="card problem">
          <span class="icon-badge"><img src="/img/icons/{{ $icon }}.svg" alt="" width="20" height="20"></span>
          <h3>{{ $title }}</h3>
          <p>{{ $text }}</p>
          <a class="link-arrow" href="{{ $s['whatsapp'] }}" rel="noopener">Get help with this <span aria-hidden="true">→</span></a>
        </article>
      @endforeach
    </div>
  </div>
</section>

<section class="section tint">
  <div class="wrap">
    <div class="head row">
      <div>
        <span class="kicker">Features</span>
        <h2>Everything a support session needs</h2>
        <p>Built on the proven open-source RustDesk engine, configured for Innobrains customers.</p>
      </div>
      <a class="btn btn-outline" href="{{ route('features') }}">See all features <span aria-hidden="true">→</span></a>
    </div>
    <div class="bento">
      <article class="card bento-wide">
        <div>
          <span class="icon-badge"><img src="/img/icons/network.svg" alt="" width="20" height="20"></span>
          <h3>Direct when possible, relay when not</h3>
          <p>InnoDesk connects your two computers directly whenever the network allows it, and through the Innobrains relay when it does not. Image quality adapts to the connection.</p>
        </div>
        @include('partials.mocks', ['mock' => 'connection'])
      </article>
      <article class="card bento-tall dark-card">
        <span class="icon-badge on-dark"><img src="/img/icons/shield.svg" alt="" width="20" height="20" class="invert"></span>
        <h3>Private Innobrains network</h3>
        <p>InnoDesk talks only to the Innobrains server. Your computer never registers with a public remote-desktop service.</p>
        <ul class="ticks light small">
          <li>Encrypted end to end</li>
          <li>Relay forwards encrypted data only</li>
          <li>No screen or keystroke recording on the server</li>
        </ul>
      </article>
      <article class="card">
        <span class="icon-badge"><img src="/img/icons/folder.svg" alt="" width="20" height="20"></span>
        <h3>File transfer</h3>
        <p>Send files both ways when you allow it.</p>
        @include('partials.mocks', ['mock' => 'transfer'])
      </article>
      <article class="card">
        <span class="icon-badge"><img src="/img/icons/chat.svg" alt="" width="20" height="20"></span>
        <h3>Chat in the session</h3>
        <p>Type to each other without leaving the screen.</p>
        @include('partials.mocks', ['mock' => 'chat'])
      </article>
      <article class="card cta-card">
        <h3>Need help right now?</h3>
        <p>Open Quick Support and call us.</p>
        <a class="btn btn-primary" href="{{ route('download') }}">Download</a>
        <a class="link-arrow" href="tel:{{ $s['phone_e164'] }}">or call {{ $s['phone_display'] }} <span aria-hidden="true">→</span></a>
      </article>
    </div>
  </div>
</section>

<section class="section">
  <div class="wrap">
    <div class="head center">
      <span class="kicker">How it works</span>
      <h2>Help in three steps</h2>
    </div>
    <ol class="steps">
      <li class="card"><span class="step-n">1</span><h3>Open Quick Support</h3><p>Download it and open it. It runs straight away, with nothing to install.</p></li>
      <li class="card"><span class="step-n">2</span><h3>Share your ID</h3><p>Read the 9-digit ID on your screen to your Innobrains technician.</p></li>
      <li class="card"><span class="step-n">3</span><h3>Approve and watch</h3><p>Accept the request, choose the permissions and end the session whenever you like.</p></li>
    </ol>
  </div>
</section>

@include('partials.faq', ['limit' => 6])
@endsection
