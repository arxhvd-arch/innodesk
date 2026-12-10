{{-- Product illustration widgets drawn in HTML/CSS from the real InnoDesk screens. Sample IDs only. --}}
@switch($mock)

@case('hero')
<div class="hero-visual" aria-hidden="true">
  <div class="mock-window">
    <div class="mock-titlebar"><i></i><i></i><i></i><span>InnoDesk Quick Support</span><em class="status-dot">Ready</em></div>
    <div class="mock-qs">
      <div class="mock-qs-hero">
        <img src="/img/icons/monitor.svg" alt="" width="18" height="18" class="invert">
        <span>Remote support</span>
      </div>
      <div class="mock-qs-card">
        <small>YOUR SUPPORT ID</small>
        <strong class="num">418 552 903</strong>
        <span class="mock-btn">Copy ID</span>
      </div>
      <ol class="mock-steps">
        <li><b>Share your ID</b><span>Tell it to your technician</span></li>
        <li><b>Approve the request</b><span>Nothing is shared before</span></li>
        <li><b>Stay in control</b><span>End the session any time</span></li>
      </ol>
    </div>
  </div>
  <div class="float-card fc-request">
    <span class="avatar">AI</span>
    <div><small>Support request</small><b>Ahmed · Innobrains</b></div>
    <span class="mini-accept">Accept</span>
  </div>
  <div class="float-card fc-secure">
    <span class="ic ok"><img src="/img/icons/lock.svg" alt="" width="16" height="16" class="invert"></span>
    <div><small>Session</small><b>End-to-end encrypted</b></div>
  </div>
  <div class="float-card fc-direct">
    <span class="live"></span><div><small>Connection</small><b>Direct connection</b></div>
  </div>
</div>
@break

@case('permissions')
<div class="widget perm-widget" aria-hidden="true">
  <div class="widget-head"><b>Allow</b><small>Screen view always included</small></div>
  @foreach ([['mouse','Control mouse and keyboard',true],['clipboard','Clipboard',false],['folder','Transfer files',false],['volume','Computer audio',false]] as [$ic,$label,$on])
    <div class="perm-row @if($on) on @endif">
      <span class="perm-ic"><img src="/img/icons/{{ $ic }}.svg" alt="" width="16" height="16"></span>
      <span>{{ $label }}</span>
      <span class="switch @if($on) on @endif"></span>
    </div>
  @endforeach
  <div class="widget-foot"><span>Declines automatically in</span><b class="num">0:47</b></div>
</div>
@break

@case('connection')
<div class="widget conn-widget" aria-hidden="true">
  <div class="conn-ends">
    <div class="conn-end"><img src="/img/icons/monitor.svg" alt="" width="22" height="22"><b>Technician</b><small>InnoDesk Support</small></div>
    <div class="conn-line"><span class="pulse"></span><em>Direct</em></div>
    <div class="conn-end"><img src="/img/icons/monitor.svg" alt="" width="22" height="22"><b>Your PC</b><small>Quick Support</small></div>
  </div>
  <div class="conn-alt"><img src="/img/icons/relay.svg" alt="" width="15" height="15"> No direct route? It switches to the Innobrains relay automatically.</div>
</div>
@break

@case('transfer')
<div class="widget xfer-widget" aria-hidden="true">
  <div class="xfer-row"><img src="/img/icons/folder.svg" alt="" width="16" height="16"><span>backup-2026-12.zip</span><b class="num">64%</b></div>
  <div class="bar"><i style="width:64%"></i></div>
  <div class="xfer-row done"><img src="/img/icons/check.svg" alt="" width="16" height="16"><span>printer-driver.exe</span><b>Done</b></div>
</div>
@break

@case('chat')
<div class="widget chat-widget" aria-hidden="true">
  <div class="bubble them">Please open the Reports menu.</div>
  <div class="bubble me">Done, it is open now.</div>
</div>
@break

@endswitch
