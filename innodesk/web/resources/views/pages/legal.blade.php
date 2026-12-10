@extends('layouts.app')
@php $s = config('site'); $breadcrumbs = [['Home', '/'], ['Licence and privacy', '/legal']]; @endphp
@section('content')
@include('partials.page-hero', [
  'crumbs' => [['Licence and privacy', '/legal']],
  'kicker' => 'Legal',
  'heading' => 'Licence, open source <span class="grad">and privacy</span>',
  'lead' => 'InnoDesk is distributed by Innobrains Technologies for remote technical support of its customers.',
])
<section class="section">
  <div class="wrap prose">
    <h2 id="licence">Based on RustDesk</h2>
    <p>InnoDesk is a modified version of <a href="https://github.com/rustdesk/rustdesk" rel="noopener">RustDesk</a>, Copyright © Purslane Tech Pte. Ltd. and the RustDesk contributors, licensed under the <a href="https://www.gnu.org/licenses/agpl-3.0.html" rel="noopener">GNU Affero General Public License version 3</a> (AGPL-3.0). InnoDesk, including the changes made by Innobrains Technologies, is distributed under the same licence. InnoDesk is not made, endorsed or supported by Purslane Tech Pte. Ltd.</p>
    <p>The InnoDesk server runs the unmodified <a href="https://github.com/rustdesk/rustdesk-server" rel="noopener">RustDesk Server OSS</a> (AGPL-3.0).</p>
    <p>This program is distributed in the hope that it will be useful, but WITHOUT ANY WARRANTY; without even the implied warranty of MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the GNU Affero General Public License for details.</p>

    <h2 id="source">Source code</h2>
    <p>The complete corresponding source code of each InnoDesk version is available from Innobrains Technologies on request, for at least three years after you receive that version. Contact Innobrains support on <a href="tel:{{ $s['phone_e164'] }}">{{ $s['phone_display'] }}</a>.</p>
    <p>InnoDesk includes other open-source components under their own licences; their notices are shown in the application. This website uses the Inter and Plus Jakarta Sans typefaces under the <a href="/fonts/OFL-Inter.txt">SIL Open Font License</a>.</p>

    <h2 id="privacy">Privacy</h2>
    <ul>
      <li>To make your computer reachable, InnoDesk registers a device ID, a public key and the network address it connects from with the Innobrains server.</li>
      <li>A remote session starts only after the person at the computer accepts it. The connection is encrypted between the two computers; when it passes through the Innobrains relay, the relay forwards encrypted data it cannot read.</li>
      <li>The InnoDesk server does not record screens, keystrokes, clipboard contents or transferred files.</li>
      <li>InnoDesk does not connect to RustDesk's public servers.</li>
      <li>This website sets no tracking cookies and loads no third-party scripts or fonts.</li>
    </ul>
    <p>Questions: Innobrains support, <a href="tel:{{ $s['phone_e164'] }}">{{ $s['phone_display'] }}</a> (phone and WhatsApp).</p>
  </div>
</section>
@endsection
