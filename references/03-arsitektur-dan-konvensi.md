# 03 — Arsitektur & Konvensi Kode

Tujuan: aplikasi mudah dibaca, aman, dan bisa dilanjutkan agent lain. Tiru pola
sikoku6/pembiasaan; jangan membuat arsitektur baru tanpa alasan.

## Stack default

| Lapisan | Pilihan | Catatan |
|---|---|---|
| Framework | Laravel 13 (baru) / 11 (kompatibel sikoku6) | monolith, Blade |
| Database lokal | SQLite | cepat, tanpa container; tes pakai `:memory:` |
| Database server | MySQL 8 (container) | migration + seeder; query harus portabel |
| UI | Blade + CSS (Tailwind bila perlu) | mobile-first, Bahasa Indonesia |
| JS | Alpine.js / vanilla | hanya bila perlu; hindari SPA |
| Excel | `phpoffice/phpspreadsheet` | template + import + laporan error |
| PDF | `barryvdh/laravel-dompdf` | hanya bila PDF server-side diminta |
| Tes | PHPUnit + SQLite in-memory | cepat, tidak menyentuh DB produksi |
| Lokal | podman PHP 8.4 + `artisan serve` | lihat `00-lokal-laptop.md` |
| Deploy | lite (artisan serve) / docker (nginx+fpm) | lihat `04-deploy` |

Tulis migrasi dan query yang jalan di SQLite **dan** MySQL. Jangan memakai SQL
khusus satu driver tanpa cabang yang diuji.

Jangan menambah Redis, queue, API, atau websocket kalau belum ada kebutuhan
nyata. Kalau butuh, jelaskan di kontrak dan siapkan fallback.

## Struktur folder yang diharapkan

```text
app/
  Http/
    Controllers/           # tipis, per domain (Admin/, Kokurikuler/, ...)
    Middleware/            # EnsureRole, scope, share data
    Requests/              # FormRequest validasi + pesan Indonesia
  Models/                  # Eloquent + scope + relasi
    Scopes/                # global scope (mis. GuruWaliScope)
    Concerns/              # trait scope
  Policies/                # otorisasi per model
  Services/                # logika bisnis, transaksi, audit
  Support/                 # helper murni (slug, password, format)
database/
  migrations/              # satu perubahan = satu migration baru
  seeders/                 # deterministik, idempotent
  factories/
resources/views/
  layouts/                 # app.blade.php, guest.blade.php
  partials/                # alerts, nav, komponen
  pagination/              # tampilan pagination Indonesia
  <domain>/
routes/web.php
tests/Feature/             # alur & otorisasi
tests/Unit/
docs/KONTRAK.md
docs/AUDIT-*.md
```

## Aturan penamaan

- **Kode** (class, method, variabel): Inggris, camelCase/PascalCase.
- **UI dan pesan**: Bahasa Indonesia baku, tanpa singkatan membingungkan.
- **Kolom domain**: pilih satu gaya dan konsisten. Boleh Indonesia
  (`nama`, `rombel_id`, `predikat`) seperti sikoku6, atau Inggris seperti
  pembiasaan. Tulis pilihan di kontrak; jangan campur dalam satu tabel.
- **Route name**: `admin.students.index`, `kokurikuler.scores.store`.
- **Tabel**: plural snake_case (`students`, `kokurikuler_scores`).
- **Enum/status**: konstanta di model (`PREDIKAT`, `STATUS`) + validasi `Rule::in`.

## Controller tipis

```php
public function store(StoreStudentRequest $request): RedirectResponse
{
    $student = StudentService::create($request->validated());

    return redirect()
        ->route('admin.students.index')
        ->with('sukses', "Siswa {$student->nama} berhasil ditambahkan.");
}
```

Controller hanya: validasi (FormRequest), panggil service, redirect/view.
Jangan menaruh query kompleks, transaksi, atau aturan bisnis di controller.

## FormRequest

```php
class StoreStudentRequest extends FormRequest
{
    public function authorize(): bool
    {
        return $this->user()->hasActiveRole('admin');
    }

    public function rules(): array
    {
        return [
            'nisn' => ['required', 'digits:10', Rule::unique('students', 'nisn')],
            'nama' => ['required', 'string', 'max:120'],
            'rombel_id' => ['required', 'exists:rombels,id'],
            'jenis_kelamin' => ['required', Rule::in(['L', 'P'])],
            'tanggal_lahir' => ['nullable', 'date', 'before:today'],
        ];
    }

    public function messages(): array
    {
        return [
            'nisn.digits' => 'NISN harus 10 digit angka.',
            'nisn.unique' => 'NISN ini sudah terdaftar.',
            'rombel_id.exists' => 'Rombel yang dipilih tidak valid.',
        ];
    }
}
```

