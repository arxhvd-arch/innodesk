<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Database\Eloquent\SoftDeletes;

class Customer extends Model
{
    use SoftDeletes;

    protected $fillable = ['business_name', 'contact_person', 'phone', 'product', 'branch', 'notes', 'created_by'];

    public function devices(): HasMany { return $this->hasMany(CustomerDevice::class); }
    public function sessions(): HasMany { return $this->hasMany(SupportSession::class); }
    public function creator(): BelongsTo { return $this->belongsTo(User::class, 'created_by'); }

    public static function products(): array
    {
        $list = [];
        foreach (config('site.products') as $slug => $p) {
            $list[$slug] = $p['name'];
        }
        $list['other'] = 'Other';

        return $list;
    }
}
