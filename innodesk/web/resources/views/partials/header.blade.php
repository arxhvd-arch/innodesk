@php $s = config('site'); $current = request()->route()?->getName(); @endphp
<header class="site-header" id="top">
  <div class="wrap">
    <a class="brand" href="{{ route('home') }}" aria-label="InnoDesk home">
      <img src="/img/logo.svg" alt="InnoDesk" width="143" height="40">
    </a>
    <nav class="nav" id="nav" aria-label="Main">
      @foreach ($s['nav'] as $item)
        <div class="nav-item has-menu">
          <button class="nav-link" aria-expanded="false" aria-haspopup="true">{{ $item['label'] }}
            <svg class="chev" viewBox="0 0 24 24" aria-hidden="true"><path d="m6 9 6 6 6-6" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/></svg>
          </button>
          <div class="menu" role="menu">
            @if ($item['children'] === 'products')
              @foreach ($s['products'] as $slug => $p)
                <a role="menuitem" href="{{ route('product', $slug) }}" @class(['active' => request()->is("products/$slug")])>
                  <span class="menu-icon"><img src="/img/icons/monitor.svg" alt="" width="18" height="18"></span>
                  <span><b>{{ $p['name'] }}</b><small>Remote support for {{ $p['kind'] }}</small></span>
                </a>
              @endforeach
              <a role="menuitem" class="menu-all" href="{{ route('products') }}">All products <span aria-hidden="true">→</span></a>
            @else
              @foreach ($item['children'] as $c)
                <a role="menuitem" href="{{ route($c['route']) }}" @class(['active' => $current === $c['route']])>
                  <span class="menu-icon"><img src="/img/icons/{{ ['features'=>'monitor','how'=>'arrow-right','security'=>'shield','support'=>'user','faq'=>'info','legal'=>'lock'][$c['route']] ?? 'info' }}.svg" alt="" width="18" height="18"></span>
                  <span><b>{{ $c['label'] }}</b><small>{{ $c['desc'] }}</small></span>
                </a>
              @endforeach
            @endif
          </div>
        </div>
      @endforeach
      <a class="nav-link plain" href="{{ route('download') }}" @class(['active' => $current === 'download'])>Download</a>
    </nav>
    <div class="header-actions">
      <a class="icon-btn" href="tel:{{ $s['phone_e164'] }}" aria-label="Call Innobrains support {{ $s['phone_display'] }}" title="Call {{ $s['phone_display'] }}">
        <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M5 4h3l1.5 4-2 1.3a11 11 0 0 0 7.2 7.2l1.3-2 4 1.5v3a2 2 0 0 1-2 2A16 16 0 0 1 3 6a2 2 0 0 1 2-2Z" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linejoin="round"/></svg>
      </a>
      <a class="btn btn-primary" href="{{ route('download') }}">Get Quick Support</a>
      <button class="menu-toggle" aria-label="Open menu" aria-expanded="false" aria-controls="nav">
        <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M4 7h16M4 12h16M4 17h16" stroke="currentColor" stroke-width="2" stroke-linecap="round"/></svg>
      </button>
    </div>
  </div>
</header>
