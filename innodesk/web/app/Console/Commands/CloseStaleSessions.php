<?php

namespace App\Console\Commands;

use App\Models\SessionEvent;
use App\Models\SupportSession;
use Illuminate\Console\Command;
use Illuminate\Support\Str;

/**
 * Closes sessions whose app stopped reporting (crash, power cut, network loss): connected, not
 * ended, no heartbeat for 10 minutes. The end time is the last heartbeat, marked as estimated.
 */
class CloseStaleSessions extends Command
{
    protected $signature = 'innodesk:close-stale-sessions';

    protected $description = 'End sessions that stopped sending heartbeats';

    public function handle(): int
    {
        $n = 0;
        SupportSession::whereNull('ended_at')->whereNotNull('connected_at')
            ->where('last_seen_at', '<', now()->subMinutes(10))
            ->each(function (SupportSession $s) use (&$n) {
                $s->ended_at = $s->last_seen_at;
                $s->duration_seconds = max(0, (int) $s->connected_at->diffInSeconds($s->ended_at));
                $s->save();
                SessionEvent::create(['event_uuid' => (string) Str::uuid(), 'support_session_id' => $s->id,
                    'type' => 'ended', 'occurred_at' => $s->ended_at, 'payload' => ['estimated' => 'no signal from app'],
                    'created_at' => now()]);
                $n++;
            });
        // Requests that never connected and went quiet for 10 minutes.
        $n += SupportSession::whereNull('ended_at')->whereNull('connected_at')
            ->where('started_at', '<', now()->subMinutes(10))
            ->update(['ended_at' => now(), 'outcome' => 'cancelled']);
        $this->info("Closed $n stale session(s).");

        return self::SUCCESS;
    }
}
