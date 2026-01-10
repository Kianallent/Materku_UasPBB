# 📚 MaterKu - Aplikasi Repository Materi Pembelajaran

MaterKu adalah aplikasi berbasis Flutter yang dirancang untuk memudahkan mahasiswa atau siswa dalam menyimpan, mengelola, dan berbagi materi pembelajaran secara terpusat. Aplikasi ini terintegrasi dengan **Supabase Cloud** untuk memastikan data materi selalu sinkron dan aman.

## 📱 Demo Tangkapan Layar
Berikut adalah tampilan aplikasi MaterKu:

| Login | Dashboard | Menu Pencarian |
| :---: | :---: | :---: |
| ![Login](screenshots/login.jpeg) | ![Dashboard](screenshots/Dashboard.jpeg) | ![Menu Pencarian](screenshots/MenuPencarian.jpeg) |

| Materi di Kelas | Materi Favorit | Materi Populer |
| :---: | :---: | :---: |
| ![Materi di Kelas](screenshots/MateridiKelas.jpeg) | ![Materi Favorit](screenshots/MateriFavorit.jpeg) | ![Materi Populer](screenshots/MateriPopuler.jpeg) |

| Melihat Materi | Unggah Materi |
| :---: | :---: |
| ![Melihat Materi](screenshots/MelihatMateri.jpeg) | ![Unggah Materi](screenshots/UnggahMateri.jpeg) |

## 🔗 Tautan Pengujian (APK)
Anda dapat mengunduh file APK untuk pengujian langsung melalui tautan di bawah ini:
👉 [**Download MaterKu APK**](https://drive.google.com/file/d/1W1N4wO3MhaMwxsgxdSmx61oE0SZK7RKf/view?usp=sharing)

---

## 🚀 Cara Menjalankan Aplikasi

### Persyaratan:
*   Flutter SDK (Versi terbaru)
*   Android Studio / VS Code
*   Koneksi Internet

### Langkah Instalasi:
1.  **Clone Repository:**
    ```bash
    git clone https://github.com/Kianallent/Materku_UasPBB.git
    cd MaterKu
    ```
2.  **Install Dependencies:**
    ```bash
    flutter pub get
    ```
3.  **Konfigurasi Supabase:**
    Pastikan kredensial di `lib/services/supabase_service.dart` sudah sesuai dengan proyek Supabase Anda.
4.  **Jalankan Aplikasi:**
    ```bash
    flutter run
    ```
5. **Untuk masuk aplikasinya mengguanakan Nim:A11.2023.15402,dengan password:allentudinus**

---

## 📊 Skema Basis Data
Aplikasi ini menggunakan **Supabase (PostgreSQL)**. Berikut adalah skema tabel utama:

### Tabel: `materials`
| Kolom | Tipe Data | Deskripsi |
| :--- | :--- | :--- |
| `id` | int8 (PK) | ID unik materi |
| `title` | text | Judul materi |
| `description`| text | Deskripsi materi |
| `file_url` | text | Link file materi di Storage |
| `category` | text | Kategori materi (Kelas/Umum) |
| `is_favorite`| boolean | Status favorit |

---

## 📖 Dokumentasi API
Aplikasi menggunakan **Supabase Flutter SDK** untuk interaksi data:
*   **Auth:** `Supabase.instance.client.auth` (Login & Register)
*   **Database:** `Supabase.instance.client.from('materials')` (CRUD Materi)
*   **Storage:** `Supabase.instance.client.storage.from('material_files')` (Upload File)

---

## 🛠️ Tech Stack
*   **Frontend:** Flutter (Dart)
*   **State Management:** Provider
*   **Backend:** Supabase (Auth, Database, Storage)
