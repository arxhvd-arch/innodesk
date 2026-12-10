@extends('layouts.app')
@php $breadcrumbs = [['Home', '/'], ['Products', '/products']]; @endphp
@section('content')
@include('partials.page-hero', [
  'crumbs' => [['Products', '/products']],
  'kicker' => 'Innobrains products',
  'heading' => 'One support tool for <span class="grad">every Innobrains product</span>',
  'lead' => 'Whichever Innobrains software runs your business, InnoDesk is how our technicians help you on your own screen.',
])
<section class="section">
  <div class="wrap cards-3">
    @foreach (config('site.products') as $slug => $p)
      <article class="card product-card">
        <span class="product-mark">{{ substr($p['name'], 0, 1) }}</span>
        <h2>{{ $p['name'] }}</h2>
        <p class="muted">{{ $p['summary'] }}</p>
        <ul class="ticks small">@foreach(array_slice($p['help'], 0, 3) as $h)<li>{{ $h }}</li>@endforeach</ul>
        <a class="link-arrow" href="{{ route('product', $slug) }}">{{ $p['name'] }} remote support <span aria-hidden="true">→</span></a>
      </article>
    @endforeach
    <article class="card cta-card">
      <h2>Using something else from Innobrains?</h2>
      <p>InnoDesk works the same way for every product.</p>
      <a class="btn btn-primary" href="{{ route('download') }}">Get Quick Support</a>
    </article>
  </div>
</section>
@endsection
