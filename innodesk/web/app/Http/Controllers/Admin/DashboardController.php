<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Models\SupportSession;
use App\Models\User;
use App\Support\ServerStatus;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

class DashboardController extends Controller
{
    public function index(Request $request)
    {
        $me = $request->user();
        $base = fn () => SupportSession::query()->when(! $me->seesAllSessions(), fn ($q) => $q->where('user_id', $me->id));
        $connected = fn () => $base()->whereNotNull('connected_at');

        $stats = [
            'today' => $connected()->where('started_at', '>=', now('Asia/Karachi')->startOfDay()->utc())->count(),
            'week' => $connected()->where('started_at', '>=', now()->subDays(7))->count(),
            'month' => $connected()->where('started_at', '>=', now()->subDays(30))->count(),
            'month_seconds' => (int) $connected()->where('started_at', '>=', now()->subDays(30))->sum('duration_seconds'),
            'not_connected' => $base()->where('started_at', '>=', now()->subDays(30))
                ->whereIn('outcome', ['rejected', 'failed', 'cancelled'])->count(),
            'live' => $base()->live()->count(),
        ];

        // Per-technician summary for the last 30 days (connected sessions only).
        $perStaff = User::query()
            ->when(! $me->seesAllSessions(), fn ($q) => $q->whereKey($me->id))
            ->where('is_active', true)
            ->select('users.id', 'users.name', 'users.role')
            ->selectSub(SupportSession::selectRaw('count(*)')->whereColumn('user_id', 'users.id')
                ->whereNotNull('connected_at')->where('started_at', '>=', now()->subDays(30)), 'sessions_30')
            ->selectSub(SupportSession::selectRaw('coalesce(sum(duration_seconds),0)')->whereColumn('user_id', 'users.id')
                ->whereNotNull('connected_at')->where('started_at', '>=', now()->subDays(30)), 'seconds_30')
            ->selectSub(SupportSession::selectRaw('count(*)')->whereColumn('user_id', 'users.id')
                ->whereNotNull('connected_at')->where('started_at', '>=', now('Asia/Karachi')->startOfDay()->utc()), 'sessions_today')
            ->selectSub(SupportSession::selectRaw('max(started_at)')->whereColumn('user_id', 'users.id'), 'last_session_at')
            ->orderByDesc('sessions_30')->orderBy('name')
            ->get();

        // Sessions per day, last 14 days (Pakistan time), for the bar chart.
        $counts = [];
        foreach (range(13, 0) as $d) {
            $counts[now('Asia/Karachi')->subDays($d)->format('Y-m-d')] = 0;
        }
        foreach ($connected()->where('started_at', '>=', now('Asia/Karachi')->subDays(13)->startOfDay()->utc())->pluck('started_at') as $at) {
            $k = $at->copy()->timezone('Asia/Karachi')->format('Y-m-d');
            if (isset($counts[$k])) {
                $counts[$k]++;
            }
        }
        $days = collect($counts);

        return view('admin.dashboard', [
            'stats' => $stats,
            'perStaff' => $perStaff,
            'days' => $days,
            'live' => $base()->live()->with(['user', 'customer'])->latest('connected_at')->get(),
            'recent' => $base()->with(['user', 'customer'])->latest('started_at')->limit(8)->get(),
            'server' => $me->seesAllSessions() ? ServerStatus::read() : null,
        ]);
    }

    /** Live sessions as JSON (polled by the dashboard every 15 s). */
    public function live(Request $request)
    {
        $me = $request->user();
        $rows = SupportSession::live()->with(['user', 'customer'])
            ->when(! $me->seesAllSessions(), fn ($q) => $q->where('user_id', $me->id))
            ->latest('connected_at')->get()
            ->map(fn ($s) => [
                'id' => $s->id,
                'technician' => $s->user?->name,
                'customer' => $s->customer?->business_name,
                'peer_id' => trim(chunk_split($s->peer_id, 3, ' ')),
                'mode' => SupportSession::MODES[$s->mode] ?? $s->mode,
                'connection' => $s->connection,
                'since' => pkt($s->connected_at, 'h:i A'),
                'duration' => $s->durationLabel(),
                'url' => route('admin.sessions.show', $s),
            ]);

        return response()->json(['sessions' => $rows, 'time' => pkt(now(), 'h:i:s A')]);
    }
}