Aturan: validasi **selalu** di server, walau input punya `required` di HTML.
Gunakan `Rule::unique` dengan `ignore()` saat update.

## Service + transaksi + audit

```php
class StudentService
{
    public static function create(array $data): Student
    {
        return DB::transaction(function () use ($data) {
            $student = Student::create($data);

            AuditService::record('students.created', [], $student->toArray(), $student);

            return $student;
        });
    }
}
```

- Operasi yang menyentuh >1 tabel → `DB::transaction`.
- Audit mencatat siapa, kapan, aksi, before/after, IP, user agent.
- Service mengembalikan hasil terstruktur (`array{dibuat:int, gagal:int, errors:array}`)
  untuk import, agar controller bisa menampilkan ringkasan.

## Model

```php
class Student extends Model
{
    use SoftDeletes;

    protected $fillable = ['nisn', 'nik', 'nis', 'nama', 'rombel_id', 'is_active'];

    protected function casts(): array
    {
        return [
            'tanggal_lahir' => 'date',
            'is_active' => 'boolean',
        ];
    }

    public function rombel(): BelongsTo
    {
        return $this->belongsTo(Rombel::class);
    }

    public function scopeAktif(Builder $query): Builder
    {
        return $query->where('is_active', true);
    }
}
```

- `$fillable` ketat; jangan `$guarded = []`.
- Cast tanggal/boolean/enum.
- Scope untuk filter yang sering dipakai.
- Hindari mengandalkan `$with` global untuk semua query; pilih eager loading
  di controller/service.

## Multi-role dan scope (pola sikoku6)

1. Tabel `roles` + pivot `user_roles`.
2. `users.active_role_slug` = peran yang sedang aktif.
3. Middleware `role:admin,guru` menolak 403 bila peran aktif tidak cocok.
4. Scope global (mis. `GuruWaliScope`) membatasi query ke rombel user.
5. Middleware pemeriksa URL (mis. `EnsureGuruWaliRombel`) menolak ID di luar
   hak, sehingga IDOR tertutup walau scope lupa dipakai.
6. Tombol pindah peran → `POST /role/switch`, tulis audit, redirect.

Aturan: **jangan** memakai `@if(auth()->user()->isAdmin())` sebagai satu-satunya
perlindungan. UI hanya menyembunyikan; server tetap wajib menolak.

## Policy

```php
class StudentPolicy
{
    public function view(User $user, Student $student): bool
    {
        return $user->hasActiveRole('admin')
            || ($user->hasActiveRole('guru-wali') && $student->rombel_id === $user->rombel_id);
    }
}
```

Daftarkan di `AuthServiceProvider`/`AppServiceProvider` (Laravel 11+ auto-discovery
tetap perlu naming benar: `StudentPolicy` untuk `Student`). Panggil
`$this->authorize('view', $student)` di controller.

## Migration

- Satu perubahan = satu file baru. **Jangan edit migration yang sudah jalan**
  di server; buat migration perbaikan.
- Selalu sertakan `down()` yang masuk akal.
- FK + index untuk kolom yang di-join/filter; unique untuk kunci bisnis.
- Nama file kronologis; hindari tanggal di masa depan yang membingungkan.
- Data existing: tambah kolom nullable/default dulu, backfill, baru wajibkan.

```php
Schema::create('students', function (Blueprint $table) {
    $table->id();
    $table->char('nisn', 10)->unique();
    $table->char('nik', 16)->nullable()->unique();
    $table->string('nama', 120);
    $table->foreignId('rombel_id')->constrained()->cascadeOnUpdate()->restrictOnDelete();
    $table->boolean('is_active')->default(true);
    $table->timestamps();
    $table->softDeletes();
    $table->index(['rombel_id', 'is_active']);
});
```

## Seeder

- Deterministik: data sama setiap kali dijalankan.
- Idempotent: `updateOrCreate`/`firstOrCreate`, bukan `insert` buta.
- Jangan bergantung pada data acak untuk data inti (kecuali faker untuk demo).
- Pisahkan seeder per domain; `DatabaseSeeder` hanya memanggil urutan.
- Data besar (1.500 siswa) boleh dari file PHP/CSV di `database/seeders/data/`,
  tetapi jangan commit data pribadi sensitif tanpa izin.

