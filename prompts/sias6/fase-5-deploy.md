Gunakan skill laravel-webapp. Kerjakan FASE 5 — Deploy sias6 ke debian6.

Prasyarat (hentikan dan laporkan bila belum):
- Fase 4 selesai, tes lokal hijau, kode di-commit, backup SQLite ada.
- docs/STATUS.md dan docs/KONTRAK.md sudah final.

Baca hanya:
- docs/STATUS.md
- docs/KONTRAK.md bagian 4 dan 6
- references/04-deploy-dan-operasi.md bagian "Deploy ke Server"
  (atau jalankan script yang sudah disediakan)

Tugas:
1. Buat wadah aplikasi di server: ./bin/new-app.sh --server --name sias6
2. Kirim kode lokal: ./bin/deploy.sh sias6
3. Uji di server: login tiap peran, IDOR, absensi, rekap, export, cetak.
4. Migrasi MySQL diuji dari database kosong; jangan membawa data demo lokal.
5. Buat backup MySQL pertama dan uji restore minimal sekali.
6. Catat port di config/ports.tsv dan daftar aplikasi server.

Selesai bila:
- [ ] Web server merespons 200/302; service systemd aktif setelah restart.
- [ ] Login, peran, absensi, rekap, export, dan cetak berjalan di server.
- [ ] Tidak ada error di laravel.log/journal; aplikasi lain tidak terganggu.
- [ ] Backup MySQL dibuat dan restore diuji.
- [ ] docs/STATUS.md diperbarui dengan URL/port dan status deploy.

Aturan:
- Jangan menyentuh container/volume/database aplikasi lain.
- Jangan menyalin .env lokal; server memakai MySQL dan kredensial sendiri.
- Jangan menjalankan seed data demo di server; cukup akun admin.
- Password/kunci tidak boleh muncul di chat, log, atau git.
- Jangan menjalankan podman system prune atau migrasi destruktif.

Setelah selesai:
- Catat di STATUS: fase 5 selesai; aplikasi live di <URL>.
- Commit kode lokal: "Fase 5: deploy sias6".
- Laporan akhir maks 10 baris: URL, tes server, backup, risiko.
