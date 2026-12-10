@php $s = config('site'); @endphp
<footer class="site-footer">
  <div class="wrap">
    <div class="footer-cta">
      <div>
        <h2>Stuck on something? We can see it with you.</h2>
        <p>Open Quick Support, then call or WhatsApp Innobrains on {{ $s['phone_display'] }}.</p>
      </div>
      <div class="actions">
        <a class="btn btn-primary btn-lg" href="{{ route('download') }}">Download Quick Support</a>
        <a class="btn btn-ghost-light btn-lg" href="{{ $s['whatsapp'] }}" rel="noopener">WhatsApp us</a>
      </div>
    </div>
    <div class="footer-cols">
      <div class="footer-brand">
        <img src="/img/logo-dark.svg" alt="InnoDesk" width="143" height="40" loading="lazy">
        <p>{{ $s['tagline'] }} The remote support tool of {{ $s['company'] }}.</p>
        <p class="contact"><a href="tel:{{ $s['phone_e164'] }}">{{ $s['phone_display'] }}</a> · <a href="{{ $s['whatsapp'] }}" rel="noopener">WhatsApp</a></p>
      </div>
      <div>
        <h3>Product</h3>
        <ul>
          <li><a href="{{ route('features') }}">Features</a></li>
          <li><a href="{{ route('how') }}">How it works</a></li>
          <li><a href="{{ route('security') }}">Security and privacy</a></li>
          <li><a href="{{ route('download') }}">Download</a></li>
        </ul>
      </div>
      <div>
        <h3>Products</h3>
        <ul>
          @foreach ($s['products'] as $slug => $p)
            <li><a href="{{ route('product', $slug) }}">{{ $p['name'] }}</a></li>
          @endforeach
        </ul>
      </div>
      <div>
        <h3>Help</h3>
        <ul>
          <li><a href="{{ route('support') }}">Get support</a></li>
          <li><a href="{{ route('faq') }}">FAQ</a></li>
          <li><a href="{{ route('legal') }}">Licence and privacy</a></li>
          <li><a href="/admin/downloads">Staff download</a></li>
        </ul>
      </div>
    </div>
    <div class="footer-legal">
      <span>© {{ date('Y') }} {{ $s['company'] }}. All rights reserved.</span>
      <span>InnoDesk is based on <a href="https://github.com/rustdesk/rustdesk" rel="noopener">RustDesk</a>, licensed under AGPL-3.0. <a href="{{ route('legal') }}">Source code</a></span>
    </div>
  </div>
</footer>
