@extends('layouts.app')
@php
  $s = config('site');
  $breadcrumbs = [['Home', '/'], ['Products', '/products'], [$product['name'], '/products/'.$slug]];
@endphp
@section('content')
@include('partials.page-hero', [
  'crumbs' => [['Products', route('products')], [$product['name'], '/products/'.$slug]],
  'kicker' => $product['name'].' support',
  'heading' => 'Remote support for <span class="grad">'.e($product['name']).'</span>',
  'lead' => $product['summary'].' When you need help, an Innobrains technician connects with your permission and fixes it on your screen.',
  'actions' => '<a class="btn btn-primary btn-lg" href="'.route('download').'">Download Quick Support</a><a class="btn btn-ghost-light btn-lg" href="'.$s['whatsapp'].'" rel="noopener">WhatsApp Innobrains</a>',
])
<section class="section">
  <div class="wrap split">
    <div>
      <span class="kicker">What we help with</span>
      <h2>Typical {{ $product['name'] }} support we do remotely</h2>
      <ul class="ticks">@foreach($product['help'] as $h)<li>{{ $h }}</li>@endforeach</ul>
      <p class="muted">Not on the list? If it is on your screen, we can usually look at it with you.</p>
    </div>
    <div class="shot-frame"><img src="/img/shot-support-home-light.png" alt="InnoDesk used by Innobrains technicians to support {{ $product['name'] }}" width="1000" height="660" loading="lazy"></div>
  </div>
</section>
<section class="section tint">
  <div class="wrap">
    <div class="head center"><span class="kicker">How it works</span><h2>Get {{ $product['name'] }} help in three steps</h2></div>
    <ol class="steps">
      <li class="card"><span class="step-n">1</span><h3>Open Quick Support</h3><p>Download and open it on the computer that runs {{ $product['name'] }}.</p></li>
      <li class="card"><span class="step-n">2</span><h3>Share your ID</h3><p>Call or WhatsApp {{ $s['phone_display'] }} and read out your 9-digit ID.</p></li>
      <li class="card"><span class="step-n">3</span><h3>Approve and watch</h3><p>Accept the request and watch the technician work. End it any time.</p></li>
    </ol>
  </div>
</section>
<section class="section">
  <div class="wrap">
    <div class="head center"><span class="kicker">More products</span><h2>InnoDesk works for every Innobrains product</h2></div>
    <div class="product-pills">
      @foreach ($s['products'] as $other => $p)
        @if ($other !== $slug)<a class="pill" href="{{ route('product', $other) }}">{{ $p['name'] }}</a>@endif
      @endforeach
    </div>
  </div>
</section>
@endsection
