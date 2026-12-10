<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\CustomerDevice;
use App\Models\SessionEvent;
use App\Models\SupportSession;
use Carbon\Carbon;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Validation\Rule;

/**
 * Session lifecycle events from the InnoDesk Support app. Idempotent per event_id. The data is
 * reported by the app, so timestamps are sanity-checked against server time and a technician can
 * only write to their own sessions. Never accepts screen, clipboard, file or password data.
 */
class SessionEventController extends Controller
{
    public function store(Request $request)
    {
        $d = $request->validate([
            'event_id' => ['required', 'uuid'],
            'session_id' => ['required', 'uuid'],
            'type' => ['required', Rule::in(['started', 'connected', 'heartbeat', 'ended', 'failed'])],
            'occurred_at' => ['nullable', 'date'],
            'peer_id' => ['required', 'string', 'max:32'],
            'mode' => ['required', Rule::in(array_keys(SupportSession::MODES))],
            'connection' => ['nullable', Rule::in(['direct', 'relay', 'unknown'])],
            'outcome' => ['nullable', Rule::in(['rejected', 'failed', 'cancelled'])],
            'reason' => ['nullable', 'string', 'max:200'],
            'client_version' => ['nullable', 'string', 'max:32'],
            'device_name' => ['nullable', 'string', 'max:100'],
            'technician_peer_id' => ['nullable', 'string', 'max:32'],
        ]);
        $me = $request->user();

        if (SessionEvent::where('event_uuid', $d['event_id'])->exists()) {
            return response()->json(['ok' => true, 'duplicate' => true]);
        }

        // Accept the app's time only within a sane window; otherwise use the server's.
        $t = now();
        if (! empty($d['occurred_at'])) {
            $c = Carbon::parse($d['occurred_at'])->utc();
            if ($c->between(now()->subDays(2), now()->addMinutes(5))) {
                $t = $c;
            }
        }
        $peer = CustomerDevice::normalize($d['peer_id']);

        return DB::transaction(function () use ($d, $me, $t, $peer, $request) {
            $s = SupportSession::lockForUpdate()->find($d['session_id']);
            if ($s && $s->user_id !== $me->id) {
                abort(403, 'This session belongs to another account.');
            }
            if (! $s) {
                $s = new SupportSession([
                    'id' => $d['session_id'],
                    'user_id' => $me->id,
                    'peer_id' => $peer,
                    'mode' => $d['mode'],
                    'started_at' => $t,
                    'technician_device' => $d['device_name'] ?? null,
                    'technician_peer_id' => isset($d['technician_peer_id']) ? CustomerDevice::normalize($d['technician_peer_id']) : null,
                    'client_version' => $d['client_version'] ?? null,
                    'reported_ip' => $request->ip(),
                    'customer_id' => CustomerDevice::where('peer_id', $peer)->value('customer_id'),
                ]);
                $s->id = $d['session_id'];
            }
            if (! empty($d['connection'])) {
                $s->connection = $d['connection'];
            }
            switch ($d['type']) {
                case 'connected':
                    $s->connected_at ??= $t;
                    $s->outcome = 'connected';
                    $s->last_seen_at = now();
                    break;
                case 'heartbeat':
                    $s->last_seen_at = now();
                    break;
                case 'ended':
                    $s->ended_at ??= $t;
                    if ($s->connected_at) {
                        $s->duration_seconds = max(0, (int) $s->connected_at->diffInSeconds($s->ended_at));
                    } elseif ($s->outcome === 'pending') {
                        $s->outcome = $d['outcome'] ?? 'cancelled';
                    }
                    break;
                case 'failed':
                    $s->ended_at ??= $t;
                    if (! $s->connected_at) {
                        $s->outcome = $d['outcome'] ?? 'failed';
                    }
                    break;
            }
            $s->save();
            SessionEvent::create([
                'event_uuid' => $d['event_id'],
                'support_session_id' => $s->id,
                'type' => $d['type'],
                'occurred_at' => $t,
                'payload' => array_filter([
                    'connection' => $d['connection'] ?? null,
                    'outcome' => $d['outcome'] ?? null,
                    'reason' => $d['reason'] ?? null,
                ]) ?: null,
                'created_at' => now(),
            ]);

            return response()->json(['ok' => true, 'session' => ['id' => $s->id, 'outcome' => $s->outcome]]);
        });
    }
}
