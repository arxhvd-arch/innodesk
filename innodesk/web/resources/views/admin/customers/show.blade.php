@extends('admin.layout', ['title' => $customer->business_name])
@section('content')
@php $me = auth()->user(); @endphp
<div class="topline"><div><h1>{{ $customer->business_name }}</h1><p>{{ $customer->product ? (\App\Models\Customer::products()[$customer->product] ?? '') : 'No product set' }}@if($customer->branch) · {{ $customer->branch }}@endif</p></div>
  <div class="actions"><a class="btn btn-outline" href="{{ route('admin.customers.edit', $customer) }}">Edit</a>
  @if($me->canManageStaff())<form method="post" action="{{ route('admin.customers.destroy', $customer) }}" data-confirm="Remove this customer? Their session history is kept.">@csrf @method('delete')<button class="btn btn-danger">Remove</button></form>@endif</div></div>
<div class="grid g-2">
  <div class="card"><h2>Contact</h2><dl class="kv mt">
    <dt>Contact person</dt><dd>{{ $customer->contact_person ?? '–' }}</dd><dt>Phone</dt><dd>{{ $customer->phone ?? '–' }}</dd>
    <dt>Notes</dt><dd>{{ $customer->notes ?? '–' }}</dd><dt>Added</dt><dd>{{ pkt($customer->created_at, 'd M Y') }}</dd></dl></div>
  <div class="card"><h2>InnoDesk devices</h2>
    <div class="table-wrap mt"><table><tbody>
      @forelse ($customer->devices as $d)
        <tr><td class="mono">{{ trim(chunk_split($d->peer_id, 3, ' ')) }}</td><td>{{ $d->alias }}</td>
          <td><form method="post" action="{{ route('admin.customers.devices.destroy', [$customer, $d]) }}" data-confirm="Remove this device ID?">@csrf @method('delete')<button class="btn btn-outline btn-sm">Remove</button></form></td></tr>
      @empty<tr><td class="muted">No devices saved.</td></tr>@endforelse
    </tbody></table></div>
    <form method="post" action="{{ route('admin.customers.devices.store', $customer) }}" class="grid g-2e mt">@csrf
      <div><label for="peer_id">Device ID</label><input id="peer_id" name="peer_id" type="text" inputmode="numeric" placeholder="418 552 903" required>@error('peer_id')<div class="err">{{ $message }}</div>@enderror</div>
      <div><label for="alias">Name (optional)</label><input id="alias" name="alias" type="text" placeholder="Counter 1"></div>
      <div><button class="btn btn-primary">Add device</button></div></form>
  </div>
</div>
<div class="card mt"><div class="card-head"><h2>Session history</h2></div><div class="table-wrap"><table>
  <thead><tr><th>When</th><th>Technician</th><th>Type</th><th>Result</th><th>Duration</th><th>What was fixed</th></tr></thead><tbody>
  @forelse ($sessions as $s)
    <tr><td class="small"><a href="{{ route('admin.sessions.show', $s) }}">{{ pkt($s->started_at, 'd M Y, h:i A') }}</a></td><td>{{ $s->user?->name }}</td>
      <td>{{ \App\Models\SupportSession::MODES[$s->mode] ?? $s->mode }}</td><td>@include('admin.partials.session-badges', ['s' => $s])</td>
      <td class="num">{{ $s->durationLabel() }}</td><td class="small">{{ \Illuminate\Support\Str::limit($s->note, 80) }}</td></tr>
  @empty<tr><td colspan="6" class="empty">No sessions with this customer yet.</td></tr>@endforelse
  </tbody></table></div><div class="pagination">{{ $sessions->links('admin.partials.pager') }}</div></div>
@endsection
