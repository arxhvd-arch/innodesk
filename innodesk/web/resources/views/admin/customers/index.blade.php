@extends('admin.layout', ['title' => 'Customers'])
@section('content')
<div class="topline"><div><h1>Customers</h1><p>{{ $customers->total() }} customers · device IDs link sessions to customers automatically</p></div>
  <a class="btn btn-primary" href="{{ route('admin.customers.create') }}">Add customer</a></div>
<form class="card filters" method="get">
  <div><label for="q">Search</label><input id="q" type="search" name="q" placeholder="Name, phone, branch or device ID" value="{{ $filters['q'] ?? '' }}"></div>
  <div><label for="product">Product</label><select id="product" name="product" data-auto-submit><option value="">Any</option>
    @foreach (\App\Models\Customer::products() as $k => $v)<option value="{{ $k }}" @selected(($filters['product'] ?? '') === $k)>{{ $v }}</option>@endforeach</select></div>
  <div class="actions"><button class="btn btn-primary">Search</button></div>
</form>
<div class="card mt"><div class="table-wrap"><table>
  <thead><tr><th>Customer</th><th>Product</th><th>Contact</th><th>Branch</th><th>Devices</th><th>Last session</th></tr></thead>
  <tbody>
  @forelse ($customers as $c)
    <tr><td><a href="{{ route('admin.customers.show', $c) }}"><b>{{ $c->business_name }}</b></a></td>
      <td>{{ $c->product ? (\App\Models\Customer::products()[$c->product] ?? $c->product) : '–' }}</td>
      <td>{{ $c->contact_person }}@if($c->phone)<br><span class="muted small">{{ $c->phone }}</span>@endif</td>
      <td>{{ $c->branch ?? '–' }}</td><td class="num">{{ $c->devices_count }}</td>
      <td class="small muted">{{ $c->sessions_max_started_at ? pkt(\Carbon\Carbon::parse($c->sessions_max_started_at), 'd M Y') : 'Never' }}</td></tr>
  @empty
    <tr><td colspan="6"><div class="empty"><img src="/img/innodesk-empty-customers.svg" alt="">No customers yet.</div></td></tr>
  @endforelse
  </tbody></table></div>
  <div class="pagination">{{ $customers->links('admin.partials.pager') }}</div>
</div>
@endsection
