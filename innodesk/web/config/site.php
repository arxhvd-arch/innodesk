<?php

// Single source of truth for the InnoDesk website: identity, contact, navigation, page SEO,
// products, FAQ. Used by the Blade views, JSON-LD, sitemap.xml, llms.txt and llms-full.txt.
// Only factual statements about InnoDesk belong here: no invented statistics or testimonials.

// Current Quick Support release (written by tools/release_manifest.py). Read when the config is
// cached, which deploy.sh does after placing a release, so the copy below follows what is
// actually downloadable (for example, Mac is only mentioned once a Mac build is published).
$release = (static function () {
    $f = dirname(__DIR__).'/public/downloads/latest.json';

    return is_file($f) ? (json_decode((string) file_get_contents($f), true) ?: []) : [];
})();
$hasMac = isset($release['files']['quick-mac']);
$platforms = $hasMac ? 'Windows 10 and 11 (64-bit) and macOS 11 or later' : 'Windows 10 and Windows 11 (64-bit)';

return [
    'name' => 'InnoDesk',
    'tagline' => 'Remote Support. Simplified.',
    'company' => 'Innobrains Technologies',
    'url' => rtrim(env('APP_URL', 'https://innodesk.innobrains.pk'), '/'),
    'company_url' => 'https://innobrains.pk',
    'locale' => 'en_PK',
    'phone_display' => '0312 6525394',
    'phone_e164' => '+923126525394',
    'whatsapp' => 'https://wa.me/923126525394',
    'version' => is_string($release['version'] ?? null) && preg_match('/^\d+\.\d+\.\d+$/', $release['version'])
        ? $release['version'] : '1.0.0',
    'has_mac' => $hasMac,
    // Authenticator (TOTP) for staff sign-in: optional per user unless this is true.
    'require_2fa' => (bool) env('INNODESK_REQUIRE_2FA', false),
    // Staff downloads: let nginx send the file (internal location /_innodesk_releases/).
    // Ed25519 secret key that signs "verified technician" answers (php artisan innodesk:verify-key).
    'verify_key_path' => env('INNODESK_VERIFY_KEY_PATH', storage_path('app/verify-ed25519.key')),
    'x_accel' => (bool) env('INNODESK_X_ACCEL', false),
    // Public installers are served through Cloudflare's cache (download.innobrains.pk, proxied).
    'download_host' => rtrim(env('DOWNLOAD_HOST', 'https://download.innobrains.pk'), '/'),
    'platform' => $platforms,

    'nav' => [
        ['label' => 'Product', 'children' => [
            ['label' => 'Features', 'route' => 'features', 'desc' => 'Everything InnoDesk does in a session'],
            ['label' => 'How it works', 'route' => 'how', 'desc' => 'From download to a solved problem'],
            ['label' => 'Security and privacy', 'route' => 'security', 'desc' => 'Consent, encryption and the private network'],
        ]],
        ['label' => 'Products', 'children' => 'products'],
        ['label' => 'Help', 'children' => [
            ['label' => 'Get support', 'route' => 'support', 'desc' => 'Call or WhatsApp Innobrains'],
            ['label' => 'FAQ', 'route' => 'faq', 'desc' => 'Answers to common questions'],
            ['label' => 'Licence and open source', 'route' => 'legal', 'desc' => 'AGPL-3.0, source code and privacy'],
        ]],
    ],

    // route name => [path, title, description, sitemap priority]
    'pages' => [
        'home' => ['/', 'InnoDesk: Remote Support for Innobrains Customers in Pakistan',
            'Free remote support from Innobrains for AgroPOS, MediPOS, BooksPOS, MartPOS and EduBrains. Private, encrypted, and every session needs your approval.', '1.0'],
        'features' => ['/features', 'Features: Remote Control, File Transfer and Chat | InnoDesk',
            'Remote control, view-only sessions, file transfer, chat, multiple monitors and adaptive quality. See what InnoDesk can do in a support session.', '0.9'],
        'how' => ['/how-it-works', 'How InnoDesk Remote Support Works | Innobrains',
            'Download Quick Support, share your 9-digit ID, approve the request. How a remote support session with Innobrains works, step by step.', '0.9'],
        'security' => ['/security', 'Security and Privacy: Your Approval, Every Session | InnoDesk',
            'Every InnoDesk session needs your approval, is encrypted end to end and runs on the private Innobrains server. Permissions and data handling explained.', '0.9'],
        'download' => ['/download', 'Download InnoDesk Quick Support for '.($hasMac ? 'Windows and Mac' : 'Windows').' | Innobrains',
            'Download InnoDesk Quick Support for '.($hasMac ? 'Windows 10 and 11 or macOS' : 'Windows 10 and 11').'. No installation, no account. Get remote help from Innobrains Technologies in minutes.', '1.0'],
        'products' => ['/products', 'Remote Support for Innobrains Software | InnoDesk',
            'Remote support for AgroPOS, MediPOS, BooksPOS, MartPOS and EduBrains, delivered by Innobrains technicians with InnoDesk.', '0.8'],
        'support' => ['/support', 'Contact Innobrains Support: Phone and WhatsApp | InnoDesk',
            'Contact Innobrains support on 0312 6525394 by phone or WhatsApp. Get remote help on your computer with InnoDesk Quick Support.', '0.8'],
        'faq' => ['/faq', 'InnoDesk FAQ: Remote Support Questions Answered',
            'Is InnoDesk safe? Do I need to install anything? Can someone connect without my permission? Answers to the most common InnoDesk questions.', '0.8'],
        'legal' => ['/legal', 'Licence, Open Source and Privacy | InnoDesk',
            'InnoDesk is based on RustDesk (AGPL-3.0). Licence, source code availability and privacy information.', '0.4'],
    ],

    'products' => [
        'agropos' => ['name' => 'AgroPOS', 'kind' => 'agri retail',
            'summary' => 'Point of sale for agricultural supply businesses.',
            'help' => ['Installing AgroPOS on a new counter or replacement PC', 'Receipt printer and barcode scanner setup', 'Updates and moving data to a new computer', 'Walking staff through daily tasks on their own screen']],
        'medipos' => ['name' => 'MediPOS', 'kind' => 'pharmacy',
            'summary' => 'Point of sale for pharmacies and medical stores.',
            'help' => ['Installing MediPOS on a counter or back-office PC', 'Receipt printer and barcode scanner setup', 'Updates and moving data to a new computer', 'Showing staff how to complete a task, live']],
        'bookspos' => ['name' => 'BooksPOS', 'kind' => 'bookshop and stationery',
            'summary' => 'Point of sale for bookshops and stationers.',
            'help' => ['Installing BooksPOS on a new counter', 'Receipt printer and barcode scanner setup', 'Updates and moving data to a new computer', 'Guided help with day-to-day tasks']],
        'martpos' => ['name' => 'MartPOS', 'kind' => 'supermarket and mart',
            'summary' => 'Point of sale for marts and supermarkets.',
            'help' => ['Setting up additional counters', 'Receipt printer, cash drawer and scanner setup', 'Updates and moving data to a new computer', 'Training cashiers on their own screen']],
        'edubrains' => ['name' => 'EduBrains', 'kind' => 'school management',
            'summary' => 'School management software.',
            'help' => ['Installing EduBrains on office computers', 'Printer setup for reports and vouchers', 'Updates and moving data to a new computer', 'Guided help for office staff']],
    ],

    'faq' => [
        ['Is InnoDesk free?', 'Yes. InnoDesk Quick Support is free for Innobrains customers. It is how our technicians help you remotely with Innobrains software.'],
        ['Do I need to install InnoDesk?', 'No. Quick Support is a single program'.($hasMac ? ' for Windows 10 and 11 and for macOS' : ' for Windows 10 and 11').'. Open it and it is ready; there is nothing to install and no account to create.'],
        ['Can someone connect to my computer without my permission?', 'No. Every session needs your approval on the request window. Your device ID alone does not let anyone connect. A request that you do not answer is declined automatically after 60 seconds.'],
        ['What can the technician do once connected?', 'Only what you allow. Mouse and keyboard control, clipboard, file transfer and audio are separate permissions. Clipboard, file transfer and audio start switched off, and you can change any permission during the session.'],
        ['How do I end a session?', 'Click Disconnect in the session window that stays on your screen, or close InnoDesk. Closing Quick Support also stops your computer from accepting new requests.'],
        ['Is the connection secure?', 'Yes. Sessions are encrypted end to end using the open-source RustDesk technology InnoDesk is built on, and they run over the private Innobrains server rather than a public service.'],
        ['Why does Windows show "Windows protected your PC"?', 'This version of InnoDesk is not yet code-signed, so Windows SmartScreen does not recognise the publisher. Make sure you downloaded it from innodesk.innobrains.pk, click More info, then Run anyway. The download page lists the SHA-256 checksum of each file.'],
        ['Does InnoDesk work on slow or mobile internet?', 'InnoDesk connects directly between the two computers when the network allows it and through the Innobrains relay when it does not, adjusting image quality to the connection.'],
        ['Which computers are supported?', $hasMac
            ? 'Windows 10 and Windows 11 (64-bit), and Macs with macOS 11 or later, Intel or Apple silicon. On a Mac, allow Screen Recording and Accessibility for InnoDesk Quick Support when macOS asks.'
            : 'Windows 10 and Windows 11, 64-bit.'],
        ['Is InnoDesk open source?', 'InnoDesk is a modified version of RustDesk and is distributed under the GNU Affero General Public License v3. The source code is available from Innobrains on request.'],
    ],
];
