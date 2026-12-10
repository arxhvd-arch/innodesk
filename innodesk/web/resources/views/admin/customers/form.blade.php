@extends('admin.layout', ['title' => $customer->exists ? 'Edit customer' : 'Add customer'])
@section('content')
<div class="topline"><h1>{{ $customer->exists ? 'Edit '.$customer->business_name : 'Add customer' }}</h1></div>
<form class="card" method="post" action="{{ $customer->exists ? route('admin.customers.update', $customer) : route('admin.customers.store') }}">
  @csrf @if($customer->exists) @method('put') @endif
  <div class="grid g-2e">
    <div class="field"><label for="business_name">Business name</label><input id="business_name" name="business_name" type="text" required value="{{ old('business_name', $customer->business_name) }}">@error('business_name')<div class="err">{{ $message }}</div>@enderror</div>
    <div class="field"><label for="product">Product</label><select id="product" name="product"><option value="">Not set</option>
      @foreach (\App\Models\Customer::products() as $k => $v)<option value="{{ $k }}" @selected(old('product', $customer->product) === $k)>{{ $v }}</option>@endforeach</select></div>
    <div class="field"><label for="contact_person">Contact person</label><input id="contact_person" name="contact_person" type="text" value="{{ old('contact_person', $customer->contact_person) }}"></div>
    <div class="field"><label for="phone">Phone</label><input id="phone" name="phone" type="text" value="{{ old('phone', $customer->phone) }}"></div>
    <div class="field"><label for="branch">Branch</label><input id="branch" name="branch" type="text" value="{{ old('branch', $customer->branch) }}"></div>
    @unless ($customer->exists)
      <div class="field"><label for="peer_id">InnoDesk device ID (optional)</label><input id="peer_id" name="peer_id" type="text" inputmode="numeric" placeholder="e.g. 418 552 903" value="{{ old('peer_id', request('peer_id')) }}">@error('peer_id')<div class="err">{{ $message }}</div>@enderror
        <div class="help">Saved device IDs are contact details, not permission to connect: every session still needs the customer's approval.</div></div>
    @endunless
  </div>
  <div class="field"><label for="notes">Notes</label><textarea id="notes" name="notes" maxlength="5000">{{ old('notes', $customer->notes) }}</textarea><div class="help">Never store customer passwords.</div></div>
  <div class="actions"><button class="btn btn-primary">Save</button><a class="btn btn-outline" href="{{ $customer->exists ? route('admin.customers.show', $customer) : route('admin.customers.index') }}">Cancel</a></div>
</form>
@endsection
