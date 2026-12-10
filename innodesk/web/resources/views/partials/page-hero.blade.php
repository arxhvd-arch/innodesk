<section class="page-hero dark grid-bg">
  <div class="wrap">
    @if (!empty($crumbs))
      <nav class="crumbs" aria-label="Breadcrumb">
        <a href="{{ route('home') }}">Home</a>
        @foreach ($crumbs as [$label, $url])
          <span aria-hidden="true">/</span>
          @if ($loop->last)<span aria-current="page">{{ $label }}</span>@else<a href="{{ $url }}">{{ $label }}</a>@endif
        @endforeach
      </nav>
    @endif
    <span class="kicker light">{{ $kicker }}</span>
    <h1>{!! $heading !!}</h1>
    <p class="lead">{{ $lead }}</p>
    @isset($actions)<div class="actions">{!! $actions !!}</div>@endisset
  </div>
</section>
