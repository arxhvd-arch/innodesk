@php $oc = ['connected' => 'green', 'pending' => 'amber', 'rejected' => 'red', 'failed' => 'red', 'cancelled' => '']; @endphp
<span class="badge {{ $oc[$s->outcome] ?? '' }}">{{ \App\Models\SupportSession::OUTCOMES[$s->outcome] ?? $s->outcome }}</span>
