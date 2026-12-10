@extends('admin.auth.layout', ['title' => 'Authenticator code'])
@section('content')
<h1>Enter your code</h1>
<p class="sub">Open your authenticator app (Google Authenticator, Microsoft Authenticator…) and enter the 6-digit code for InnoDesk.</p>
<form method="post" action="{{ route('admin.2fa.challenge') }}">
  @csrf
  <div class="field">
    <label for="code">6-digit code</label>
    <input id="code" name="code" type="text" inputmode="numeric" autocomplete="one-time-code" maxlength="7" class="code-input" required autofocus>
    @error('code')<div class="err">{{ $message }}</div>@enderror
  </div>
  <button class="btn btn-primary btn-block">Verify</button>
</form>
<p class="help mt"><a href="{{ route('admin.login') }}">Use a different account</a></p>
@endsection
