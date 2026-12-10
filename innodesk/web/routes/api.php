<?php

// InnoDesk management API v1 (custom; not a RustDesk Server API). Used by the InnoDesk Support app.

use App\Http\Controllers\Api\AddressBookController;
use App\Http\Controllers\Api\AuthController;
use App\Http\Controllers\Api\SessionEventController;
use App\Http\Controllers\Api\VerifyController;
use Illuminate\Support\Facades\Route;

Route::prefix('v1')->group(function () {
    Route::get('health', fn () => response()->json(['status' => 'ok', 'time' => now()->toIso8601String()]));
    Route::post('auth/login', [AuthController::class, 'login'])->middleware('throttle:login');
    // Public: InnoDesk Quick Support asks whether a connection request comes from verified staff.
    Route::post('verify', VerifyController::class)->middleware('throttle:verify');

    Route::middleware(['auth:sanctum', 'abilities:support-app', 'staff.active', 'throttle:api'])->group(function () {
        Route::post('auth/logout', [AuthController::class, 'logout']);
        Route::get('auth/profile', [AuthController::class, 'profile']);
        Route::post('sessions/events', [SessionEventController::class, 'store'])->middleware('throttle:events');
        Route::get('address-book', [AddressBookController::class, 'index']);
    });
});
