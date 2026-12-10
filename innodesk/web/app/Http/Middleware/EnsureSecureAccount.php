<?php

namespace App\Http\Middleware;

use Closure;
use Illuminate\Http\Request;

/**
 * Every staff account must replace its temporary password before using the panel. An authenticator
 * app is optional per user, unless config site.require_2fa makes it mandatory.
 */
class EnsureSecureAccount
{
    private const ALLOWED = ['admin.password.edit', 'admin.password.update', 'admin.2fa.setup', 'admin.2fa.confirm', 'admin.2fa.disable', 'admin.logout'];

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
        if (config('site.require_2fa') && ! $user->hasTwoFactor()) {
            return redirect()->route('admin.2fa.setup');
        }

        return $next($request);
    }
}
