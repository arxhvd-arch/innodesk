<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class CustomerDevice extends Model
{
    protected $fillable = ['customer_id', 'peer_id', 'alias'];

    public function customer(): BelongsTo { return $this->belongsTo(Customer::class); }

    /** Device IDs are stored as digits only ("418 552 903" -> "418552903"). */
    public static function normalize(string $id): string
    {
        return preg_replace('/\D+/', '', $id) ?? '';
    }
}
