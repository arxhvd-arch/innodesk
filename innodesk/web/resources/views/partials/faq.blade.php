@php $faq = array_slice(config('site.faq'), 0, $limit ?? 100); @endphp
<section class="section {{ $class ?? '' }}" id="faq">
  <div class="wrap faq-grid">
    <div>
      <span class="kicker">Questions</span>
      <h2>Frequently asked questions</h2>
      <p class="muted">Still unsure? Call or WhatsApp Innobrains on <a href="tel:{{ config('site.phone_e164') }}">{{ config('site.phone_display') }}</a>.</p>
      @if (($limit ?? 100) < count(config('site.faq')))
        <a class="btn btn-outline" href="{{ route('faq') }}">All questions <span aria-hidden="true">→</span></a>
      @endif
    </div>
    <div class="faq-list">
      @foreach ($faq as [$q, $a])
        <details class="faq-item" @if($loop->first) open @endif>
          <summary><h3>{{ $q }}</h3><span class="plus" aria-hidden="true"></span></summary>
          <p>{{ $a }}</p>
        </details>
      @endforeach
    </div>
  </div>
</section>
