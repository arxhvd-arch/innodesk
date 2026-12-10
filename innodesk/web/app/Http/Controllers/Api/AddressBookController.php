<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Customer;

/** Shared customer list for the Support app. Contact details only; never passwords. */
class AddressBookController extends Controller
{
    public function index()
    {
        $rows = Customer::with('devices')->orderBy('business_name')->get()->map(fn ($c) => [
            'id' => $c->id,
            'business_name' => $c->business_name,
            'contact_person' => $c->contact_person,
            'phone' => $c->phone,
            'product' => $c->product,
            'branch' => $c->branch,
            'devices' => $c->devices->map(fn ($d) => ['peer_id' => $d->peer_id, 'alias' => $d->alias])->values(),
        ]);

        return response()->json(['customers' => $rows]);
    }
}
