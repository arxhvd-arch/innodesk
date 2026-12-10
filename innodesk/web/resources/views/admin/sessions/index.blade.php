@extends('admin.layout', ['title' => 'Sessions'])
@section('content')
@php $me = auth()->user(); @endphp
<div class="topline">
  <div><h1>Sessions</h1><p>{{ $sessions->total() }} sessions · {{ \App\Models\SupportSession::formatDuration($totalSeconds) }} connected time in this view · reported by the InnoDesk Support app</p></div>
  <a class="btn btn-outline" href="{{ route('admin.sessions.export', request()->query()) }}">Export CSV</a>
</div>
<form class="card filters" method="get">
  @if ($me->seesAllSessions())
  <div><label for="staff">Staff</label><select id="staff" name="staff"><option value="">Everyone</option>
    @foreach ($staff as $u)<option value="{{ $u->id }}" @selected(($filters['staff'] ?? '') == $u->id)>{{ $u->name }}</option>@endforeach</select></div>
  @endif
  <div><label for="from">From</label><input id="from" type="date" name="from" value="{{ $filters['from'] ?? '' }}"></div>
  <div><label for="to">To</label><input id="to" type="date" name="to" value="{{ $filters['to'] ?? '' }}"></div>
  <div><label for="mode">Type</label><select id="mode" name="mode"><option value="">Any</option>
    @foreach (\App\Models\SupportSession::MODES as $k => $v)<option value="{{ $k }}" @selected(($filters['mode'] ?? '') === $k)>{{ $v }}</option>@endforeach</select></div>
  <div><label for="outcome">Result</label><select id="outcome" name="outcome"><option value="">Any</option>
    @foreach (\App\Models\SupportSession::OUTCOMES as $k => $v)<option value="{{ $k }}" @selected(($filters['outcome'] ?? '') === $k)>{{ $v }}</option>@endforeach</select></div>
  <div><label for="product">Product</label><select id="product" name="product"><option value="">Any</option>
    @foreach (\App\Models\Customer::products() as $k => $v)<option value="{{ $k }}" @selected(($filters['product'] ?? '') === $k)>{{ $v }}</option>@endforeach</select></div>
  <div><label for="q">Search</label><input id="q" type="search" name="q" placeholder="Customer or ID" value="{{ $filters['q'] ?? '' }}"></div>
  <div class="actions"><button class="btn btn-primary">Filter</button><a class="btn btn-outline" href="{{ route('admin.sessions.index') }}">Reset</a></div>
</form>
<div class="card mt">
  <div class="table-wrap"><table>
    <thead><tr><th>Started (PKT)</th><th>Technician</th><th>Customer</th><th>Product</th><th>Type</th><th>Connection</th><th>Result</th><th>Duration</th></tr></thead>
    <tbody>
    @forelse ($sessions as $s)
      <tr>
        <td class="small"><a href="{{ route('admin.sessions.show', $s) }}">{{ pkt($s->started_at, 'd M Y, h:i A') }}</a></td>
        <td>{{ $s->user?->name }}</td>
        <td>@if($s->customer)<a href="{{ route('admin.customers.show', $s->customer) }}">{{ $s->customer->business_name }}</a><br>@endif<span class="mono small muted">{{ trim(chunk_split($s->peer_id, 3, ' ')) }}</span></td>
        <td>{{ $s->product ? (\App\Models\Customer::products()[$s->product] ?? $s->product) : '–' }}</td>
        <td>{{ \App\Models\SupportSession::MODES[$s->mode] ?? $s->mode }}</td>
        <td>@if($s->connection !== 'unknown')<span class="badge {{ $s->connection === 'direct' ? 'green' : 'blue' }}">{{ $s->connection }}</span>@else<span class="muted">–</span>@endif</td>
        <td>@include('admin.partials.session-badges', ['s' => $s])</td>
        <td class="num"><b>{{ $s->durationLabel() }}</b></td>
      </tr>
    @empty
      <tr><td colspan="8"><div class="empty"><img src="/img/innodesk-empty-sessions.svg" alt="">No sessions match these filters.</div></td></tr>
    @endforelse
    </tbody>
  </table></div>
  <div class="pagination">{{ $sessions->links('admin.partials.pager') }}</div>
</div>
@endsection
