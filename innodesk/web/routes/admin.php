<?php

// InnoDesk staff portal (/admin). Group middleware 'admin' (sessions, CSRF, security headers) is
// applied in bootstrap/app.php.

use App\Http\Controllers\Admin\AuditController;
use App\Http\Controllers\Admin\AuthController;
use App\Http\Controllers\Admin\CustomerController;
use App\Http\Controllers\Admin\DashboardController;
use App\Http\Controllers\Admin\SecurityController;
use App\Http\Controllers\Admin\SessionController;
use App\Http\Controllers\Admin\StaffController;
use Illuminate\Support\Facades\Route;

Route::middleware('guest')->group(function () {
    Route::get('login', [AuthController::class, 'showLogin'])->name('login');
    Route::post('login', [AuthController::class, 'login'])->middleware('throttle:login');
    Route::get('two-factor', [AuthController::class, 'showChallenge'])->name('2fa.challenge');
    Route::post('two-factor', [AuthController::class, 'challenge'])->middleware('throttle:login');
});

Route::middleware(['auth', 'staff.active'])->group(function () {
    Route::post('logout', [AuthController::class, 'logout'])->name('logout');

    // Account security (reachable before the account is fully set up)
    Route::get('password', [SecurityController::class, 'editPassword'])->name('password.edit');
    Route::put('password', [SecurityController::class, 'updatePassword'])->name('password.update');
    Route::get('two-factor/setup', [SecurityController::class, 'setup'])->name('2fa.setup');
    Route::post('two-factor/setup', [SecurityController::class, 'confirm'])->name('2fa.confirm');
    Route::post('two-factor/disable', [SecurityController::class, 'disableTwoFactor'])->name('2fa.disable');

    Route::middleware('staff.secure')->group(function () {
        Route::get('/', [DashboardController::class, 'index'])->name('dashboard');
        Route::get('live', [DashboardController::class, 'live'])->name('live');

        Route::get('sessions', [SessionController::class, 'index'])->name('sessions.index');
        Route::get('sessions/export', [SessionController::class, 'export'])->name('sessions.export');
        Route::get('sessions/{session}', [SessionController::class, 'show'])->name('sessions.show');
        Route::put('sessions/{session}', [SessionController::class, 'update'])->name('sessions.update');

        Route::resource('customers', CustomerController::class)->except(['destroy']);
        Route::post('customers/{customer}/devices', [CustomerController::class, 'addDevice'])->name('customers.devices.store');
        Route::delete('customers/{customer}/devices/{device}', [CustomerController::class, 'removeDevice'])->name('customers.devices.destroy');

        Route::get('downloads', [\App\Http\Controllers\Admin\DownloadController::class, 'index'])->name('downloads');
        Route::get('downloads/{key}', [\App\Http\Controllers\Admin\DownloadController::class, 'download'])
            ->where('key', 'support-msi|support-exe')->name('downloads.file');
        Route::get('account', [SecurityController::class, 'account'])->name('account');
        Route::post('account/sign-out-apps', [SecurityController::class, 'signOutApps'])->name('account.sign-out-apps');

        Route::middleware('role:super_admin,manager')->group(function () {
            Route::resource('staff', StaffController::class)->except(['destroy'])->parameters(['staff' => 'staff']);
            Route::post('staff/{staff}/reset-password', [StaffController::class, 'resetPassword'])->name('staff.reset-password');
            Route::post('staff/{staff}/reset-2fa', [StaffController::class, 'resetTwoFactor'])->name('staff.reset-2fa');
            Route::post('staff/{staff}/sign-out-apps', [StaffController::class, 'revokeTokens'])->name('staff.revoke-tokens');
            Route::post('staff/{staff}/toggle', [StaffController::class, 'toggle'])->name('staff.toggle');
            Route::delete('customers/{customer}', [CustomerController::class, 'destroy'])->name('customers.destroy');
        });

        Route::middleware('role:super_admin')->group(function () {
            Route::get('audit', [AuditController::class, 'index'])->name('audit');
        });
    });
});
