@extends('layouts.app')
@php
  $s = config('site');
  $breadcrumbs = [['Home', '/'], ['How it works', '/how-it-works']];
  $schema = [[
    '@type' => 'HowTo',
    'name' => 'How to get remote support from Innobrains with InnoDesk',
    'description' => $page['description'],
    'totalTime' => 'PT5M',
    'tool' => [['@type' => 'HowToTool', 'name' => 'InnoDesk Quick Support for Windows']],
    'step' => [
      ['@type' => 'HowToStep', 'position' => 1, 'name' => 'Download and open Quick Support', 'text' => 'Download InnoDesk Quick Support from innodesk.innobrains.pk/download and open it. Nothing is installed.', 'url' => $s['url'].'/how-it-works#step-1'],
      ['@type' => 'HowToStep', 'position' => 2, 'name' => 'Contact Innobrains and share your ID', 'text' => 'Call or WhatsApp Innobrains on '.$s['phone_display'].' and read out the 9-digit support ID shown in Quick Support.', 'url' => $s['url'].'/how-it-works#step-2'],
      ['@type' => 'HowToStep', 'position' => 3, 'name' => 'Review and accept the request', 'text' => 'When the technician connects, check the request, choose the permissions and press Accept.', 'url' => $s['url'].'/how-it-works#step-3'],
      ['@type' => 'HowToStep', 'position' => 4, 'name' => 'End the session', 'text' => 'Press Disconnect in the session window, or close InnoDesk, when you are done.', 'url' => $s['url'].'/how-it-works#step-4'],
    ],
  ]];
@endphp
@section('content')
@include('partials.page-hero', [
  'crumbs' => [['How it works', '/how-it-works']],
  'kicker' => 'How it works',
  'heading' => 'From a problem to a fix, <span class="grad">in four steps</span>',
  'lead' => 'No setup, no account and nothing to configure. Quick Support already knows how to reach Innobrains.',
])

<section class="section">
  <div class="wrap timeline">
    @foreach ([
      ['Download and open Quick Support', 'Download InnoDesk Quick Support and open the file. It starts straight away; nothing is installed on your computer.', 'shot-quick-support-light.png', 'Get Quick Support', route('download')],
      ['Contact Innobrains and share your ID', 'Call or WhatsApp us on '.$s['phone_display'].'. Read out the 9-digit support ID shown at the top of Quick Support.', null, 'WhatsApp Innobrains', $s['whatsapp']],
      ['Review and accept the request', 'A request appears with the name the technician entered, the type of access and switches for each permission. Choose what to allow and press Accept. If you do nothing, the request is declined after 60 seconds.', 'shot-incoming-request-light.png', null, null],
      ['Watch the fix, then end the session', 'Follow along on your screen. A session window stays visible the whole time; press Disconnect or close InnoDesk when you are done.', null, null, null],
    ] as [$title, $text, $img, $btn, $href])
      <article class="t-step" id="step-{{ $loop->iteration }}">
        <span class="t-num">{{ $loop->iteration }}</span>
        <div class="t-body card">
          <div>
            <h2>{{ $title }}</h2>
            <p class="muted">{{ $text }}</p>
            @if ($btn)<a class="btn btn-primary" href="{{ $href }}" @if(str_starts_with($href,'https://wa.me')) rel="noopener" @endif>{{ $btn }}</a>@endif
          </div>
          @if ($img)<img class="t-img" src="/img/{{ $img }}" alt="{{ $title }}" width="380" height="600" loading="lazy">@endif
        </div>
      </article>
    @endforeach
  </div>
</section>
@include('partials.faq', ['limit' => 5, 'class' => 'tint'])
@endsection
