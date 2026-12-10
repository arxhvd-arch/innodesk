<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Models\AuditLog;
use App\Support\TwoFactor;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Hash;
use Illuminate\Validation\Rules\Password;

class SecurityController extends Controller
{
    public function account(Request $request)
    {
        return view('admin.account', [
            'user' => $request->user(),
            'tokens' => $request->user()->tokens()->latest('last_used_at')->get(),
        ]);
    }

    public function signOutApps(Request $request)
    {
        $n = $request->user()->tokens()->count();
        $request->user()->tokens()->delete();
        AuditLog::record('staff.apps_signed_out', $request->user(), ['tokens' => $n, 'self' => true]);

        return back()->with('status', "Signed out of InnoDesk on $n computer(s).");
    }

    public function disableTwoFactor(Request $request)
    {
        abort_if(config('site.require_2fa'), 403, 'The authenticator is required for all accounts.');
        $request->validate(['current_password' => ['required', 'current_password']]);
        $request->user()->forceFill(['two_factor_secret' => null, 'two_factor_confirmed_at' => null])->save();
        AuditLog::record('2fa.disabled', $request->user());

        return back()->with('status', 'Authenticator turned off. You will sign in with your password only.');
    }

    public function editPassword(Request $request)
    {
        return view('admin.auth.password', ['forced' => $request->user()->must_change_password]);
    }

    public function updatePassword(Request $request)
    {
        $user = $request->user();
        $request->validate([
            'current_password' => ['required', 'current_password'],
            'password' => ['required', 'confirmed', 'different:current_password',
                Password::min(12)->mixedCase()->numbers()->symbols()],
        ]);
        $user->forceFill(['password' => $request->input('password'), 'must_change_password' => false])->save();
        AuditLog::record('password.changed', $user);

        $next = config('site.require_2fa') && ! $user->hasTwoFactor() ? 'admin.2fa.setup' : 'admin.dashboard';

        return redirect()->route($next)->with('status', 'Password changed.');
    }

    public function setup(Request $request)
    {
        $user = $request->user();
        if ($user->hasTwoFactor()) {
            return redirect()->route('admin.account');
        }
        $secret = $request->session()->get('2fa_setup_secret') ?? TwoFactor::newSecret();
        $request->session()->put('2fa_setup_secret', $secret);

        return view('admin.auth.setup-2fa', [
            'qr' => TwoFactor::qrSvg($user->email, $secret),
            'secret' => trim(chunk_split($secret, 4, ' ')),
        ]);
    }

    public function confirm(Request $request)
    {
        $user = $request->user();
        $secret = $request->session()->get('2fa_setup_secret');
        if (! $secret || ! TwoFactor::verify($secret, $request->input('code'))) {
            return back()->withErrors(['code' => 'That code did not match. Check the time on your phone and try the current code.']);
        }
        $user->forceFill(['two_factor_secret' => $secret, 'two_factor_confirmed_at' => now()])->save();
        $request->session()->forget('2fa_setup_secret');
        AuditLog::record('2fa.enabled', $user);

        return redirect()->route('admin.dashboard')->with('status', 'Two-factor authentication is on.');
    }
}
