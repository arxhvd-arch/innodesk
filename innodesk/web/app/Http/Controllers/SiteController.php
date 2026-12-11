<?php

namespace App\Http\Controllers;

use Illuminate\Http\Response;

class SiteController extends Controller
{
    /** Render a static marketing page with its SEO metadata from config/site.php. */
    public function page(string $name)
    {
        return view("pages.$name", ['page' => $this->meta($name)]);
    }

    public function download(\Illuminate\Http\Request $request)
    {
        return response()
            ->view('pages.download', [
                'page' => $this->meta('download'),
                'release' => self::release(public_path('downloads/latest.json')),
                'platform' => self::platform((string) $request->userAgent()),
            ])
            // The page offers the visitor's own platform first.
            ->header('Vary', 'User-Agent');
    }

    /**
     * Visitor's platform from the User-Agent (the page's script refines iPad, which reports a Mac
     * user agent). Only used to order the downloads; nothing is stored.
     */
    public static function platform(string $ua): string
    {
        return match (true) {
            str_contains($ua, 'Windows NT') => 'windows',
            str_contains($ua, 'Android') => 'android',
            (bool) preg_match('/iPhone|iPad|iPod/', $ua) => 'ios',
            str_contains($ua, 'CrOS') => 'chromeos',
            (bool) preg_match('/Macintosh|Mac OS X/', $ua) => 'mac',
            str_contains($ua, 'Linux') => 'linux',
            default => 'other',
        };
    }

    public function product(string $slug)
    {
        $products = config('site.products');
        abort_unless(isset($products[$slug]), 404);
        $p = $products[$slug];

        return view('pages.product', [
            'slug' => $slug,
            'product' => $p,
            'page' => [
                'name' => 'product',
                'path' => "/products/$slug",
                'title' => "Remote Support for {$p['name']} | InnoDesk by Innobrains",
                'description' => "Get remote help with {$p['name']} from Innobrains technicians. Share your InnoDesk ID, approve the session and we fix it on your screen.",
            ],
        ]);
    }

    public function sitemap(): Response
    {
        $base = config('site.url');
        $urls = [];
        foreach (config('site.pages') as [$path, , , $priority]) {
            $urls[] = [$base.$path, $priority];
        }
        foreach (array_keys(config('site.products')) as $slug) {
            $urls[] = ["$base/products/$slug", '0.7'];
        }
        $xml = '<?xml version="1.0" encoding="UTF-8"?>'."\n".
            '<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">'."\n";
        foreach ($urls as [$loc, $priority]) {
            $xml .= "  <url><loc>".e($loc)."</loc><changefreq>monthly</changefreq><priority>$priority</priority></url>\n";
        }
        $xml .= "</urlset>\n";

        return response($xml, 200, ['Content-Type' => 'application/xml; charset=UTF-8']);
    }

    public function robots(): Response
    {
        $base = config('site.url');
        $txt = "User-agent: *\nAllow: /\nDisallow: /admin/\n\nSitemap: $base/sitemap.xml\n";

        return response($txt, 200, ['Content-Type' => 'text/plain; charset=UTF-8']);
    }

    /** llms.txt: a short, link-rich summary for language models (https://llmstxt.org). */
    public function llms(): Response
    {
        $s = config('site');
        $b = $s['url'];
        $md = "# {$s['name']}\n\n> {$s['name']} is the remote support tool of {$s['company']} (Pakistan). "
            ."Customers run InnoDesk Quick Support on ".(config('site.has_mac') ? 'Windows or a Mac' : 'Windows').", share a 9-digit ID with an Innobrains technician, "
            ."and approve the session. Sessions are encrypted end to end and run over Innobrains' private server. "
            ."InnoDesk is based on the open-source RustDesk (AGPL-3.0).\n\n"
            ."Support contact: {$s['phone_display']} (phone and WhatsApp). Platform: {$s['platform']}.\n\n"
            ."## Pages\n\n";
        foreach ($s['pages'] as $name => [$path, $title, $desc]) {
            $md .= "- [$title]($b$path): $desc\n";
        }
        $md .= "\n## Products supported\n\n";
        foreach ($s['products'] as $slug => $p) {
            $md .= "- [{$p['name']}]($b/products/$slug): {$p['summary']}\n";
        }
        $md .= "\n## Optional\n\n- [Full text for language models]($b/llms-full.txt)\n";

        return response($md, 200, ['Content-Type' => 'text/markdown; charset=UTF-8']);
    }

    /** llms-full.txt: the essential facts and the full FAQ in one Markdown document. */
    public function llmsFull(): Response
    {
        $s = config('site');
        $release = self::release(public_path('downloads/latest.json'));
        $md = "# {$s['name']}: complete reference\n\n"
            ."{$s['name']} ({$s['tagline']}) is the remote support application of {$s['company']}, a Pakistani software company "
            ."that makes AgroPOS, MediPOS, BooksPOS, MartPOS and EduBrains.\n\n"
            ."## Editions\n\n"
            ."- InnoDesk Quick Support: for customers. Runs on ".(config('site.has_mac') ? 'Windows and macOS' : 'Windows')." without installation, needs no account, can only receive "
            ."support (it cannot connect to other computers). Download: {$s['url']}/download\n"
            ."- InnoDesk Support: for Innobrains technicians only.\n\n"
            ."## How a session works\n\n"
            ."1. The customer opens Quick Support and reads the 9-digit support ID to the technician by phone or WhatsApp.\n"
            ."2. The technician connects. The customer sees a request with the requester's name (marked as not verified), "
            ."the access type and permission switches.\n"
            ."3. The customer accepts. Unanswered requests are declined after 60 seconds. The customer can disconnect at any time.\n\n"
            ."## Security facts\n\n"
            ."- Every session requires the customer's approval; a device ID alone does not grant access.\n"
            ."- Clipboard, file transfer and audio permissions start switched off.\n"
            ."- Connections are encrypted end to end; the relay forwards encrypted data only.\n"
            ."- InnoDesk connects only to the Innobrains server, never to public RustDesk servers.\n"
            ."- The server does not record screens, keystrokes, clipboard contents or transferred files.\n\n";
        if ($release) {
            $md .= "## Current release\n\nVersion {$release['version']}, released {$release['built']}.\n\n";
        }
        $md .= "## Frequently asked questions\n\n";
        foreach ($s['faq'] as [$q, $a]) {
            $md .= "### $q\n\n$a\n\n";
        }
        $md .= "## Contact\n\n{$s['company']} support: {$s['phone_display']} (phone and WhatsApp), {$s['url']}/support\n\n"
            ."## Licence\n\nInnoDesk is a modified version of RustDesk (Copyright Purslane Tech Pte. Ltd. and contributors), "
            ."distributed under the GNU AGPL v3. Source code available from Innobrains on request.\n";

        return response($md, 200, ['Content-Type' => 'text/markdown; charset=UTF-8']);
    }

    private function meta(string $name): array
    {
        [$path, $title, $description] = config("site.pages.$name");

        return compact('name', 'path', 'title', 'description');
    }

    /** Release manifest written by the deploy step (size and SHA-256 of each installer). */
    public static function release(string $file): ?array
    {
        if (! is_file($file)) {
            return null;
        }
        $data = json_decode((string) file_get_contents($file), true);

        return is_array($data) ? $data : null;
    }
}
