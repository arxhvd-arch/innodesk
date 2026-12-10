<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Http\Controllers\SiteController;
use App\Models\AuditLog;
use Illuminate\Http\Request;

/**
 * InnoDesk Support edition downloads for signed-in staff. The files live outside public/
 * (storage/app/releases) and are only served through this controller. In production nginx sends
 * the file itself (X-Accel-Redirect to an internal location), so PHP is not tied up by slow
 * downloads; locally Laravel streams it.
 */
class DownloadController extends Controller
{
    public const FILES = [
        'support-msi' => 'InnoDesk-Support-x64.msi',
        'support-exe' => 'InnoDesk-Support-x64.exe',
    ];

    public function index()
    {
        return view('admin.downloads', [
            'release' => SiteController::release(storage_path('app/releases/latest.json')),
            'quick' => SiteController::release(public_path('downloads/latest.json')),
        ]);
    }

    public function download(Request $request, string $key)
    {
        abort_unless(isset(self::FILES[$key]), 404);
        $name = self::FILES[$key];
        $path = storage_path('app/releases/'.$name);
        abort_unless(is_file($path), 404);
        AuditLog::record('download.support', null, ['file' => $name]);

        if (config('site.x_accel')) {
            return response('', 200, [
                'Content-Type' => 'application/octet-stream',
                'Content-Disposition' => 'attachment; filename="'.$name.'"',
                'X-Accel-Redirect' => '/_innodesk_releases/'.$name,
                'Cache-Control' => 'no-store, private',
            ]);
        }

        return response()->download($path, $name, ['Cache-Control' => 'no-store, private']);
    }
}
