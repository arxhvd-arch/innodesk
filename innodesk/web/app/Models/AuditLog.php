<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class AuditLog extends Model
{
    public $timestamps = false;
    protected $guarded = [];
    protected function casts(): array { return ['meta' => 'array', 'created_at' => 'datetime']; }

    public function user(): BelongsTo { return $this->belongsTo(User::class)->withTrashed(); }

    /** Record an action by the current (or given) user. Never store passwords, codes or tokens in meta. */
    public static function record(string $action, ?Model $subject = null, array $meta = [], ?User $user = null): void
    {
        $req = request();
        static::create([
            'user_id' => $user?->id ?? auth()->id(),
            'action' => $action,
            'subject_type' => $subject ? class_basename($subject) : null,
            'subject_id' => $subject?->getKey() !== null ? (string) $subject->getKey() : null,
            'ip' => $req?->ip(),
            'user_agent' => $req ? mb_substr((string) $req->userAgent(), 0, 255) : null,
            'meta' => $meta ?: null,
            'created_at' => now(),
        ]);
    }
}
