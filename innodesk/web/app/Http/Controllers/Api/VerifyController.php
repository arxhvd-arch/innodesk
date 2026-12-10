<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\AuditLog;
use App\Models\CustomerDevice;
use App\Models\SupportSession;
use App\Support\VerifyKey;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Cache;

/**
 * Called by InnoDesk Quick Support when a connection request arrives: "is the device asking to
 * connect to me operated by a signed-in Innobrains staff member right now?"
 *
 * The answer is yes only when that staff member's InnoDesk Support app reported, within the last
 * few minutes, that it is opening a session from that technician device ID to this customer ID,
 * and the account is active. The caller must know both IDs, and the answer only carries the
 * staff member's display name and role. It is signed with the portal's Ed25519 key; the apps
 * check the signature with the public key compiled into them.
 */
class VerifyController extends Controller
{
    private const WINDOW_MINUTES = 5;
    private const VALID_SECONDS = 600;

    public function __invoke(Request $request)
    {
        $d = $request->validate([
            'customer_peer_id' => ['required', 'string', 'max:32'],
            'technician_peer_id' => ['required', 'string', 'max:32'],
        ]);
        if (! VerifyKey::secret()) {
            return response()->json(['verified' => false, 'code' => 'not_configured'], 503);
        }
        $customer = CustomerDevice::normalize($d['customer_peer_id']);
        $tech = CustomerDevice::normalize($d['technician_peer_id']);

        $s = SupportSession::with('user')
            ->where('peer_id', $customer)
            ->where('technician_peer_id', $tech)
            ->whereNull('ended_at')
            ->where('started_at', '>=', now()->subMinutes(self::WINDOW_MINUTES))
            ->latest('started_at')
            ->first();
        $u = $s?->user;
        if (! $s || ! $u || $u->trashed() || ! $u->is_active) {
            return response()->json(['verified' => false]);
        }

        $now = now()->getTimestamp();
        $payload = json_encode([
            'v' => 1,
            'customer' => $customer,
            'technician_peer' => $tech,
            'name' => $u->name,
            'role' => $u->roleLabel(),
            'company' => 'Innobrains Technologies',
            'iat' => $now,
            'exp' => $now + self::VALID_SECONDS,
        ], JSON_UNESCAPED_SLASHES | JSON_UNESCAPED_UNICODE);

        if (! $s->verified) {
            $s->forceFill(['verified' => true])->save();
        }
        if (Cache::add("verify-logged:{$s->id}", 1, 3600)) {
            AuditLog::record('session.verified', $s, ['customer' => $customer, 'technician_peer' => $tech], $u);
        }

        return response()->json(['verified' => true, 'payload' => $payload, 'signature' => VerifyKey::sign($payload)]);
    }
}
