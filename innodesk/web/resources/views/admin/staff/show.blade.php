@extends('admin.layout', ['title' => $member->name])
@section('content')
<div class="topline">
  <div class="who"><span class="avatar">{{ $member->initials() }}</span><div><h1>{{ $member->name }}</h1><p>{{ $member->email }} · {{ $member->roleLabel() }}@if(! $member->is_active) · <span class="badge red">Disabled</span>@endif</p></div></div>
  @if ($canManage)<a class="btn btn-outline" href="{{ route('admin.staff.edit', $member) }}">Edit</a>@endif
</div>
@if (session('temp_password'))
  <div class="alert warn"><b>Temporary password (shown only once):</b>
    <div class="secret-box mt">{{ session('temp_password') }}</div>
    <p class="small">Give it to {{ $member->name }} privately. At first sign-in at {{ url('/admin') }} they must replace it with their own password.</p></div>
@endif
<div class="grid g-4">
  <div class="card kpi"><small>Sessions today</small><b class="num">{{ $stats['today'] }}</b></div>
  <div class="card kpi"><small>Sessions, 30 days</small><b class="num">{{ $stats['month'] }}</b></div>
  <div class="card kpi"><small>Support time, 30 days</small><b class="num">{{ \App\Models\SupportSession::formatDuration($stats['month_seconds']) }}</b></div>
  <div class="card kpi"><small>All-time sessions</small><b class="num">{{ $stats['all'] }}</b></div>
</div>
<div class="grid g-2 mt">
  <div class="card"><div class="card-head"><h2>Recent sessions</h2><a class="small" href="{{ route('admin.sessions.index', ['staff' => $member->id]) }}">All →</a></div>
    <div class="table-wrap"><table><thead><tr><th>When</th><th>Customer</th><th>Result</th><th>Duration</th></tr></thead><tbody>
      @forelse ($recent as $s)
        <tr><td class="small"><a href="{{ route('admin.sessions.show', $s) }}">{{ pkt($s->started_at, 'd M, h:i A') }}</a></td><td>{{ $s->customer?->business_name }} <span class="mono small muted">{{ trim(chunk_split($s->peer_id, 3, ' ')) }}</span></td>
          <td>@include('admin.partials.session-badges', ['s' => $s])</td><td class="num">{{ $s->durationLabel() }}</td></tr>
      @empty<tr><td colspan="4" class="empty">No sessions yet.</td></tr>@endforelse
    </tbody></table></div></div>
  <div class="card"><h2>Account</h2>
    <dl class="kv mt"><dt>Status</dt><dd>{{ $member->is_active ? 'Active' : 'Disabled' }}</dd>
      <dt>Password</dt><dd>{{ $member->must_change_password ? 'Temporary (not changed yet)' : 'Set by user' }}</dd>
      <dt>Authenticator</dt><dd>{{ $member->hasTwoFactor() ? 'On since '.pkt($member->two_factor_confirmed_at, 'd M Y') : 'Off (optional)' }}</dd>
      <dt>Last sign-in</dt><dd>{{ $member->last_login_at ? pkt($member->last_login_at).' from '.$member->last_login_ip : 'Never' }}</dd></dl>
    <h2 class="mt">Signed-in InnoDesk apps</h2>
    <div class="table-wrap mt"><table><tbody>
      @forelse ($tokens as $t)<tr><td><b>{{ $t->name }}</b><br><span class="muted small">last used {{ $t->last_used_at ? pkt($t->last_used_at, 'd M, h:i A') : 'never' }} · expires {{ pkt($t->expires_at, 'd M Y') }}</span></td></tr>
      @empty<tr><td class="muted">Not signed in to any InnoDesk app.</td></tr>@endforelse
    </tbody></table></div>
    @if ($canManage && $member->id !== auth()->id())
    <div class="actions mt">
      <form method="post" action="{{ route('admin.staff.revoke-tokens', $member) }}" data-confirm="Sign {{ $member->name }} out of InnoDesk on all computers?">@csrf<button class="btn btn-outline btn-sm">Sign out of apps</button></form>
      <form method="post" action="{{ route('admin.staff.reset-password', $member) }}" data-confirm="Create a new temporary password for {{ $member->name }}? They will be signed out.">@csrf<button class="btn btn-outline btn-sm">Reset password</button></form>
      @if ($member->hasTwoFactor())<form method="post" action="{{ route('admin.staff.reset-2fa', $member) }}" data-confirm="Turn off {{ $member->name }}'s authenticator (for a lost phone)?">@csrf<button class="btn btn-outline btn-sm">Turn off authenticator</button></form>@endif
      <form method="post" action="{{ route('admin.staff.toggle', $member) }}" data-confirm="{{ $member->is_active ? 'Disable this account and sign it out everywhere?' : 'Enable this account?' }}">@csrf<button class="btn {{ $member->is_active ? 'btn-danger' : 'btn-primary' }} btn-sm">{{ $member->is_active ? 'Disable account' : 'Enable account' }}</button></form>
    </div>
    @endif
  </div>
</div>
@endsection
