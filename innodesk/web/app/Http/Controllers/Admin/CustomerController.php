<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Models\AuditLog;
use App\Models\Customer;
use App\Models\CustomerDevice;
use App\Models\SupportSession;
use Illuminate\Http\Request;
use Illuminate\Validation\Rule;

class CustomerController extends Controller
{
    public function index(Request $request)
    {
        $f = $request->validate(['q' => ['nullable', 'string', 'max:64'], 'product' => ['nullable', Rule::in(array_keys(Customer::products()))]]);
        $customers = Customer::query()->withCount('devices')
            ->withMax('sessions', 'started_at')
            ->when(! empty($f['q']), function ($q) use ($f) {
                $digits = preg_replace('/\D/', '', $f['q']);
                $q->where(function ($w) use ($f, $digits) {
                    $w->where('business_name', 'like', '%'.$f['q'].'%')
                      ->orWhere('contact_person', 'like', '%'.$f['q'].'%')
                      ->orWhere('branch', 'like', '%'.$f['q'].'%');
                    if ($digits !== '') {
                        $w->orWhere('phone', 'like', "%$digits%")
                          ->orWhereHas('devices', fn ($d) => $d->where('peer_id', 'like', "%$digits%"));
                    }
                });
            })
            ->when(! empty($f['product']), fn ($q) => $q->where('product', $f['product']))
            ->orderBy('business_name')->paginate(25)->withQueryString();

        return view('admin.customers.index', ['customers' => $customers, 'filters' => $f]);
    }

    public function create()
    {
        return view('admin.customers.form', ['customer' => new Customer]);
    }

    public function store(Request $request)
    {
        $data = $this->validated($request);
        $peer = isset($data['peer_id']) ? CustomerDevice::normalize($data['peer_id']) : '';
        if ($peer !== '' && CustomerDevice::where('peer_id', $peer)->exists()) {
            return back()->withInput()->withErrors(['peer_id' => 'This device ID already belongs to another customer.']);
        }
        $customer = Customer::create(collect($data)->except(['peer_id', 'alias'])->all() + ['created_by' => $request->user()->id]);
        if ($peer !== '') {
            $customer->devices()->create(['peer_id' => $peer, 'alias' => $data['alias'] ?? null]);
            SupportSession::where('peer_id', $peer)->whereNull('customer_id')->update(['customer_id' => $customer->id]);
        }
        AuditLog::record('customer.created', $customer);

        return redirect()->route('admin.customers.show', $customer)->with('status', 'Customer added.');
    }

    public function show(Customer $customer)
    {
        return view('admin.customers.show', [
            'customer' => $customer->load('devices'),
            'sessions' => $customer->sessions()->with('user')->latest('started_at')->paginate(20),
        ]);
    }

    public function edit(Customer $customer)
    {
        return view('admin.customers.form', ['customer' => $customer]);
    }

    public function update(Request $request, Customer $customer)
    {
        $customer->update(collect($this->validated($request, false))->except(['peer_id', 'alias'])->all());
        AuditLog::record('customer.updated', $customer);

        return redirect()->route('admin.customers.show', $customer)->with('status', 'Saved.');
    }

    public function destroy(Customer $customer)
    {
        $customer->delete(); // soft delete; sessions keep their history
        AuditLog::record('customer.deleted', $customer);

        return redirect()->route('admin.customers.index')->with('status', 'Customer removed.');
    }

    public function addDevice(Request $request, Customer $customer)
    {
        $data = $request->validate(['peer_id' => ['required', 'string', 'max:32'], 'alias' => ['nullable', 'string', 'max:100']]);
        $peer = CustomerDevice::normalize($data['peer_id']);
        if (strlen($peer) < 6) {
            return back()->withErrors(['peer_id' => 'Enter the device ID shown in InnoDesk (digits only).']);
        }
        $existing = CustomerDevice::with('customer')->where('peer_id', $peer)->first();
        if ($existing) {
            return back()->withErrors(['peer_id' => 'This device ID is already saved for '.($existing->customer?->business_name ?? 'another customer').'.']);
        }
        $device = $customer->devices()->create(['peer_id' => $peer, 'alias' => $data['alias'] ?? null]);
        SupportSession::where('peer_id', $peer)->whereNull('customer_id')->update(['customer_id' => $customer->id]);
        AuditLog::record('customer.device_added', $customer, ['peer_id' => $peer]);

        return back()->with('status', 'Device added.');
    }

    public function removeDevice(Customer $customer, CustomerDevice $device)
    {
        abort_unless($device->customer_id === $customer->id, 404);
        $device->delete();
        AuditLog::record('customer.device_removed', $customer, ['peer_id' => $device->peer_id]);

        return back()->with('status', 'Device removed.');
    }

    private function validated(Request $request, bool $withDevice = true): array
    {
        return $request->validate([
            'business_name' => ['required', 'string', 'max:255'],
            'contact_person' => ['nullable', 'string', 'max:255'],
            'phone' => ['nullable', 'string', 'max:32'],
            'product' => ['nullable', Rule::in(array_keys(Customer::products()))],
            'branch' => ['nullable', 'string', 'max:255'],
            'notes' => ['nullable', 'string', 'max:5000'],
        ] + ($withDevice ? ['peer_id' => ['nullable', 'string', 'max:32'], 'alias' => ['nullable', 'string', 'max:100']] : []));
    }
}
