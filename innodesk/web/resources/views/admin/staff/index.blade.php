@extends('admin.layout', ['title' => 'Staff'])
@section('content')
<div class="topline"><div><h1>Staff</h1><p>Accounts are created here; there is no public registration.</p></div>
  <a class="btn btn-primary" href="{{ route('admin.staff.create') }}">Add staff</a></div>
<div class="card"><div class="table-wrap"><table>
  <thead><tr><th>Name</th><th>Role</th><th>Status</th><th>Sessions (30 d)</th><th>Time (30 d)</th><th>Last sign-in</th></tr></thead><tbody>
  @foreach ($staff as $u)
    <tr><td><div class="who"><span class="avatar sm">{{ $u->initials() }}</span><div><a href="{{ route('admin.staff.show', $u) }}"><b>{{ $u->name }}</b></a><span class="muted small">{{ $u->email }}</span></div></div></td>
      <td><span class="badge {{ ['super_admin' => 'violet', 'manager' => 'blue'][$u->role] ?? '' }}">{{ $u->roleLabel() }}</span></td>
      <td>@if(! $u->is_active)<span class="badge red">Disabled</span>@elseif($u->must_change_password || ! $u->hasTwoFactor())<span class="badge amber">Setup pending</span>@else<span class="badge green">Active</span>@endif</td>
      <td class="num"><b>{{ $u->sessions_30 }}</b></td><td class="num">{{ \App\Models\SupportSession::formatDuration((int) $u->seconds_30) }}</td>
      <td class="small muted">{{ $u->last_login_at ? pkt($u->last_login_at, 'd M, h:i A') : 'Never' }}</td></tr>
  @endforeach
  </tbody></table></div></div>
@endsection
