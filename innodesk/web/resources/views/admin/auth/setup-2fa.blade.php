@extends('admin.auth.layout', ['title' => 'Set up authenticator'])
@section('content')
<h1>Protect your account</h1>
<p class="sub">Optional: add a 6-digit code from your phone to every sign-in. It takes a minute.</p>
<ol class="help">
  <li>Install <b>Google Authenticator</b> or <b>Microsoft Authenticator</b> on your phone.</li>
  <li>In the app, tap <b>+</b> and scan this QR code.</li>
  <li>Enter the 6-digit code the app shows.</li>
</ol>
<div class="qr mt">{!! $qr !!}</div>
<p class="help">Can't scan? Enter this key in the app instead:</p>
<div class="secret-box">{{ $secret }}</div>
<form method="post" action="{{ route('admin.2fa.confirm') }}" class="mt">
  @csrf
  <div class="field"><label for="code">6-digit code from the app</label>
    <input id="code" name="code" type="text" inputmode="numeric" autocomplete="one-time-code" maxlength="7" class="code-input" required>
    @error('code')<div class="err">{{ $message }}</div>@enderror</div>
  <button class="btn btn-primary btn-block">Turn on and continue</button>
</form>
@unless (config('site.require_2fa'))<p class="help mt"><a href="{{ route('admin.account') }}">Not now, back to my account</a></p>@endunless
@endsection
