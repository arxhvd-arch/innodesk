<?php

namespace App\Console\Commands;

use App\Http\Controllers\SiteController;
use Illuminate\Console\Command;

/**
 * Renders the staff download page to public/staff/index.html.
 *
 * /staff/ is protected by HTTP basic auth in nginx, which only covers files served from that
 * folder. Rendering the page to a static file (instead of a Laravel route) means no PHP route can
 * expose it around the password.
 */
class BuildStaffPage extends Command
{
    protected $signature = 'site:staff-page';

    protected $description = 'Render the protected staff download page to public/staff/index.html';

    public function handle(): int
    {
        $release = SiteController::release(public_path('staff/downloads/latest.json'));
        $html = view('pages.staff', [
            'page' => [
                'name' => 'staff',
                'path' => '/staff/',
                'title' => 'InnoDesk Support · Staff download',
                'description' => 'InnoDesk Support edition for Innobrains technicians.',
            ],
            'release' => $release,
        ])->render();

        @mkdir(public_path('staff'), 0755, true);
        file_put_contents(public_path('staff/index.html'), $html);
        $this->info('Wrote public/staff/index.html'.($release ? " (version {$release['version']})" : ' (no release manifest yet)'));

        return self::SUCCESS;
    }
}
