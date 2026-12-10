<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class SessionEvent extends Model
{
    public $timestamps = false;
    protected $guarded = [];
    protected function casts(): array { return ['occurred_at' => 'datetime', 'payload' => 'array', 'created_at' => 'datetime']; }
}
