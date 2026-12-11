<!-- Breadcrumb Component -->
<nav class="bg-white rounded-lg px-4 py-2" aria-label="Breadcrumb">
    <ol class="flex items-center space-x-1">
        @foreach ($items as $index => $item)
            <li>
                @if ($loop->last)
                    <a href="{{ $item['url'] }}" class="text-sm font-medium text-gray-900 hover:text-primary-600">{{ $item['title'] }}</a>
                @else
                    <a href="{{ $item['url'] }}" class="text-sm opacity-75 hover:text-gray-900">
                        {{ $item['title'] }}
                    </a>
                    <svg class="w-2.5 h-2.5 text-gray-400" aria-hidden="true" focusable="false" role="presentation" fill="none" cx="0" cy="0" marker-end="none" ref="view"><path class="stroke-1" d="M5 12l7 7-7 7"/></svg>
                @endif
            </li>
        @endforeach
    </ol>
</nav>