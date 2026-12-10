@php $me = auth()->user(); $r = request()->route()?->getName() ?? ''; @endphp
<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<meta name="robots" content="noindex, nofollow">
<title>{{ $title ?? 'Dashboard' }} · InnoDesk Admin</title>
<link rel="icon" href="/img/favicon.svg" type="image/svg+xml">
<link rel="stylesheet" href="/fonts/fonts.css">
<link rel="stylesheet" href="/css/admin.css?v={{ filemtime(public_path('css/admin.css')) }}">
</head>
<body>
<div class="mobile-bar"><img src="/img/logo-dark.svg" alt="InnoDesk"><button class="icon-btn" data-menu aria-label="Menu"><img src="/img/icons/settings.svg" alt=""></button></div>
<div class="shell">
  <aside class="side">
    <a class="logo" href="{{ route('admin.dashboard') }}"><img src="/img/logo-dark.svg" alt="InnoDesk Admin"></a>
    <nav aria-label="Admin">
      <a href="{{ route('admin.dashboard') }}" @class(['active' => $r === 'admin.dashboard'])><img src="/img/icons/home.svg" alt="">Dashboard</a>
      <a href="{{ route('admin.sessions.index') }}" @class(['active' => str_starts_with($r, 'admin.sessions')])><img src="/img/icons/history.svg" alt="">Sessions</a>
      <a href="{{ route('admin.customers.index') }}" @class(['active' => str_starts_with($r, 'admin.customers')])><img src="/img/icons/address-book.svg" alt="">Customers</a>
      <a href="{{ route('admin.downloads') }}" @class(['active' => str_starts_with($r, 'admin.downloads')])><img src="/img/icons/download.svg" alt="">Downloads</a>
      @if ($me->canManageStaff())
        <span class="label">MANAGEMENT</span>
        <a href="{{ route('admin.staff.index') }}" @class(['active' => str_starts_with($r, 'admin.staff')])><img src="/img/icons/user.svg" alt="">Staff</a>
      @endif
      @if ($me->isSuperAdmin())
        <a href="{{ route('admin.audit') }}" @class(['active' => $r === 'admin.audit'])><img src="/img/icons/shield.svg" alt="">Audit log</a>
      @endif
      <span class="label">ACCOUNT</span>
      <a href="{{ route('admin.account') }}" @class(['active' => $r === 'admin.account'])><img src="/img/icons/lock.svg" alt="">My account</a>
      <a href="{{ route('home') }}"><img src="/img/icons/link.svg" alt="">Website</a>
    </nav>
    <div class="me">
      <span class="avatar sm">{{ $me->initials() }}</span>
      <div><b>{{ $me->name }}</b><small>{{ $me->roleLabel() }}</small></div>
      <form method="post" action="{{ route('admin.logout') }}">@csrf<button class="icon-btn" title="Sign out" aria-label="Sign out"><img src="/img/icons/disconnect.svg" alt=""></button></form>
    </div>
  </aside>
  <main class="main">
    @if (session('status'))<div class="alert ok" role="status">{{ session('status') }}</div>@endif
    @yield('content')
  </main>
</div>
<script src="/js/admin.js?v={{ filemtime(public_path('js/admin.js')) }}" defer></script>
</body>
</html>
