{{--
    Brand aplikasi + logo (opsional).
    Salin ke resources/views/partials/brand.blade.php lalu sesuaikan:
    - $schoolProfile: model profil sekolah tunggal aplikasi Anda. Bila tidak
      punya, hapus blok logo dan pakai ikon check sebagai logo-mark.
    - logoUrl(): method pada model yang mengembalikan asset('storage/...').
    - Teks aplikasi: config('app.name') atau nama dari profil sekolah.
    CSS yang dibutuhkan: .brand, .brand-mark, .brand-mark-logo (lihat
    references/08-ui-ux.md).
--}}
<a class="brand" href="{{ route('home') }}">
    @if (! empty($schoolProfile?->logo_path))
        <span class="brand-mark brand-mark-logo"><img src="{{ $schoolProfile->logoUrl() }}" alt=""></span>
    @else
        <span class="brand-mark" aria-hidden="true">@include('partials.icon', ['name' => 'check'])</span>
    @endif
    {{ config('app.name', 'Aplikasi') }}
</a>
