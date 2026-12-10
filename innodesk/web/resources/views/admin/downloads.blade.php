@extends('admin.layout', ['title' => 'Downloads'])
@section('content')
<div class="topline"><div><h1>Downloads</h1><p>InnoDesk Support is for Innobrains staff only. Do not share these files or links with customers.</p></div></div>
@php $files = $release['files'] ?? []; @endphp
<div class="grid g-2e">
  @foreach ([['support-msi', 'InnoDesk Support · Installer (MSI)', 'Recommended. Installs for all users with a Start menu entry and uninstaller. Needs administrator approval.', 'btn-primary'],
             ['support-exe', 'InnoDesk Support · Portable', 'Runs without installing. It can install itself later from its own window.', 'btn-outline']] as [$key, $title, $text, $btn])
    <div class="card">
      <div class="who"><img src="/img/icon-support.png" alt="" width="48" height="48"><div><h2>{{ $title }}</h2><span class="muted small">Windows 10 and 11, 64-bit</span></div></div>
      <p class="muted mt">{{ $text }}</p>
      @if ($f = $files[$key] ?? null)
        <a class="btn {{ $btn }}" href="{{ route('admin.downloads.file', $key) }}">Download {{ \App\Http\Controllers\Admin\DownloadController::FILES[$key] }}</a>
        <dl class="kv mt small">
          <dt>Version</dt><dd>{{ $release['version'] }}</dd>
          <dt>Size</dt><dd>{{ number_format($f['size'] / 1048576, 1) }} MB</dd>
          <dt>Built</dt><dd>{{ $release['built'] }}</dd>
          <dt>SHA-256</dt><dd class="mono">{{ $f['sha256'] }}</dd>
        </dl>
      @else
        <div class="alert warn">Not uploaded yet.</div>
      @endif
    </div>
  @endforeach
</div>
<div class="card mt">
  <h2>Quick Support (for customers)</h2>
  <p class="muted">Send customers this public link: <a href="{{ route('download') }}">{{ route('download') }}</a></p>
  @if ($q = $quick['files']['quick-exe'] ?? null)<p class="small muted">Current version {{ $quick['version'] }}, {{ number_format($q['size'] / 1048576, 1) }} MB.</p>@endif
</div>
<div class="alert info mt">Windows may say "Windows protected your PC" because these builds are not code-signed yet. Click <b>More info</b>, then <b>Run anyway</b>.</div>
@endsection
