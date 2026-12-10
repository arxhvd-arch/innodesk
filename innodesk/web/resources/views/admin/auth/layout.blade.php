<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<meta name="robots" content="noindex, nofollow">
<title>{{ $title ?? 'Sign in' }} · InnoDesk Admin</title>
<link rel="icon" href="/img/favicon.svg" type="image/svg+xml">
<link rel="stylesheet" href="/fonts/fonts.css">
<link rel="stylesheet" href="/css/admin.css?v={{ filemtime(public_path('css/admin.css')) }}">
</head>
<body>
<div class="auth">
  <div class="auth-art">
    <img src="/img/logo-dark.svg" alt="InnoDesk">
    <div>
      <h2>Innobrains support team portal</h2>
      <p>Sessions, customers and staff in one place. Staff accounts are created by an administrator; every sign-in is protected by an authenticator code.</p>
    </div>
    <small class="muted">© {{ date('Y') }} Innobrains Technologies</small>
  </div>
  <div class="auth-form"><div class="auth-card">@yield('content')</div></div>
</div>
<script src="/js/admin.js?v={{ filemtime(public_path('js/admin.js')) }}" defer></script>
</body>
</html>
