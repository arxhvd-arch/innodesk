<?php

namespace App\Console\Commands;

use App\Models\AuditLog;
use App\Models\User;
use Illuminate\Console\Command;
use Illuminate\Support\Str;

/** php artisan innodesk:create-admin admin@innobrains.pk "Innobrains Admin" */
class CreateAdmin extends Command
{
    protected $signature = 'innodesk:create-admin {email} {name}';

    protected $description = 'Create a Super Admin with a one-time temporary password';

    public function handle(): int
    {
        $email = strtolower($this->argument('email'));
        if (User::withTrashed()->where('email', $email)->exists()) {
            $this->error("$email already exists.");

            return self::FAILURE;
        }
        $temp = Str::password(16, symbols: false).'!'.random_int(10, 99);
        $user = User::create([
            'name' => $this->argument('name'), 'email' => $email, 'password' => $temp,
            'role' => 'super_admin', 'is_active' => true, 'must_change_password' => true,
        ]);
        AuditLog::record('staff.created', $user, ['role' => 'super_admin', 'via' => 'console'], $user);
        $this->line("TEMP_PASSWORD=$temp");

        return self::SUCCESS;
    }
}
