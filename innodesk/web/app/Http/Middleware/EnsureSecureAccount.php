<?php

namespace App\Http\Middleware;

use Closure;
use Illuminate\Http\Request;

/**
 * Every staff account must (1) replace its temporary password and (2) set up an authenticator
 * app before using the panel. Until then only the setup pages are reachable.
 */
class EnsureSecureAccount
{
    private const ALLOWED = ['admin.password.edit', 'admin.password.update', 'admin.2fa.setup', 'admin.2fa.confirm', 'admin.logout'];

    public function handle(Request $request, Closure $next)
    {
        $user = $request->user();
        $route = $request->route()?->getName();
        if (in_array($route, self::ALLOWED, true)) {
            return $next($request);
        }
        if ($user->must_change_password) {
            return redirect()->route('admin.password.edit');
        }
        if (! $user->hasTwoFactor()) {
            return redirect()->route('admin.2fa.setup');
        }

        return $next($request);
    }
}
