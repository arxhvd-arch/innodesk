@extends('layouts.app')
@php
  $breadcrumbs = [['Home', '/'], ['FAQ', '/faq']];
  $schema = [[
    '@type' => 'FAQPage',
    'mainEntity' => array_map(fn ($qa) => [
      '@type' => 'Question',
      'name' => $qa[0],
      'acceptedAnswer' => ['@type' => 'Answer', 'text' => $qa[1]],
    ], config('site.faq')),
  ]];
@endphp
@section('content')
@include('partials.page-hero', [
  'crumbs' => [['FAQ', '/faq']],
  'kicker' => 'FAQ',
  'heading' => 'Questions, <span class="grad">answered</span>',
  'lead' => 'Everything customers usually ask about InnoDesk, safety and remote support.',
])
@include('partials.faq')
@endsection
