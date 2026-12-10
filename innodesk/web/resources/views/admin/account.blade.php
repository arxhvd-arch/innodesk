@extends('admin.layout', ['title' => 'My account'])
@section('content')
<div class="topline"><div><h1>My account</h1><p>{{ $user->email }} · {{ $user->roleLabel() }}</p></div></div>
<div class="grid g-2e">
  <div class="card"><h2>Security</h2><dl class="kv mt">
    <dt>Password</dt><dd><a href="{{ route('admin.password.edit') }}">Change password</a></dd>
    <dt>Authenticator</dt><dd>On since {{ pkt($user->two_factor_confirmed_at, 'd M Y') }}</dd>
    <dt>Last sign-in</dt><dd>{{ pkt($user->last_login_at) }} from {{ $user->last_login_ip }}</dd></dl>
    <p class="help mt">Lost your phone? Ask a Super Admin to reset your authenticator.</p></div>
  <div class="card"><h2>InnoDesk apps signed in as you</h2>
    <div class="table-wrap mt"><table><tbody>
      @forelse ($tokens as $t)<tr><td><b>{{ $t->name }}</b><br><span class="muted small">last used {{ $t->last_used_at ? pkt($t->last_used_at, 'd M, h:i A') : 'never' }} · expires {{ pkt($t->expires_at, 'd M Y') }}</span></td></tr>
      @empty<tr><td class="muted">Not signed in to any InnoDesk app yet.</td></tr>@endforelse
    </tbody></table></div>
    @if ($tokens->count())<form method="post" action="{{ route('admin.account.sign-out-apps') }}" class="mt" data-confirm="Sign out of InnoDesk on all your computers?">@csrf<button class="btn btn-outline btn-sm">Sign out of all apps</button></form>@endif
  </div>
</div>
@endsection
