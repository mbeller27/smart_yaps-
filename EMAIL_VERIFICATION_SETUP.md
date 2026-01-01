# 📧 PocketBase Email Verification Setup

Untuk mengaktifkan fitur keamanan "Wajib Verifikasi Email", Anda perlu mengatur Backend PocketBase.

## Langkah 1: Masuk Dashboard
1. Buka browser: `http://localhost:8090/_/`
2. Login dengan akun Admin Anda (email/password saat pertama kali setup).

## Langkah 2: Setup SMTP (Pengirim Email)
Agar sistem bisa mengirim email verifikasi, Anda butuh server email.
*Masuk ke: **Settings > Mail settings***
- **System email**: `no-reply@smartyaps.com`
- **Sender name**: `SmartYaps Admin`
- **SMTP Host**: (Pilih salah satu)
    - *Opsi Mudah (Gmail)*: `smtp.gmail.com`, Port `587`, TLS `Enabled`. **Password harus pakai "App Password" dari Google Account, bukan password login biasa.**
    - *Opsi Developer (Ethereal/Mailtrap)*: Gunakan kredensial dari layanan tersebut.
    - *Opsi Tanpa SMTP*: Jika ingin skip ini, Anda tidak bisa kirim email, tapi bisa memverifikasi user secara manual (lihat Langkah 4).

## Langkah 3: Wajibkan Verifikasi
*Masuk ke: **Collections > users > [Edit Collection] (icon gear)** > **Options***
- Centang opsi: `☑ Require email verification`
- Klik **Save changes**.

## Langkah 4: Cara Verifikasi User (Localhost)
Jika SMTP belum disetup, user baru tidak akan menerima email.
**Cara Manual (Admin Bypass):**
1. Masuk ke **Collections > users**.
2. Klik tombol **Edit** (icon pensil) pada user yang ingin login.
3. Cari field `Verified`.
4. Ubah switch menjadi **ON** (True).
5. Simpan. User sekarang bisa login!

---
✅ **Selesai!** Aplikasi SmartYaps sekarang sudah menolak user yang belum terverifikasi.
