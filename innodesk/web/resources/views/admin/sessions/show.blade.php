@extends('admin.layout', ['title' => 'Session'])
@section('content')
<div class="topline">
  <div><h1>Session with {{ $s->customer?->business_name ?? trim(chunk_split($s->peer_id, 3, ' ')) }}</h1>
  <p>{{ pkt($s->started_at, 'l d M Y, h:i A') }} · @include('admin.partials.session-badges', ['s' => $s])</p></div>
  <a class="btn btn-outline" href="{{ route('admin.sessions.index') }}">← Sessions</a>
</div>
<div class="grid g-2">
  <div class="card">
    <h2>Details</h2>
    <dl class="kv mt">
      <dt>Technician</dt><dd>{{ $s->user?->name }} ({{ $s->user?->email }})</dd>
      <dt>Technician computer</dt><dd>{{ $s->technician_device ?? '–' }}</dd>
      <dt>Customer device ID</dt><dd class="mono">{{ trim(chunk_split($s->peer_id, 3, ' ')) }}</dd>
      <dt>Customer</dt><dd>@if($s->customer)<a href="{{ route('admin.customers.show', $s->customer) }}">{{ $s->customer->business_name }}</a>@else<span class="muted">Not in the customer list</span> · <a href="{{ route('admin.customers.create', ['peer_id' => $s->peer_id]) }}">Add customer</a>@endif</dd>
      <dt>Type</dt><dd>{{ \App\Models\SupportSession::MODES[$s->mode] ?? $s->mode }}</dd>
      <dt>Connection</dt><dd>{{ $s->connection }}</dd>
      <dt>Requested</dt><dd>{{ pkt($s->started_at, 'h:i:s A') }}</dd>
      <dt>Connected</dt><dd>{{ pkt($s->connected_at, 'h:i:s A') }}</dd>
      <dt>Ended</dt><dd>{{ pkt($s->ended_at, 'h:i:s A') }}</dd>
      <dt>Duration</dt><dd>{{ $s->durationLabel() }}</dd>
      <dt>App version</dt><dd>{{ $s->client_version ?? '–' }}</dd>
      <dt>Source</dt><dd><span class="badge">Reported by the InnoDesk Support app</span></dd>
    </dl>
  </div>
  <div class="card">
    <h2>Work done</h2>
    <form method="post" action="{{ route('admin.sessions.update', $s) }}" class="mt">
      @csrf @method('put')
      <div class="field"><label for="product">Product</label><select id="product" name="product"><option value="">Not set</option>
        @foreach (\App\Models\Customer::products() as $k => $v)<option value="{{ $k }}" @selected($s->product === $k)>{{ $v }}</option>@endforeach</select></div>
      <div class="field"><label for="note">What was fixed</label><textarea id="note" name="note" maxlength="2000" placeholder="e.g. Reinstalled receipt printer driver, tested a sale.">{{ $s->note }}</textarea>
        <div class="help">Never write customer passwords here.</div></div>
      <button class="btn btn-primary">Save</button>
    </form>
    <h2 class="mt">Timeline</h2>
    <ul class="timeline mt">
      @foreach ($s->events as $e)
        <li><span class="num small muted">{{ pkt($e->occurred_at, 'h:i:s A') }}</span><span><b>{{ ucfirst($e->type) }}</b>
          @if($e->payload)<span class="muted small"> · {{ collect($e->payload)->map(fn ($v, $k) => "$k: $v")->join(', ') }}</span>@endif</span></li>
      @endforeach
    </ul>
  </div>
</div>
@endsection