## Blade & tampilan

- Layout `layouts/app.blade.php` (dalam aplikasi) dan `layouts/guest.blade.php`
  (login).
- Selalu `@csrf` pada form POST/PUT/DELETE; gunakan `@method`.
- Gunakan `old()` pada input dan tampilkan `@error`.
- Flash message konsisten: `sukses`, `error`, `warning`, `info`.
- Pagination: set `Paginator::defaultView('pagination.app')` dan
  `defaultSimpleView` di `AppServiceProvider`; terjemahkan label
  ("Menampilkan 1–25 dari 26 hasil", "Sebelumnya", "Berikutnya").
- Tabel dibungkus `.table-wrap { overflow-x:auto }` agar aman di HP.
- Jangan menaruh query di Blade; siapkan data di controller/service.
- Escape default `{{ }}`; hanya pakai `{!! !!}` untuk HTML yang benar-benar
  dibangun server dan sudah disanitasi.

## Excel (PhpSpreadsheet)

Pola yang terbukti:

1. **Template** dibuat server-side:
   - sheet "Petunjuk" + sheet data,
   - header tebal, lebar kolom,
   - dropdown validasi (`DataValidation::TYPE_LIST`),
   - sheet referensi tersembunyi untuk daftar rombel/tingkat,
   - kolom kunci (NISN) tidak boleh diubah.
2. **Import**:
   - baca sheet yang benar (bukan selalu sheet aktif),
   - lewati baris kosong,
   - validasi per baris, kumpulkan error `{baris, nama, alasan}`,
   - upsert memakai kunci bisnis,
   - kembalikan ringkasan + file error yang bisa diunduh.
3. **Batas**: `max_execution_time`, memory; untuk file besar gunakan chunk
   read atau minta file dipecah. Jangan load 100k baris sekaligus.
4. **Keamanan**: validasi MIME/ekstensi, batasi ukuran, simpan di
   `storage/app/private`, jangan public.

## PDF & cetak

- Prioritaskan cetak browser (`window.print()` + `@media print`) seperti
  sikoku6: lebih murah, tidak butuh ekstensi.
- Gunakan DomPDF hanya bila butuh file PDF terunduh otomatis.
- CSS print: `@page { size: A4; margin: 15mm }`, `page-break-after: always`
  per siswa, sembunyikan tombol/nav.

## Upload file

```php
$path = $request->file('berkas')->store('berkas', 'local'); // storage/app/private
```

- Validasi `file|mimes:pdf,jpg,png,xlsx|max:5120`.
- Nama file acak (store() sudah aman), jangan pakai nama asli mentah.
- Sajikan lewat controller yang mengecek otorisasi, bukan langsung dari public.

## Waktu, angka, bahasa

- `APP_TIMEZONE=Asia/Jakarta`, `APP_LOCALE=id`, `APP_FALLBACK_LOCALE=id`.
- Simpan waktu di DB sebagai UTC? Laravel default menyimpan apa adanya; pilih
  satu kebijakan dan konsisten. Untuk aplikasi sekolah, menyimpan waktu lokal
  WIB dengan `APP_TIMEZONE=Asia/Jakarta` biasanya cukup; tulis di kontrak.
- Format tampilan: `d/m/Y H:i`, angka `1.493` (titik ribuan), uang `Rp`.
- Gunakan `Carbon` untuk tanggal; jangan manipulasi string tanggal manual.

## Performa

- Semua list: pagination (25–50), pencarian, dan `with()` untuk relasi.
- Hindari query di loop (N+1). Cek dengan `DB::listen`/Telescope saat curiga.
- Tambah index untuk kolom filter/join yang sering dipakai.
- Import/export besar: chunk (`chunkById`) dan batasi kolom.
- Jangan `Model::all()` untuk data ribuan.

## Error handling & log

- `APP_DEBUG=false` di produksi; pesan error ramah ke pengguna.
- Tangkap exception bisnis (mis. `RuntimeException`) di controller, tampilkan
  flash error, log detail dengan `Log::error`.
- Jangan menelan exception tanpa log.
- Jangan log password/token/isi `.env`.

## Git

- Commit kecil dan sering, pesan jelas (Indonesia/Inggris teknis).
- Jangan commit `.env`, `storage/*.log`, dump, `vendor/`, `node_modules/`.
- Jangan push/force-push/reset destruktif tanpa izin.
- Sebelum commit: `php artisan test` + `./vendor/bin/pint`.
