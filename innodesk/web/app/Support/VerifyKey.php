<?php

namespace App\Support;

/**
 * Ed25519 key that signs "verified technician" answers for InnoDesk Quick Support. The public key
 * is compiled into the apps (INNODESK_VERIFY_KEY), so a forged or intercepted answer is rejected
 * even if TLS were broken. The secret key stays in storage/app (never in git or the web root).
 */
final class VerifyKey
{
    public static function path(): string
    {
        return (string) config('site.verify_key_path');
    }

    public static function secret(): ?string
    {
        $p = self::path();
        if (! is_file($p)) {
            return null;
        }
        $raw = base64_decode(trim((string) file_get_contents($p)), true);

        return ($raw !== false && strlen($raw) === SODIUM_CRYPTO_SIGN_SECRETKEYBYTES) ? $raw : null;
    }

    public static function publicKey(): ?string
    {
        $s = self::secret();

        return $s ? base64_encode(sodium_crypto_sign_publickey_from_secretkey($s)) : null;
    }

    public static function sign(string $message): ?string
    {
        $s = self::secret();

        return $s ? base64_encode(sodium_crypto_sign_detached($message, $s)) : null;
    }
}
