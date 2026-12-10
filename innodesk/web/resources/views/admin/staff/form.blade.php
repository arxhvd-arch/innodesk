@extends('admin.layout', ['title' => $member->exists ? 'Edit staff' : 'Add staff'])
@section('content')
<div class="topline"><h1>{{ $member->exists ? 'Edit '.$member->name : 'Add staff member' }}</h1></div>
<form class="card" method="post" action="{{ $member->exists ? route('admin.staff.update', $member) : route('admin.staff.store') }}">
  @csrf @if($member->exists) @method('put') @endif
  <div class="grid g-2e">
    <div class="field"><label for="name">Full name</label><input id="name" name="name" type="text" required value="{{ old('name', $member->name) }}">@error('name')<div class="err">{{ $message }}</div>@enderror</div>
    <div class="field"><label for="email">Email</label><input id="email" name="email" type="email" required value="{{ old('email', $member->email) }}">@error('email')<div class="err">{{ $message }}</div>@enderror</div>
    <div class="field"><label for="phone">Phone (optional)</label><input id="phone" name="phone" type="text" value="{{ old('phone', $member->phone) }}"></div>
    <div class="field"><label for="role">Role</label><select id="role" name="role">
      @foreach ($roles as $k => $v)<option value="{{ $k }}" @selected(old('role', $member->role) === $k)>{{ $v }}</option>@endforeach</select>
      @error('role')<div class="err">{{ $message }}</div>@enderror
      <div class="help">Technician: own sessions only. Manager: manages technicians and sees all sessions. Super Admin: everything.</div></div>
  </div>
  @unless ($member->exists)<div class="alert info">A temporary password is created and shown once. At first sign-in they must choose their own password and set up an authenticator app.</div>@endunless
  <div class="actions"><button class="btn btn-primary">{{ $member->exists ? 'Save' : 'Create account' }}</button><a class="btn btn-outline" href="{{ route('admin.staff.index') }}">Cancel</a></div>
</form>
@endsection
