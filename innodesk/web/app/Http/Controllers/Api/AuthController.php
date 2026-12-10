<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\AuditLog;
use App\Models\User;
use App\Support\TwoFactor;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\Hash;

/** Sign-in for the InnoDesk Support app. Same accounts and authenticator as the admin panel. */
class AuthController extends Controller
{
    public function login(Request $request)
    {
        $data = $request->validate([
            'email' => ['required', 'email', 'max:255'],
            'password' => ['required', 'string', 'max:255'],
            'code' => ['nullable', 'string', 'max:10'],
            'device_name' => ['required', 'string', 'max:100'],
        ]);
        $user = User::where('email', strtolower($data['email']))->first();
        if (! $user || ! Hash::check($data['password'], $user->password) || ! $user->is_active) {
            AuditLog::record('login.failed', $user, ['email' => strtolower($data['email']), 'via' => 'app'], $user);

            return response()->json(['code' => 'invalid_credentials', 'message' => 'Incorrect email or password.'], 401);
        }
        if ($user->must_change_password || (config('site.require_2fa') && ! $user->hasTwoFactor())) {
            return response()->json(['code' => 'account_setup_required',
                'message' => 'Sign in to the InnoDesk admin panel first to set your own password.'], 403);
        }
        if ($user->hasTwoFactor()) {
            if (empty($data['code'])) {
                return response()->json(['code' => 'code_required', 'message' => 'Enter the 6-digit code from your authenticator app.'], 401);
            }
            $code = preg_replace('/\D/', '', $data['code']);
            if (! Cache::add("2fa-used:{$user->id}:{$code}", 1, 120) || ! TwoFactor::verify($user->two_factor_secret, $code)) {
                AuditLog::record('login.2fa_failed', $user, ['via' => 'app'], $user);

                return response()->json(['code' => 'invalid_code', 'message' => 'That code is not valid. Enter the current 6-digit code.'], 401);
            }
        }

        $expires = now()->addMinutes((int) config('sanctum.expiration', 43200));
        $token = $user->createToken(mb_substr($data['device_name'], 0, 100), ['support-app'], $expires);
        $user->forceFill(['last_login_at' => now(), 'last_login_ip' => $request->ip()])->save();
        AuditLog::record('login', $user, ['via' => 'app', 'device' => $data['device_name']], $user);

        return response()->json([
            'token' => $token->plainTextToken,
            'expires_at' => $expires->toIso8601String(),
            'user' => $this->profileData($user),
        ]);
    }

    public function logout(Request $request)
    {
        AuditLog::record('logout', null, ['via' => 'app']);
        $request->user()->currentAccessToken()?->delete();

        return response()->json(['ok' => true]);
    }

    public function profile(Request $request)
    {
        return response()->json(['user' => $this->profileData($request->user())]);
    }

    private function profileData(User $u): array
    {
        return ['id' => $u->id, 'name' => $u->name, 'email' => $u->email, 'role' => $u->role, 'role_label' => $u->roleLabel()];
    }
}
