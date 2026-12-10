<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Models\AuditLog;
use App\Models\User;
use App\Support\TwoFactor;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\Hash;

class AuthController extends Controller
{
    public function showLogin()
    {
        return view('admin.auth.login');
    }

    public function login(Request $request)
    {
        $data = $request->validate([
            'email' => ['required', 'email', 'max:255'],
            'password' => ['required', 'string', 'max:255'],
        ]);
        $user = User::where('email', strtolower($data['email']))->first();

        if (! $user || ! Hash::check($data['password'], $user->password) || ! $user->is_active) {
            AuditLog::record('login.failed', $user, ['email' => strtolower($data['email']), 'via' => 'panel'], $user);
            // Same message for unknown email, wrong password and disabled account.
            return back()->withErrors(['email' => 'Incorrect email or password.'])->onlyInput('email');
        }

        if ($user->hasTwoFactor()) {
            $request->session()->put('2fa', ['id' => $user->id, 'until' => now()->addMinutes(5)->timestamp]);

            return redirect()->route('admin.2fa.challenge');
        }

        // No authenticator yet: sign in, then EnsureSecureAccount sends them to setup.
        return $this->complete($request, $user);
    }

    public function showChallenge(Request $request)
    {
        if (! $this->pendingUser($request)) {
            return redirect()->route('admin.login');
        }

        return view('admin.auth.challenge');
    }

    public function challenge(Request $request)
    {
        $user = $this->pendingUser($request);
        if (! $user) {
            return redirect()->route('admin.login')->withErrors(['email' => 'Please sign in again.']);
        }
        $code = preg_replace('/\D/', '', (string) $request->input('code'));
        // A code can be used once (blocks replay within its 30-90 s validity).
        $fresh = Cache::add("2fa-used:{$user->id}:{$code}", 1, 120);

        if (! $fresh || ! TwoFactor::verify($user->two_factor_secret, $code)) {
            AuditLog::record('login.2fa_failed', $user, ['via' => 'panel'], $user);

            return back()->withErrors(['code' => 'That code is not valid. Enter the current 6-digit code.']);
        }
        $request->session()->forget('2fa');

        return $this->complete($request, $user);
    }

    public function logout(Request $request)
    {
        AuditLog::record('logout');
        Auth::guard('web')->logout();
        $request->session()->invalidate();
        $request->session()->regenerateToken();

        return redirect()->route('admin.login');
    }

    private function complete(Request $request, User $user)
    {
        Auth::guard('web')->login($user);
        $request->session()->regenerate();
        $user->forceFill(['last_login_at' => now(), 'last_login_ip' => $request->ip()])->save();
        AuditLog::record('login', $user, ['via' => 'panel'], $user);

        return redirect()->intended(route('admin.dashboard'));
    }

    private function pendingUser(Request $request): ?User
    {
        $p = $request->session()->get('2fa');
        if (! $p || $p['until'] < now()->timestamp) {
            return null;
        }
        $user = User::find($p['id']);

        return $user && $user->is_active ? $user : null;
    }
}
