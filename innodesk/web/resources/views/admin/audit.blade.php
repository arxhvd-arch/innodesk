@extends('admin.layout', ['title' => 'Audit log'])
@section('content')
<div class="topline"><div><h1>Audit log</h1><p>Sign-ins, account changes, exports and edits. Passwords and codes are never recorded.</p></div></div>
<form class="card filters" method="get">
  <div><label for="user">Staff</label><select id="user" name="user" data-auto-submit><option value="">Everyone</option>@foreach($users as $u)<option value="{{ $u->id }}" @selected(($filters['user'] ?? '') == $u->id)>{{ $u->name }}</option>@endforeach</select></div>
  <div><label for="action">Action</label><select id="action" name="action" data-auto-submit><option value="">Any</option>@foreach($actions as $a)<option value="{{ $a }}" @selected(($filters['action'] ?? '') === $a)>{{ $a }}</option>@endforeach</select></div>
</form>
<div class="card mt"><div class="table-wrap"><table>
  <thead><tr><th>Time (PKT)</th><th>Staff</th><th>Action</th><th>Subject</th><th>IP</th><th>Details</th></tr></thead><tbody>
  @forelse ($logs as $l)
    <tr><td class="small num">{{ pkt($l->created_at, 'd M Y, h:i:s A') }}</td><td>{{ $l->user?->name ?? '–' }}</td>
      <td><span class="badge {{ str_contains($l->action, 'failed') ? 'red' : (str_starts_with($l->action, 'login') ? 'green' : 'blue') }}">{{ $l->action }}</span></td>
      <td class="small">{{ $l->subject_type }} {{ $l->subject_id ? '#'.\Illuminate\Support\Str::limit($l->subject_id, 12, '') : '' }}</td>
      <td class="small mono">{{ $l->ip }}</td><td class="small muted">{{ $l->meta ? \Illuminate\Support\Str::limit(json_encode($l->meta), 90) : '' }}</td></tr>
  @empty<tr><td colspan="6" class="empty">Nothing recorded yet.</td></tr>@endforelse
  </tbody></table></div><div class="pagination">{{ $logs->links('admin.partials.pager') }}</div></div>
@endsection
