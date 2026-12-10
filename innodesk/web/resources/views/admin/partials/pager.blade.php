@if ($paginator->hasPages())
<nav aria-label="Pages">
  <span class="muted small">Page {{ $paginator->currentPage() }} of {{ $paginator->lastPage() }}</span>
  <span class="actions">
    @if ($paginator->onFirstPage())<span class="btn btn-outline btn-sm" aria-disabled="true">Previous</span>@else<a class="btn btn-outline btn-sm" href="{{ $paginator->previousPageUrl() }}">Previous</a>@endif
    @if ($paginator->hasMorePages())<a class="btn btn-outline btn-sm" href="{{ $paginator->nextPageUrl() }}">Next</a>@else<span class="btn btn-outline btn-sm" aria-disabled="true">Next</span>@endif
  </span>
</nav>
@endif
