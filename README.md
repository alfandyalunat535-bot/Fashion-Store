# Fandy Store — Aplikasi Penjualan Online Berbasis Cloud

Project ini merupakan contoh e-commerce sederhana untuk tugas Cloud Computing. Aplikasi memakai:
- **Frontend:** HTML, CSS, JavaScript.
- **Backend hosting:** Vercel (menyajikan aplikasi) atau Node.js.
- **Database cloud & autentikasi:** Supabase (PostgreSQL + Auth).
- **Deployment:** GitHub + Vercel.

## Fitur
1. Katalog produk dan pencarian.
2. Registrasi, login, dan logout pelanggan.
3. Keranjang belanja.
4. Checkout tersimpan di database cloud.
5. Stok dikurangi secara atomik oleh fungsi database.
6. Dashboard admin: tambah, edit, nonaktifkan produk, dan melihat pesanan.
7. Tampilan responsif untuk HP dan laptop.

> Catatan: source code ini tidak memakai array sebagai database. Data permanen disimpan di Supabase. Anda perlu membuat project Supabase dan mengisi URL serta anon key sebelum aplikasi dapat mengambil/menyimpan data.

## A. Konfigurasi Supabase
1. Buka https://supabase.com/ lalu buat akun dan **New project**.
2. Buka menu **SQL Editor**.
3. Buka file `supabase/schema.sql`, salin seluruh isinya, lalu jalankan di SQL Editor. SQL tersebut membuat tabel, aturan keamanan (RLS), fungsi checkout, dan empat produk contoh.
4. Buka **Project Settings → API**. Salin `Project URL` dan `anon/public key`.
5. Buka `public/app.js`. Ganti:
   - `ISI_SUPABASE_PROJECT_URL` dengan Project URL.
   - `ISI_SUPABASE_ANON_KEY` dengan anon/public key.
6. Jangan pernah memasukkan `service_role key` ke file frontend atau mengunggahnya ke GitHub. Anon key memang digunakan pada frontend; keamanan data dibatasi oleh RLS dan fungsi database.

## B. Membuat akun admin
1. Jalankan website, lalu pilih **Masuk → Daftar akun** menggunakan email Anda.
2. Jika Supabase meminta konfirmasi email, buka email dan konfirmasi.
3. Di Supabase → SQL Editor jalankan perintah berikut dengan email akun yang Anda daftarkan:
   ```sql
   update public.profiles
   set role='admin'
   where email='email-admin-anda@example.com';
   ```
4. Keluar lalu masuk kembali. Bagian **Kelola toko** akan tampil untuk akun admin.
5. Akun yang mendaftar berikutnya otomatis memiliki peran `customer`.

## C. Menjalankan di komputer
Pastikan Node.js terpasang. Buka terminal di folder project:
```bash
npm install
npm start
```
Buka `http://localhost:3000`. Aplikasi tetap menggunakan database Supabase (online), bukan database lokal.

Alternatif tanpa Node.js: setelah konfigurasi Supabase, jalankan file `public/index.html` melalui Live Server di VS Code. Untuk deployment Vercel, gunakan langkah berikut.

## D. Deployment ke Vercel
1. Buat repository GitHub dan unggah seluruh isi folder project.
2. Masuk ke https://vercel.com/ dan pilih **Add New → Project**.
3. Hubungkan repository GitHub tadi.
4. Framework preset pilih **Other**. Build command kosong; output directory `public` bila memakai static deployment.
5. Cara termudah untuk project ini: deploy folder `public` sebagai static site. Di Vercel, set **Root Directory** ke `public`, Framework Preset **Other**, Build Command kosong, Output Directory `.`.
6. Klik Deploy. Vercel memberikan URL publik.
7. Uji URL dari HP dan laptop. Karena database Supabase online, data yang sama dapat dilihat dari perangkat berbeda.

## E. Pengujian
| Pengujian | Langkah | Hasil yang diharapkan |
|---|---|---|
| Katalog | Buka halaman utama | Produk dari Supabase tampil |
| Registrasi | Daftar dengan email baru | Akun tercatat di Supabase Auth |
| Login | Masuk dengan akun terdaftar | Tombol berubah menjadi Keluar |
| Keranjang | Tambahkan produk | Jumlah keranjang bertambah |
| Checkout | Masuk lalu buat pesanan | Pesanan tersimpan dan stok berkurang |
| Admin | Masuk dengan akun role admin | Form kelola toko tampil |
| CRUD | Tambah, edit, nonaktifkan produk | Perubahan tampil pada katalog |
| Pesanan | Lihat daftar pesanan sebagai admin | Pesanan pelanggan tampil |
| Responsif | Buka dari HP dan laptop | Layout menyesuaikan layar |

## F. Penjelasan Cloud Computing untuk laporan
- **Cloud Database / DBaaS:** Supabase menyediakan PostgreSQL yang berjalan di cloud. Aplikasi mengaksesnya melalui API, sehingga data tidak hanya tersimpan di laptop.
- **PaaS:** Vercel menyediakan platform untuk menerbitkan aplikasi tanpa mengelola server fisik sendiri.
- **Deployment:** kode diunggah ke GitHub lalu dibangun dan diterbitkan oleh Vercel menjadi URL publik.
- **Skalabilitas:** kapasitas layanan cloud dapat ditingkatkan sesuai kebutuhan penggunaan.
- **Keamanan:** Supabase Auth menangani autentikasi; Row Level Security (RLS) membatasi akses tabel berdasarkan pengguna dan peran.

## Struktur folder
```text
toko-online-cloud/
├── public/
│   ├── index.html
│   ├── style.css
│   └── app.js
├── supabase/
│   └── schema.sql
├── package.json
├── server.js
└── README.md
```

## Batasan versi tugas
Ini adalah prototipe pembelajaran, belum memproses pembayaran online sungguhan, belum memiliki ongkos kirim/kurir, dan belum mengirim notifikasi email pesanan. Status pesanan masih berupa status awal. Jangan gunakan untuk transaksi bisnis sungguhan sebelum menambahkan validasi, pemantauan, dan pengujian keamanan lebih lanjut.
