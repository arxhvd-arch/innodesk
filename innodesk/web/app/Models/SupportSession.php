<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Concerns\HasUuids;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

/**
 * A remote support session as reported by the InnoDesk Support app. Reported data, not server
 * proof: the RustDesk OSS server does not record who connected to whom.
 */
class SupportSession extends Model
{
    use HasUuids;

    public const MODES = ['control' => 'Remote control', 'view' => 'View only', 'file' => 'File transfer'];
    public const OUTCOMES = ['pending' => 'Waiting', 'connected' => 'Connected', 'rejected' => 'Rejected',
        'failed' => 'Failed', 'cancelled' => 'Cancelled'];

    protected $guarded = [];

    protected function casts(): array
    {
        return [
            'started_at' => 'datetime',
            'connected_at' => 'datetime',
            'ended_at' => 'datetime',
            'last_seen_at' => 'datetime',
            'verified' => 'boolean',
        ];
    }

    public function user(): BelongsTo { return $this->belongsTo(User::class)->withTrashed(); }
    public function customer(): BelongsTo { return $this->belongsTo(Customer::class); }
    public function events(): HasMany { return $this->hasMany(SessionEvent::class)->orderBy('occurred_at'); }

    /** In a session right now: connected, not ended, heartbeat within 3 minutes. */
    public function scopeLive($q)
    {
        return $q->whereNotNull('connected_at')->whereNull('ended_at')
            ->where('last_seen_at', '>=', now()->subMinutes(3));
    }

    public function durationLabel(): string
    {
        $s = $this->duration_seconds;
        if ($s === null && $this->connected_at && ! $this->ended_at) {
            $s = (int) $this->connected_at->diffInSeconds(now());
        }

        return $s === null ? '–' : self::formatDuration($s);
    }

    public static function formatDuration(int $s): string
    {
        $h = intdiv($s, 3600);
        $m = intdiv($s % 3600, 60);
        if ($h > 0) {
            return sprintf('%dh %02dm', $h, $m);
        }

        return $m > 0 ? sprintf('%dm %02ds', $m, $s % 60) : sprintf('%ds', $s);
    }
}
