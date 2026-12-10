<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Database\Eloquent\SoftDeletes;
use Illuminate\Foundation\Auth\User as Authenticatable;
use Illuminate\Notifications\Notifiable;
use Laravel\Sanctum\HasApiTokens;

/** InnoDesk staff member. Roles: super_admin, manager, technician. */
class User extends Authenticatable
{
    use HasApiTokens, Notifiable, SoftDeletes;

    public const ROLES = [
        'super_admin' => 'Super Admin',
        'manager' => 'Manager',
        'technician' => 'Technician',
    ];

    protected $fillable = ['name', 'email', 'password', 'role', 'is_active', 'phone', 'must_change_password'];

    protected $hidden = ['password', 'remember_token', 'two_factor_secret'];

    protected function casts(): array
    {
        return [
            'password' => 'hashed',
            'is_active' => 'boolean',
            'must_change_password' => 'boolean',
            'two_factor_secret' => 'encrypted',
            'two_factor_confirmed_at' => 'datetime',
            'last_login_at' => 'datetime',
        ];
    }

    public function sessions(): HasMany
    {
        return $this->hasMany(SupportSession::class);
    }

    public function isSuperAdmin(): bool { return $this->role === 'super_admin'; }
    public function isManager(): bool { return $this->role === 'manager'; }
    public function canManageStaff(): bool { return in_array($this->role, ['super_admin', 'manager'], true); }
    public function seesAllSessions(): bool { return $this->canManageStaff(); }
    public function hasTwoFactor(): bool { return $this->two_factor_confirmed_at !== null && $this->two_factor_secret; }
    public function roleLabel(): string { return self::ROLES[$this->role] ?? $this->role; }

    /** Managers may manage technicians only; super admins manage everyone except themselves' role. */
    public function canManage(User $other): bool
    {
        if ($this->isSuperAdmin()) {
            return true;
        }

        return $this->isManager() && $other->role === 'technician';
    }

    public function initials(): string
    {
        $parts = preg_split('/\s+/', trim($this->name)) ?: [];

        return strtoupper(mb_substr($parts[0] ?? '?', 0, 1).mb_substr($parts[1] ?? '', 0, 1));
    }
}
