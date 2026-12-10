@extends('layouts.app')
@php
  $s = config('site');
  $breadcrumbs = [['Home', '/'], ['Get support', '/support']];
@endphp
@section('content')
@include('partials.page-hero', [
  'crumbs' => [['Get support', '/support']],
  'kicker' => 'Get support',
  'heading' => 'Talk to <span class="grad">Innobrains support</span>',
  'lead' => 'Call or WhatsApp us, then open InnoDesk Quick Support so a technician can see the problem with you.',
])
<section class="section">
  <div class="wrap cards-3">
    <article class="card contact-card">
      <span class="icon-badge"><img src="/img/icons/user.svg" alt="" width="20" height="20"></span>
      <h2>Call us</h2>
      <p class="muted">Speak to an Innobrains technician.</p>
      <a class="btn btn-primary" href="tel:{{ $s['phone_e164'] }}">{{ $s['phone_display'] }}</a>
    </article>
    <article class="card contact-card">
      <span class="icon-badge wa"><img src="/img/icons/chat.svg" alt="" width="20" height="20"></span>
      <h2>WhatsApp</h2>
      <p class="muted">Send a message, a photo of the error or your support ID.</p>
      <a class="btn btn-whatsapp" href="{{ $s['whatsapp'] }}" rel="noopener">Open WhatsApp</a>
    </article>
    <article class="card contact-card">
      <span class="icon-badge"><img src="/img/icons/download.svg" alt="" width="20" height="20"></span>
      <h2>Quick Support</h2>
      <p class="muted">Download it so we can connect when you are ready.</p>
      <a class="btn btn-outline" href="{{ route('download') }}">Download</a>
    </article>
  </div>
</section>
<section class="section tint">
  <div class="wrap split">
    <div>
      <span class="kicker">Before you call</span>
      <h2>Have these ready and we can start faster</h2>
      <ul class="ticks">
        <li>The name of the Innobrains product you use</li>
        <li>What you were doing when the problem appeared</li>
        <li>A photo or screenshot of any error message</li>
        <li>InnoDesk Quick Support open, showing your support ID</li>
      </ul>
    </div>
    <div class="shot-frame narrow"><img src="/img/shot-quick-support-light.png" alt="InnoDesk Quick Support showing a support ID" width="380" height="640" loading="lazy"></div>
  </div>
</section>
@endsection
