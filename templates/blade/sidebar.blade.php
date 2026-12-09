{{--
    Contoh sidebar aplikasi (desktop tetap, HP menjadi drawer).
    Salin ke layout Anda lalu sesuaikan:
    - Nama route & label menu dengan route aplikasi Anda.
    - dashboardRoute(): method pada model User yang mengembalikan nama route
      dashboard sesuai peran; ganti dengan route dashboard per peran Anda.
    - Grup Master Data/Sistem hanya untuk admin: sesuaikan peran di aplikasi.
    - theme-menu & brand adalah partial di folder ini (include path:
      resources/views/partials/...).
    CSS/JS yang dibutuhkan: blok "Sidebar & drawer" pada references/08-ui-ux.md
    (kelas .sidebar*, .app-shell-auth, body.sidebar-open, backdrop).
--}}
<aside class="sidebar" id="app-sidebar" aria-label="Navigasi utama">
    <div class="sidebar-brand">
        @include('partials.brand')
    </div>

    <a class="sidebar-user" href="{{ route('profile.edit') }}">
        <span class="sidebar-avatar" aria-hidden="true">{{ mb_strtoupper(mb_substr(auth()->user()->name, 0, 1)) }}</span>
        <span class="sidebar-user-text">
            <span class="sidebar-user-name">{{ auth()->user()->name }}</span>
            <span class="sidebar-user-role">{{ auth()->user()->roleLabel() }}</span>
        </span>
    </a>

    <nav class="sidebar-nav" aria-label="Menu aplikasi">
        <div class="sidebar-group">
            <p class="sidebar-group-label">Utama</p>
            <a class="sidebar-link{{ request()->routeIs(auth()->user()->dashboardRoute()) ? ' active' : '' }}" href="{{ route(auth()->user()->dashboardRoute()) }}">@include('partials.icon', ['name' => 'grid']) Dashboard</a>
            {{-- Tambahkan menu utama lain di sini (kehadiran, laporan, dst.) --}}
        </div>

        @if (auth()->user()->role === \App\Models\User::ROLE_ADMIN)
            <div class="sidebar-group">
                <p class="sidebar-group-label">Master Data</p>
                {{-- Tambahkan menu master data khusus admin di sini --}}
            </div>
        @endif
    </nav>

    <div class="sidebar-foot">
        @include('partials.theme-menu')

        <form method="POST" action="{{ route('logout') }}">
            @csrf
            <button class="btn btn-ghost sidebar-logout" type="submit">@include('partials.icon', ['name' => 'logout']) Keluar</button>
        </form>
    </div>
</aside>

<div class="sidebar-backdrop" data-sidebar-backdrop aria-hidden="true"></div>
