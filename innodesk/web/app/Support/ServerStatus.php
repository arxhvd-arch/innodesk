<?php

namespace App\Support;

/**
 * Server health written every minute by innodesk/server/native/server-status.sh (root cron) to
 * storage/app/server-status.json. PHP itself cannot read /proc or systemd under aaPanel's
 * open_basedir, so the panel only shows what that script measured, with its timestamp.
 */
class ServerStatus
{
    public static function read(): ?array
    {
        $file = storage_path('app/server-status.json');
        if (! is_file($file)) {
            return null;
        }
        $data = json_decode((string) file_get_contents($file), true);
        if (! is_array($data)) {
            return null;
        }
        $data['stale'] = (time() - (int) ($data['time'] ?? 0)) > 180;

        return $data;
    }
}
