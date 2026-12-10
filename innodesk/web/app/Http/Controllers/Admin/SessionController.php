<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Models\AuditLog;
use App\Models\Customer;
use App\Models\SupportSession;
use App\Models\User;
use Illuminate\Http\Request;
use Illuminate\Validation\Rule;
use Symfony\Component\HttpFoundation\StreamedResponse;

class SessionController extends Controller
{
    private function filtered(Request $request)
    {
        $me = $request->user();
        $f = $request->validate([
            'staff' => ['nullable', 'integer'],
            'from' => ['nullable', 'date'],
            'to' => ['nullable', 'date'],
            'mode' => ['nullable', Rule::in(array_keys(SupportSession::MODES))],
            'outcome' => ['nullable', Rule::in(array_keys(SupportSession::OUTCOMES))],
            'product' => ['nullable', Rule::in(array_keys(Customer::products()))],
            'q' => ['nullable', 'string', 'max:64'],
        ]);
        $q = SupportSession::query()->with(['user', 'customer'])
            ->when(! $me->seesAllSessions(), fn ($q) => $q->where('user_id', $me->id))
            ->when($me->seesAllSessions() && ! empty($f['staff']), fn ($q) => $q->where('user_id', $f['staff']))
            ->when(! empty($f['from']), fn ($q) => $q->where('started_at', '>=', \Carbon\Carbon::parse($f['from'], 'Asia/Karachi')->startOfDay()->utc()))
            ->when(! empty($f['to']), fn ($q) => $q->where('started_at', '<=', \Carbon\Carbon::parse($f['to'], 'Asia/Karachi')->endOfDay()->utc()))
            ->when(! empty($f['mode']), fn ($q) => $q->where('mode', $f['mode']))
            ->when(! empty($f['outcome']), fn ($q) => $q->where('outcome', $f['outcome']))
            ->when(! empty($f['product']), fn ($q) => $q->where('product', $f['product']))
            ->when(! empty($f['q']), function ($q) use ($f) {
                $digits = preg_replace('/\D/', '', $f['q']);
                $q->where(function ($w) use ($f, $digits) {
                    if ($digits !== '') { $w->orWhere('peer_id', 'like', "%$digits%"); }
                    $w->orWhereHas('customer', fn ($c) => $c->where('business_name', 'like', '%'.$f['q'].'%'));
                });
            })
            ->latest('started_at');

        return [$q, $f];
    }

    public function index(Request $request)
    {
        [$q, $f] = $this->filtered($request);
        $sum = (clone $q)->reorder()->whereNotNull('connected_at')->sum('duration_seconds');

        return view('admin.sessions.index', [
            'sessions' => $q->paginate(25)->withQueryString(),
            'filters' => $f,
            'totalSeconds' => (int) $sum,
            'staff' => $request->user()->seesAllSessions() ? User::withTrashed()->orderBy('name')->get(['id', 'name']) : collect(),
        ]);
    }

    public function show(Request $request, SupportSession $session)
    {
        $this->authorizeView($request, $session);

        return view('admin.sessions.show', ['s' => $session->load(['user', 'customer', 'events'])]);
    }

    public function update(Request $request, SupportSession $session)
    {
        $this->authorizeView($request, $session);
        $data = $request->validate([
            'product' => ['nullable', Rule::in(array_keys(Customer::products()))],
            'note' => ['nullable', 'string', 'max:2000'],
        ]);
        $session->update($data);
        AuditLog::record('session.note_updated', $session);

        return back()->with('status', 'Saved.');
    }

    public function export(Request $request): StreamedResponse
    {
        [$q] = $this->filtered($request);
        AuditLog::record('sessions.exported', null, ['filters' => $request->only(['staff', 'from', 'to', 'mode', 'outcome', 'product'])]);
        $name = 'innodesk-sessions-'.now('Asia/Karachi')->format('Y-m-d-His').'.csv';

        return response()->streamDownload(function () use ($q) {
            $out = fopen('php://output', 'w');
            fputcsv($out, ['Session ID', 'Technician', 'Customer', 'Customer device ID', 'Product', 'Type', 'Connection',
                'Outcome', 'Started (PKT)', 'Ended (PKT)', 'Duration (seconds)', 'Note', 'Source']);
            $q->chunk(500, function ($rows) use ($out) {
                foreach ($rows as $s) {
                    fputcsv($out, [$s->id, $s->user?->name, $s->customer?->business_name, $s->peer_id, $s->product,
                        $s->mode, $s->connection, $s->outcome, pkt($s->started_at, 'Y-m-d H:i:s'),
                        pkt($s->ended_at, 'Y-m-d H:i:s'), $s->duration_seconds, $s->note, 'Reported by InnoDesk Support app']);
                }
            });
            fclose($out);
        }, $name, ['Content-Type' => 'text/csv; charset=UTF-8']);
    }

    private function authorizeView(Request $request, SupportSession $session): void
    {
        $me = $request->user();
        abort_unless($me->seesAllSessions() || $session->user_id === $me->id, 403);
    }
}
