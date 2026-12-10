@extends('admin.auth.layout', ['title' => 'Set your password'])
@section('content')
<h1>{{ $forced ? 'Choose your own password' : 'Change password' }}</h1>
<p class="sub">{{ $forced ? 'You signed in with a temporary password. Replace it before you continue.' : 'Use at least 12 characters with upper and lower case letters, a number and a symbol.' }}</p>
<form method="post" action="{{ route('admin.password.update') }}">
  @csrf @method('put')
  <div class="field"><label for="current_password">{{ $forced ? 'Temporary password' : 'Current password' }}</label>
    <input id="current_password" name="current_password" type="password" autocomplete="current-password" required>
    @error('current_password')<div class="err">{{ $message }}</div>@enderror</div>
  <div class="field"><label for="password">New password</label>
    <input id="password" name="password" type="password" autocomplete="new-password" required>
    <div class="help">At least 12 characters, with upper and lower case, a number and a symbol.</div>
    @error('password')<div class="err">{{ $message }}</div>@enderror</div>
  <div class="field"><label for="password_confirmation">Repeat new password</label>
    <input id="password_confirmation" name="password_confirmation" type="password" autocomplete="new-password" required></div>
  <button class="btn btn-primary btn-block">Save password</button>
</form>
@if (!$forced)<p class="help mt"><a href="{{ route('admin.account') }}">Back to my account</a></p>@endif
@endsection
