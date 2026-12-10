<?php

namespace App\Console\Commands;

use App\Support\VerifyKey;
use Illuminate\Console\Command;

class VerifyKeyCommand extends Command
{
    protected $signature = 'innodesk:verify-key {--generate : Create the key if it does not exist}';

    protected $description = 'Show (or create) the public key that InnoDesk apps use to check "verified technician" answers';

    public function handle(): int
    {
        $path = VerifyKey::path();
        if (! VerifyKey::secret()) {
            if (! $this->option('generate')) {
                $this->error("No signing key at {$path}. Run with --generate to create one.");

                return self::FAILURE;
            }
            if (is_file($path)) {
                $this->error("{$path} exists but is not a valid key. Not overwriting it.");

                return self::FAILURE;
            }
            @mkdir(dirname($path), 0750, true);
            $kp = sodium_crypto_sign_keypair();
            $old = umask(0077);
            file_put_contents($path, base64_encode(sodium_crypto_sign_secretkey($kp))."\n");
            umask($old);
            chmod($path, 0600);
            $this->info("Created {$path}");
        }
        $this->line('INNODESK_VERIFY_KEY='.VerifyKey::publicKey());

        return self::SUCCESS;
    }
}
