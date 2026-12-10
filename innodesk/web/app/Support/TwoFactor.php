<?php

namespace App\Support;

use BaconQrCode\Renderer\Image\SvgImageBackEnd;
use BaconQrCode\Renderer\ImageRenderer;
use BaconQrCode\Renderer\RendererStyle\RendererStyle;
use BaconQrCode\Writer;
use PragmaRX\Google2FA\Google2FA;

/** TOTP (Google Authenticator compatible). QR codes are rendered locally as SVG. */
class TwoFactor
{
    public static function engine(): Google2FA
    {
        $g = new Google2FA;
        $g->setWindow(1); // accept the previous/next 30 s code for clock drift

        return $g;
    }

    public static function newSecret(): string
    {
        return self::engine()->generateSecretKey(32);
    }

    public static function verify(?string $secret, ?string $code): bool
    {
        $code = preg_replace('/\D/', '', (string) $code);
        if (! $secret || strlen($code) !== 6) {
            return false;
        }

        return (bool) self::engine()->verifyKey($secret, $code);
    }

    public static function qrSvg(string $email, string $secret): string
    {
        $uri = self::engine()->getQRCodeUrl('InnoDesk', $email, $secret);
        $writer = new Writer(new ImageRenderer(new RendererStyle(220, 1), new SvgImageBackEnd));

        return $writer->writeString($uri);
    }
}
