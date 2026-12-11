<!-- Sidebar Component (Collapsible) -->
<aside class="fixed left-0 top-0 h-screen w-64 bg-white border-r border-gray-200 shadow-lg transform transition-transform duration-300 ease-out aria-label="Sidebar" id="sidebar">
    <div class="h-full p-4 flex flex-col">
        <!-- Brand/Toggle -->
        <div class="flex items-center justify-between mb-6">
            <x-brand-logo class="h-8 w-auto" />
            <button id="menu-toggle" class="rounded-md p-1 text-gray-400 hover:text-gray-600 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-ring focus-visible:ring-offset-2" aria-controls="sidebar" aria-expanded="true">
                <svg class="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path class="stroke-2 stroke-current" d="M4 6h16M4 12h16M4 18h16"/></svg>
            </button>
        </div>

        <!-- Nav Links -->
        <nav class="flex-1">
            <ul class="flex flex-col space-y-1">
                <li>
                    <a href="{{ route('home') }}" class="flex items-center rounded-md px-3 py-2 text-sm font-medium text-gray-700 hover:bg-gray-50 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-ring focus-visible:ring-offset-2" aria-current="page">
                        <svg class="w-4 h-4 mr-2" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path class="stroke-2 stroke-current" d="M3 12l2-2m0 0l7-7 7 7M5 10v10a1 1 0 001 1h2a1 1 0 001-1v-5.182m13.732-5.732a1 1 0 010 1.414l-2.122 2.122a1 1 0 01-1.414 0l-2.122-2.122a1 1 0 010-1.414l2.122-2.122M9 10V5.182a1 1 0 01.732-.25l2.547 2.547a1 1 0 01.25 1.1l-2.547 2.547a1 1 0 01-.114 1.998z"/><path class="stroke-2 stroke-current" d="M15 19l-2-2m0 0l-7 7 7 7M9 16h.018"/></svg>
                        Beranda
                    </a>
                </li>

                @can('view-pelanggan')
                <li>
                    <a href="{{ route('pelanggan.index') }}" class="flex items-center rounded-md px-3 py-2 text-sm font-medium text-gray-700 hover:bg-gray-50 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-ring focus-visible:ring-offset-2">
                        <svg class="w-4 h-4 mr-2 fill-current" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path class="stroke-2 stroke-current" d="M3 12l2-2m0 0l7-7 7 7M5 10v10a1 1 0 001 1h2a1 1 0 001-1v-5.182m13.732-5.732a1 1 0 010 1.414l-2.122 2.122a1 1 0 01-1.414 0l-2.122-2.122a1 1 0 010-1.414l2.122-2.122M9 10V5.182a1 1 0 01.732-.25l2.547 2.547a1 1 0 01.25 1.1l-2.547 2.547a1 1 0 01-.114 1.998z"/><path class="stroke-2 stroke-current" d="M15 19l-2-2m0 0l-7 7 7 7M9 16h.018"/></svg>
                        Pelanggan
                    </a>
                </li>
                @endcan

                @can('view-role')
                <li>
                    <a href="{{ route('role.index') }}" class="flex items-center rounded-md px-3 py-2 text-sm font-medium text-gray-700 hover:bg-gray-50 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-ring focus-visible:ring-offset-2">
                        <svg class="w-4 h-4 mr-2 fill-current" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path class="stroke-2 stroke-current" d="M3 12l2-2m0 0l7-7 7 7M5 10v10a1 1 0 001 1h2a1 1 0 001-1v-5.182m13.732-5.732a1 1 0 010 1.414l-2.122 2.122a1 1 0 01-1.414 0l-2.122-2.122a1 1 0 010-1.414l2.122-2.122M9 10V5.182a1 1 0 01.732-.25l2.547 2.547a1 1 0 01.25 1.1l-2.547 2.547a1 1 0 01-.114 1.998z"/><path class="stroke-2 stroke-current" d="M15 19l-2-2m0 0l-7 7 7 7M9 16h.018"/></svg>
                        Role
                    </a>
                </li>
                @endcan
            </ul>
        </nav>

        <!-- Footer Sidebar -->
        <div class="mt-auto pt-4 border-t border-gray-200">
            <p class="text-xs text-gray-500">Versi 1.0</p>
        </div>
    </div>
</aside>

<script>
    // Logika sidebar collapse/expand
    const btn = document.getElementById('menu-toggle');
    const sidebar = document.getElementById('sidebar');

    if (btn && sidebar) {
        btn.addEventListener('click', () => {
            const isCollapsed = sidebar.classList.contains('w-16');
            sidebar.classList.toggle('w-64', !isCollapsed);
            sidebar.classList.toggle('w-16', isCollapsed);
        });
    }
</script>