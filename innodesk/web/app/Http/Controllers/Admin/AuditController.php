<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Models\AuditLog;
use App\Models\User;
use Illuminate\Http\Request;

class AuditController extends Controller
{
    public function index(Request $request)
    {
        $f = $request->validate(['user' => ['nullable', 'integer'], 'action' => ['nullable', 'string', 'max:64']]);
        $logs = AuditLog::with('user')
            ->when(! empty($f['user']), fn ($q) => $q->where('user_id', $f['user']))
            ->when(! empty($f['action']), fn ($q) => $q->where('action', 'like', $f['action'].'%'))
            ->latest('created_at')->paginate(50)->withQueryString();

        return view('admin.audit', [
            'logs' => $logs, 'filters' => $f,
            'users' => User::withTrashed()->orderBy('name')->get(['id', 'name']),
            'actions' => AuditLog::query()->distinct()->orderBy('action')->pluck('action'),
        ]);
    }
}
