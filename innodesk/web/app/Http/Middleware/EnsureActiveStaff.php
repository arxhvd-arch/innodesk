<?php

namespace App\Http\Middleware;

use Closure;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;

/** Signs out deactivated staff immediately (web) or rejects their token (API). */
class EnsureActiveStaff
{
    public function handle(Request $request, Closure $next)
    {
        $user = $request->user();
        if ($user && ! $user->is_active) {
            if ($request->expectsJson()) {
                $user->currentAccessToken()?->delete();
                return response()->json(['message' => 'This account is disabled.'], 403);
            }
            Auth::guard('web')->logout();
            $request->session()->invalidate();
            return redirect()->route('admin.login')->withErrors(['email' => 'This account is disabled.']);
        }

        return $next($request);
    }
}
