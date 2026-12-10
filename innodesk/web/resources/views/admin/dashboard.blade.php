@extends('admin.layout', ['title' => 'Dashboard'])
@section('content')
@php $me = auth()->user(); @endphp
<div class="topline">
  <div><h1>{{ $me->seesAllSessions() ? 'Support overview' : 'My support work' }}</h1>
  <p>{{ now('Asia/Karachi')->format('l, d F Y') }} · Session data is reported by the InnoDesk Support app.</p></div>
  <div class="actions"><a class="btn btn-outline" href="{{ route('admin.sessions.index') }}">All sessions</a>
  @if ($me->canManageStaff())<a class="btn btn-primary" href="{{ route('admin.staff.create') }}">Add staff</a>@endif</div>
</div>

<div class="grid g-4">
  <div class="card kpi accent"><small><span class="dot on"></span>In session now</small><b class="num" data-live-count>{{ $stats['live'] }}</b><span>updated <span data-live-time>{{ pkt(now(), 'h:i A') }}</span></span></div>
  <div class="card kpi"><small>Sessions today</small><b class="num">{{ $stats['today'] }}</b><span>connected sessions since midnight</span></div>
  <div class="card kpi"><small>Last 30 days</small><b class="num">{{ $stats['month'] }}</b><span>{{ $stats['week'] }} in the last 7 days</span></div>
  <div class="card kpi"><small>Support time, 30 days</small><b class="num">{{ \App\Models\SupportSession::formatDuration($stats['month_seconds']) }}</b><span>{{ $stats['not_connected'] }} requests not connected</span></div>
</div>

<div class="card mt" data-live="{{ route('admin.live') }}">
  <div class="card-head"><h2>In session now</h2><span class="muted small">Refreshes every 15 seconds</span></div>
  <div class="table-wrap"><table>
    <thead><tr><th>Technician</th><th>Customer</th><th>Type</th><th>Connection</th><th>Since</th><th>Duration</th></tr></thead>
    <tbody>
      @foreach ($live as $s)
        <tr><td><a href="{{ route('admin.sessions.show', $s) }}"><b>{{ $s->user?->name }}</b></a></td>
          <td>{{ $s->customer?->business_name }}@if($s->customer)<br>@endif<span class="mono small muted">{{ trim(chunk_split($s->peer_id, 3, ' ')) }}</span></td>
          <td>{{ \App\Models\SupportSession::MODES[$s->mode] ?? $s->mode }}</td>
          <td><span class="badge {{ $s->connection === 'direct' ? 'green' : 'blue' }}">{{ $s->connection }}</span></td>
          <td class="num">{{ pkt($s->connected_at, 'h:i A') }}</td><td class="num"><b>{{ $s->durationLabel() }}</b></td></tr>
      @endforeach
    </tbody>
  </table></div>
  <div class="empty @if($live->count()) hidden @endif" data-live-empty>Nobody is in a session right now.</div>
</div>

<div class="grid g-2 mt">
  <div class="card">
    <div class="card-head"><h2>{{ $me->seesAllSessions() ? 'Staff performance' : 'My numbers' }}</h2><span class="muted small">Last 30 days</span></div>
    <div class="table-wrap"><table>
      <thead><tr><th>Staff</th><th>Today</th><th>30 days</th><th>Total time</th><th>Average</th><th>Last session</th></tr></thead>
      <tbody>
        @forelse ($perStaff as $p)
          <tr>
            <td><div class="who"><span class="avatar sm">{{ $p->initials() }}</span><div>
              @if($me->canManageStaff())<a href="{{ route('admin.staff.show', $p->id) }}"><b>{{ $p->name }}</b></a>@else<b>{{ $p->name }}</b>@endif
              <span class="muted small">{{ $p->roleLabel() }}</span></div></div></td>
            <td class="num">{{ $p->sessions_today }}</td>
            <td class="num"><b>{{ $p->sessions_30 }}</b></td>
            <td class="num">{{ \App\Models\SupportSession::formatDuration((int) $p->seconds_30) }}</td>
            <td class="num">{{ $p->sessions_30 ? \App\Models\SupportSession::formatDuration(intdiv((int) $p->seconds_30, $p->sessions_30)) : '–' }}</td>
            <td class="muted small">{{ $p->last_session_at ? pkt(\Carbon\Carbon::parse($p->last_session_at), 'd M, h:i A') : 'Never' }}</td>
          </tr>
        @empty
          <tr><td colspan="6" class="empty">No staff yet.</td></tr>
        @endforelse
      </tbody>
    </table></div>
  </div>
  <div class="card">
    <div class="card-head"><h2>Sessions per day</h2><span class="muted small">Last 14 days</span></div>
    @include('admin.partials.chart', ['days' => $days])
  </div>
