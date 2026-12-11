<!-- Main Application Layout -->
<!DOCTYPE html>
<html lang="id" dir="ltr" class="dark" data-theme="dark">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>{{ config('app.name', 'Laravel') }}</title>

    <!-- Fonts -->
    <script src="https://cdn.tailwindcss.com"></script>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600&display=swap" rel="stylesheet">

    <!-- Tailwind Config -->
    <script>
        tailwind.config = {
            darkMode: 'class',
            theme: {
                extend: {
                    colors: {
                        primary: {
                            50: '#eff6ff',
                            600: '#0e4f83',
                            700: '#0e4f83',
                        }
                    }
                }
            }
        }
    </script>

    <!-- Favicon -->
    <link rel="icon" type="image/svg+xml" href="{{ asset('images/favicon.svg') }}">
</head>

<body class="min-h-screen bg-gray-50 dark:bg-gray-900 antialiased">

<!-- Flash Messages -->
@livewire('flash-messages')

<!-- Brand & Topbar -->
<header class="bg-white border-b border-gray-200 sticky top-0 z-50 backdrop-blur-sm">
    <div class="max-w-[1440px] mx-auto flex items-center justify-between px-4 py-3">
        <x-brand-logo />

        <!-- Topbar Actions -->
        <div class="hidden sm:flex items-center gap-4">
            <!-- Dark Mode Toggle -->
            <button id="dark-mode-toggle" class="rounded-md px-3 py-1.5 text-sm font-medium text-gray-600 hover:bg-gray-100 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-primary-500 focus-visible:ring-offset-2" aria-label="Toggle dark mode">
                <svg id="dark-mode-icon" class="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path class="stroke-2 stroke-current" d="M20.394 15.5A7.96 7.96 0 0112 19.5 7.96 7.96 0 013.606 7.5A7.97 7.97 0 0112 1 7.97 7.97 0 0120.394 15.5z"/><path class="stroke-2 stroke-current" d="M12 3vM2a10 10 0 100 20 10 10 0 000-20z"/></svg>
                <svg id="sun-icon" class="w-4 h-4 hidden" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path class="stroke-2 stroke-current" d="M12 3vM2a10 10 0 100 20 10 10 0 000-20zm0 0V3m0 0h.01M12 12l8.949-8.949c.44.44.44 1.15.01 1.59a2.12 2.12 0 01-3.02 3.02l-8.949 8.949c-.44.43-.44 1.15.01 1.59a2.12 2.12 0 013.02 3.02l8.949-8.949c.44-.44.44-1.15.01-1.59z"/></svg>
            </button>

            <!-- User Menu -->
            <div class="relative">
                <button class="flex items-center gap-2 rounded-full px-3 py-1.5 text-sm font-medium text-gray-600 hover:bg-gray-100 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-primary-500 focus-visible:ring-offset-2" id="user-menu-button" aria-haspopup="true" aria-expanded="false">
                    <img class="w-8 h-8 rounded-full object-cover" src="{{ auth()->user()->avatar ?? '/images/avatar-default.png' }}" alt="{{ auth()->user()->name }}">
                    <span class="hidden sm:inline">{{ auth()->user()->name }}</span>
                    <svg class="w-3.5 h-3.5 -rotate-180" fill="none" aria-hidden="true" focusable="false" role="presentation" stroke="currentColor" viewBox="0 0 24 24"><path class="stroke-2 stroke-current" d="M6 9l6 6 6-6"/></svg>
                </button>
                <ul class="menu menu-sm py-1 origin-left w-32 rounded-md bg-white shadow-md ring-1 ring-black ring-opacity-5 focus:outline-none" role="menu" aria-orientation="vertical" aria-labelledby="user-menu-button">
                    <li role="none">
                        <a class="block px-3 py-1.5 text-sm text-gray-700 hover:bg-gray-50" href="{{ route('profile.edit') }}">
                            <svg class="shrink-0 mr-2 -mr-0.5(-5px) -ms-1.5(-5px) h-4 w-4" fill="none" aria-hidden="true" focusable="false" stroke="currentColor" viewBox="0 0 24 24"><path class="stroke-2 stroke-current" d="M5 12h14M12 5l7 7-7 7"/></svg>
                            Profil
                        </a>
                    </li>
                    <li role="none">
                        <a class="block px-3 py-1.5 text-sm text-gray-700 hover:bg-gray-50" href="{{ route('logout') }}" onclick="event.preventDefault(); document.getElementById('logout-form').submit();">
                            Keluar
                        </a>
                        <form id="logout-form" action="{{ route('logout') }}" method="POST" class="d-none">
                            @csrf
                        </form>
                    </li>
                </ul>
            </div>
        </div>
    </div>
</header>

<!-- Main Content -->
<main class="pt-14">
    @livewire('breadcrumb') {{-- Menyematkan breadcrumb --}}
    @yield('content')
</main>

<!-- Sidebar -->
<x-sidebar />


<!-- Footer -->
<footer class="bg-white border-t border-gray-200 py-4 text-center text-sm text-gray-500">
    <p>&copy; {{ date('Y') }} NateSys. All rights reserved.</p>
</footer>

<!-- Dark Mode Script -->
<script>
    const prefersDark = window.matchMedia('(prefers-color-scheme: dark)').matches;
    const darkModeToggle = document.getElementById('dark-mode-toggle');
    const darkModeIcon = document.getElementById('dark-mode-icon');
    const sunIcon = document.getElementById('sun-icon');

    // Set initial mode
    if (prefersDark || (!prefersDark && localStorage.getItem('dark-mode') === 'enabled')) {
        document.body.classList.add('dark');
        darkModeIcon.classList.add('hidden');
        sunIcon.classList.remove('hidden');
    }

    // Toggle handler
    darkModeToggle.addEventListener('click', () => {
        document.body.classList.toggle('dark');

        if (document.body.classList.contains('dark')) {
            localStorage.setItem('dark-mode', 'enabled');
            darkModeIcon.classList.add('hidden');
            sunIcon.classList.remove('hidden');
        } else {
            localStorage.removeItem('dark-mode');
            darkModeIcon.classList.remove('hidden');
            sunIcon.classList.add('hidden');
        }
    });
</script>