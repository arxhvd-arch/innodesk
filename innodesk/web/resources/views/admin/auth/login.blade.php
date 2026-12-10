@extends('admin.auth.layout', ['title' => 'Sign in'])
@section('content')
<h1>Staff sign in</h1>
<p class="sub">Use the email and password from your Innobrains administrator.</p>
<form method="post" action="{{ route('admin.login') }}" novalidate>
  @csrf
  <div class="field">
    <label for="email">Email</label>
    <input id="email" name="email" type="email" value="{{ old('email') }}" autocomplete="username" required autofocus>
    @error('email')<div class="err">{{ $message }}</div>@enderror
  </div>
  <div class="field">
    <label for="password">Password</label>
    <input id="password" name="password" type="password" autocomplete="current-password" required>
  </div>
  @if ($errors->has('throttle') || session('throttled'))<div class="err">Too many attempts. Wait a minute and try again.</div>@endif
  <button class="btn btn-primary btn-block">Sign in</button>
</form>
<p class="help mt">No public registration. Lost access? Ask your Super Admin to reset your password or authenticator.</p>
@endsection