</div>

<div class="grid g-2 mt">
  <div class="card">
    <div class="card-head"><h2>Recent sessions</h2><a class="small" href="{{ route('admin.sessions.index') }}">View all →</a></div>
    <div class="table-wrap"><table>
      <thead><tr><th>When</th><th>Technician</th><th>Customer</th><th>Result</th><th>Duration</th></tr></thead>
      <tbody>
        @forelse ($recent as $s)
          <tr><td class="small"><a href="{{ route('admin.sessions.show', $s) }}">{{ pkt($s->started_at, 'd M, h:i A') }}</a></td>
            <td>{{ $s->user?->name }}</td>
            <td>{{ $s->customer?->business_name ?? '' }} <span class="mono small muted">{{ trim(chunk_split($s->peer_id, 3, ' ')) }}</span></td>
            <td>@include('admin.partials.session-badges', ['s' => $s])</td><td class="num">{{ $s->durationLabel() }}</td></tr>
        @empty
          <tr><td colspan="5"><div class="empty"><img src="/img/innodesk-empty-sessions.svg" alt="">No sessions yet. They appear here when technicians use the InnoDesk Support app.</div></td></tr>
        @endforelse
      </tbody>
    </table></div>
  </div>
  @if ($me->seesAllSessions())
  <div class="card">
    <div class="card-head"><h2>Server</h2>
      @if ($server)<span class="muted small">measured {{ pkt(\Carbon\Carbon::createFromTimestamp($server['time']), 'h:i A') }}</span>@endif</div>
    @if (! $server)
      <p class="muted">No measurement yet. The server status job runs every minute once installed.</p>
    @else
      @if ($server['stale'])<div class="alert warn">The last measurement is older than 3 minutes.</div>@endif
      <div class="server-row"><span>ID server (hbbs)</span><span><span class="dot {{ $server['hbbs'] === 'active' ? 'on' : 'off' }}"></span> {{ $server['hbbs'] }}</span></div>
      <div class="server-row"><span>Relay (hbbr)</span><span><span class="dot {{ $server['hbbr'] === 'active' ? 'on' : 'off' }}"></span> {{ $server['hbbr'] }}</span></div>
      <div class="server-row"><span>Registered devices</span><b class="num">{{ $server['registered_devices'] ?? '–' }}</b></div>
      <div class="server-row"><span>Relay connections now</span><b class="num">{{ $server['relay_connections'] }}</b></div>
      @php $memPct = round(100 * (1 - $server['mem_available_kb'] / max(1, $server['mem_total_kb']))); $cpuPct = min(100, round(100 * $server['load'][0] / max(1, $server['cpus']))); @endphp
      <div class="server-row"><span>CPU load (1 min)</span><span class="num">{{ $server['load'][0] }} on {{ $server['cpus'] }} cores</span></div>
      <div class="meter"><svg viewBox="0 0 100 6" preserveAspectRatio="none"><rect width="{{ $cpuPct }}" height="6"/></svg></div>
      <div class="server-row"><span>Memory used</span><span class="num">{{ $memPct }}% of {{ round($server['mem_total_kb'] / 1048576, 1) }} GB</span></div>
      <div class="meter"><svg viewBox="0 0 100 6" preserveAspectRatio="none"><rect width="{{ $memPct }}" height="6"/></svg></div>
      <div class="server-row"><span>Disk used</span><span class="num">{{ $server['disk_used_pct'] }}% of {{ round($server['disk_total_kb'] / 1048576) }} GB</span></div>
      <div class="meter"><svg viewBox="0 0 100 6" preserveAspectRatio="none"><rect width="{{ (int) $server['disk_used_pct'] }}" height="6"/></svg></div>
      <div class="server-row"><span>Server up for</span><span class="num">{{ intdiv($server['uptime_s'], 86400) }} d {{ intdiv($server['uptime_s'] % 86400, 3600) }} h</span></div>
    @endif
  </div>
  @endif
</div>
@endsection
