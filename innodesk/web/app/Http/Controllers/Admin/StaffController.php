<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Models\AuditLog;
use App\Models\SupportSession;
use App\Models\User;
use Illuminate\Http\Request;
use Illuminate\Support\Str;
use Illuminate\Validation\Rule;

class StaffController extends Controller
{
    public function index(Request $request)
    {
        $staff = User::query()
            ->when($request->user()->isManager(), fn ($q) => $q->where('role', 'technician')->orWhere('id', $request->user()->id))
            ->withCount(['sessions as sessions_30' => fn ($q) => $q->whereNotNull('connected_at')->where('started_at', '>=', now()->subDays(30))])
            ->withSum(['sessions as seconds_30' => fn ($q) => $q->whereNotNull('connected_at')->where('started_at', '>=', now()->subDays(30))], 'duration_seconds')
            ->orderByDesc('is_active')->orderBy('name')->get();

        return view('admin.staff.index', ['staff' => $staff]);
    }

    public function create(Request $request)
    {
        return view('admin.staff.form', ['member' => new User(['role' => 'technician']), 'roles' => $this->assignableRoles($request)]);
    }

    public function store(Request $request)
    {
        $data = $request->validate([
            'name' => ['required', 'string', 'max:255'],
            'email' => ['required', 'email', 'max:255', 'unique:users,email'],
            'phone' => ['nullable', 'string', 'max:32'],
            'role' => ['required', Rule::in(array_keys($this->assignableRoles($request)))],
        ]);
        $temp = $this->tempPassword();
        $member = User::create($data + ['email' => strtolower($data['email']), 'password' => $temp, 'must_change_password' => true]);
        AuditLog::record('staff.created', $member, ['role' => $member->role]);

        return redirect()->route('admin.staff.show', $member)->with('temp_password', $temp);
    }

    public function show(Request $request, User $staff)
    {
        abort_unless($request->user()->canManage($staff) || $request->user()->id === $staff->id, 403);
        $q = SupportSession::where('user_id', $staff->id)->whereNotNull('connected_at');

        return view('admin.staff.show', [
            'member' => $staff,
            'stats' => [
                'today' => (clone $q)->where('started_at', '>=', now('Asia/Karachi')->startOfDay()->utc())->count(),
                'month' => (clone $q)->where('started_at', '>=', now()->subDays(30))->count(),
                'month_seconds' => (int) (clone $q)->where('started_at', '>=', now()->subDays(30))->sum('duration_seconds'),
                'all' => (clone $q)->count(),
            ],
            'recent' => SupportSession::where('user_id', $staff->id)->with('customer')->latest('started_at')->limit(15)->get(),
            'tokens' => $staff->tokens()->latest('last_used_at')->get(),
            'canManage' => $request->user()->canManage($staff),
        ]);
    }

    public function edit(Request $request, User $staff)
    {
        abort_unless($request->user()->canManage($staff), 403);

        return view('admin.staff.form', ['member' => $staff, 'roles' => $this->assignableRoles($request)]);
    }

    public function update(Request $request, User $staff)
    {
        abort_unless($request->user()->canManage($staff), 403);
        $data = $request->validate([
            'name' => ['required', 'string', 'max:255'],
            'email' => ['required', 'email', 'max:255', Rule::unique('users', 'email')->ignore($staff->id)],
            'phone' => ['nullable', 'string', 'max:32'],
            'role' => ['required', Rule::in(array_keys($this->assignableRoles($request)))],
        ]);
        if ($staff->id === $request->user()->id && $data['role'] !== $staff->role) {
            return back()->withErrors(['role' => 'You cannot change your own role.']);
        }
        $before = $staff->only(['name', 'email', 'role']);
        $staff->update($data + ['email' => strtolower($data['email'])]);
        AuditLog::record('staff.updated', $staff, ['before' => $before, 'after' => $staff->only(['name', 'email', 'role'])]);

        return redirect()->route('admin.staff.show', $staff)->with('status', 'Saved.');
    }

    public function resetPassword(Request $request, User $staff)
    {
        abort_unless($request->user()->canManage($staff) && $staff->id !== $request->user()->id, 403);
        $temp = $this->tempPassword();
        $staff->forceFill(['password' => $temp, 'must_change_password' => true])->save();
        $staff->tokens()->delete();
        AuditLog::record('staff.password_reset', $staff);

        return back()->with('temp_password', $temp);
    }

    public function resetTwoFactor(Request $request, User $staff)
    {
        abort_unless($request->user()->canManage($staff) && $staff->id !== $request->user()->id, 403);
        $staff->forceFill(['two_factor_secret' => null, 'two_factor_confirmed_at' => null])->save();
        $staff->tokens()->delete();
        AuditLog::record('staff.2fa_reset', $staff);

        return back()->with('status', 'Authenticator reset. They will set it up again at their next sign-in.');
    }

    public function revokeTokens(Request $request, User $staff)
    {
        abort_unless($request->user()->canManage($staff) || $request->user()->id === $staff->id, 403);
        $n = $staff->tokens()->count();
        $staff->tokens()->delete();
        AuditLog::record('staff.apps_signed_out', $staff, ['tokens' => $n]);

        return back()->with('status', "Signed out of InnoDesk on $n computer(s).");
    }

    public function toggle(Request $request, User $staff)
    {
        abort_unless($request->user()->canManage($staff) && $staff->id !== $request->user()->id, 403);
        $staff->forceFill(['is_active' => ! $staff->is_active])->save();
        if (! $staff->is_active) {
            $staff->tokens()->delete();
        }
        AuditLog::record($staff->is_active ? 'staff.activated' : 'staff.deactivated', $staff);

        return back()->with('status', $staff->is_active ? 'Account activated.' : 'Account deactivated and signed out everywhere.');
    }

    private function assignableRoles(Request $request): array
    {
        return $request->user()->isSuperAdmin() ? User::ROLES : ['technician' => User::ROLES['technician']];
    }

    /** Readable temporary password, shown once; the user must replace it at first sign-in. */
    private function tempPassword(): string
    {
        return Str::password(14, symbols: false).'!'.random_int(10, 99);
    }
}
