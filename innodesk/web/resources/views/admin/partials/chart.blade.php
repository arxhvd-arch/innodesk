{{-- Bar chart: SVG shapes via attributes (CSP-safe), labels as HTML so they never stretch. --}}
@php $max = max(1, max($days->all())); $n = $days->count(); $w = 100 / $n; @endphp
<div class="chart">
  <svg viewBox="0 0 100 50" preserveAspectRatio="none" role="img" aria-label="Connected sessions per day, last {{ $n }} days">
    @foreach ($days as $day => $count)
      @php $h = $count ? max(2, 48 * $count / $max) : 1.2; $x = ($loop->index * $w) + $w * 0.18; @endphp
      <rect class="bar {{ $count ? '' : 'zero' }}" x="{{ round($x, 2) }}" y="{{ round(50 - $h, 2) }}" width="{{ round($w * 0.64, 2) }}" height="{{ round($h, 2) }}" rx="0.8"><title>{{ \Carbon\Carbon::parse($day)->format('D d M') }}: {{ $count }} session(s)</title></rect>
    @endforeach
  </svg>
  <div class="chart-labels">
    @foreach ($days as $day => $count)<span>{{ $loop->index % 3 === 0 || $loop->last ? \Carbon\Carbon::parse($day)->format('d M') : '' }}</span>@endforeach
  </div>
</div>
