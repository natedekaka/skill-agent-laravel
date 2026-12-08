# 06 — Testing & Definisi Selesai

## Prinsip

- Tes mengikuti risiko, bukan jumlah baris. Prioritaskan: auth, otorisasi,
  alur bisnis utama, import/export, dan perhitungan laporan.
- Tes cepat dan terisolasi: SQLite in-memory, `RefreshDatabase`, factory.
- Satu bug yang ditemukan → tambahkan tes yang gagal dulu, lalu perbaiki.
- Tes tidak boleh bergantung pada data produksi atau urutan eksekusi.

## Konfigurasi `phpunit.xml`

```xml
<php>
    <env name="APP_ENV" value="testing"/>
    <env name="BCRYPT_ROUNDS" value="4"/>
    <env name="CACHE_STORE" value="array"/>
    <env name="DB_CONNECTION" value="sqlite"/>
    <env name="DB_DATABASE" value=":memory:"/>
    <env name="MAIL_MAILER" value="array"/>
    <env name="QUEUE_CONNECTION" value="sync"/>
    <env name="SESSION_DRIVER" value="array"/>
</php>
```

Jalankan (lokal, default):

```bash
cd ~/Work/skill-agent-laravel
./bin/test.sh <app>
```

Setelah deploy, ulangi di server:

```bash
./bin/test.sh <app> --server
```

`bin/test.sh` juga menjalankan `./vendor/bin/pint --test` (gaya kode) dan
`php artisan route:list` (deteksi route rusak). Di lokal, PHP dijalankan lewat
container `php:8.4-cli` bila tidak ada PHP native.

## Jenis tes yang wajib ada

| Area | Contoh |
|---|---|
| Auth | login sukses/gagal, akun nonaktif, logout, ganti password |
| Otorisasi | tiap peran bisa/tidak bisa akses route; IDOR per ID |
| CRUD | create/update/delete + validasi gagal + mass assignment |
| Import/Excel | template bisa diunduh, import valid, baris gagal dilaporkan |
| Laporan | perhitungan benar untuk data batas (kosong, 1, banyak) |
| Status/lock | transisi status, lock kedaluwarsa, admin release |
| Cetak | halaman cetak 200 dan memuat data yang benar |

## Contoh Feature test

```php
class StudentAccessTest extends TestCase
{
    use RefreshDatabase;

    public function test_admin_bisa_menambah_siswa(): void
    {
        $admin = User::factory()->create(['active_role_slug' => 'admin']);
        $rombel = Rombel::factory()->create();

        $this->actingAs($admin)
            ->post(route('admin.students.store'), [
                'nisn' => '1234567890',
                'nama' => 'Siti Aminah',
                'rombel_id' => $rombel->id,
                'jenis_kelamin' => 'P',
            ])
            ->assertRedirect(route('admin.students.index'));

        $this->assertDatabaseHas('students', ['nisn' => '1234567890']);
    }

    public function test_validasi_nisn_duplikat(): void
    {
        $admin = User::factory()->create(['active_role_slug' => 'admin']);
        Student::factory()->create(['nisn' => '1234567890']);

        $this->actingAs($admin)
            ->post(route('admin.students.store'), [
                'nisn' => '1234567890',
                'nama' => 'Duplikat',
                'rombel_id' => Rombel::factory()->create()->id,
                'jenis_kelamin' => 'L',
            ])
            ->assertSessionHasErrors('nisn');
    }
}
```

## Definition of Done (lengkap)

### 1. Fungsi

- [ ] Semua peran bisa login; menu dan akses sesuai peran.
- [ ] Semua alur di GOAL bisa diselesaikan end-to-end.
- [ ] CRUD master data berjalan; validasi menolak input salah dengan pesan
      Indonesia.
- [ ] Import/export (bila ada) berjalan + laporan error.
- [ ] Laporan/cetak menampilkan data benar, termasuk kasus kosong.
- [ ] Tidak ada akses lintas peran/kelas lewat URL (diuji).
- [ ] Role switch (bila ada) mengubah scope dengan benar.

### 2. Teknis

- [ ] `php artisan migrate:fresh --seed` sukses dari nol.
- [ ] `php artisan migrate` aman di data existing.
- [ ] `php artisan test` hijau.
- [ ] `./vendor/bin/pint` bersih (atau `--test` lolos).
- [ ] `php artisan route:list` tidak error.
- [ ] Tidak ada N+1 parah di list; pagination + `with()`.
- [ ] Tidak ada error di `storage/logs/laravel.log` setelah smoke test.
- [ ] Tidak ada `dd()`, `dump()`, `var_dump()`, atau kode debug tertinggal.

### 3. Operasional

**Lokal (wajib):**

- [ ] `./bin/status.sh <app>` → server dev aktif, HTTP 200/302.
- [ ] `./bin/serve.sh <app>` berhasil setelah `./bin/stop.sh`.
- [ ] Port tercatat di `config/ports.local.tsv`.
- [ ] Database SQLite bisa di-reset dengan `migrate:fresh --seed`.
- [ ] Backup SQLite dibuat sebelum eksperimen berisiko.

**Server (setelah deploy):**

- [ ] `./bin/status.sh --server` → service aktif, HTTP 200/302.
- [ ] Service `enable` dan bertahan setelah `systemctl --user restart`.
- [ ] Port tercatat di `config/ports.tsv` + daftar server.
- [ ] `.env` produksi benar (`APP_ENV=production`, `APP_DEBUG=false`).
- [ ] Backup MySQL dibuat dan restore diuji.
- [ ] Aplikasi lain tidak terganggu.

### 4. Dokumen

- [ ] `docs/KONTRAK.md` final dan sesuai implementasi.
- [ ] `README.md` berisi cara jalan, akun awal, dan perintah operasional.
- [ ] `docs/AUDIT-*.md` (bila audit) tersimpan.
- [ ] Tidak ada TODO kritis atau fitur setengah jadi yang disembunyikan.
- [ ] Perubahan besar dijelaskan ke pengguna (termasuk yang belum dikerjakan).

## Smoke test manual (lokal, lalu server)

```bash
# lokal
BASE=http://127.0.0.1:<port>
# server
# BASE=http://127.0.0.1:<web>   (di dalam server) atau http://debian6-1:<web>
curl -sS -o /dev/null -w 'login %{http_code}\n' $BASE/login
curl -sS -o /dev/null -w 'root  %{http_code}\n' $BASE/
# login via browser, lalu:
# 1. buka tiap menu utama
# 2. tambah/edit/hapus satu data uji
# 3. coba akses data peran lain lewat URL
# 4. buka halaman cetak/laporan
# 5. logout, login akun lain
```

## Yang bukan alasan untuk selesai

- "Sudah bisa dibuka di browser saya."
- "Tes lama masih hijau" padahal tidak ada tes untuk fitur baru.
- "Nanti dokumentasinya menyusul."
- "Nanti backup-nya."
