<p align="center">
  <img src="assets/logo.png" alt="AGRI-MOTION Logo" width="140" />
</p>

<h1 align="center">AGRI-MOTION Frontend</h1>

<p align="center">
  <strong>Platform Smart Agriculture berbasis Internet of Things (IoT), Telemetri Sensor Real-Time, Decision Support System (DSS), dan Early Warning System (EWS)</strong><br />
  Dikembangkan oleh <strong>PPKO BEM FMIPA Universitas Udayana 2026</strong> untuk pertanian presisi berkelanjutan di Desa Nyanglan, Kecamatan Banjarangkan, Kabupaten Klungkung, Bali.
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Flutter-3.x-02569B?style=for-the-badge&logo=flutter&logoColor=white" alt="Flutter" />
  <img src="https://img.shields.io/badge/Dart-%5E3.6.0-0175C2?style=for-the-badge&logo=dart&logoColor=white" alt="Dart SDK" />
  <img src="https://img.shields.io/badge/State-Riverpod%202.6-009688?style=for-the-badge" alt="Riverpod" />
  <img src="https://img.shields.io/badge/Router-GoRouter%2014.8-0F7646?style=for-the-badge" alt="GoRouter" />
  <img src="https://img.shields.io/badge/IoT-MQTT%20%7C%20REST%20%7C%20SSE%2FWS-16A34A?style=for-the-badge" alt="IoT Protocols" />
  <img src="https://img.shields.io/badge/Platform-Web%20%7C%20Android%20%7C%20iOS%20%7C%20Desktop-1E293B?style=for-the-badge" alt="Platforms" />
</p>

---

## :ledger: Index

- [About](#beginner-about)
  - [Arsitektur Dual-Platform](#arsitektur-dual-platform)
  - [Alur Kerja & Proses Sistem](#alur-kerja--proses-sistem)
  - [Teknologi & Pustaka yang Digunakan](#teknologi--pustaka-yang-digunakan)
  - [Konfigurasi Demplot, API & MQTT](#konfigurasi-demplot-api--mqtt)
- [Usage](#zap-usage)
  - [Installation](#electric_plug-installation)
  - [Commands](#package-commands)
- [Development](#wrench-development)
  - [Pre-Requisites](#notebook-pre-requisites)
  - [Development Environment](#nut_and_bolt-development-environment)
  - [File Structure](#file_folder-file-structure)
  - [Build](#hammer-build)
  - [Deployment](#rocket-deployment)
- [Community](#cherry_blossom-community)
  - [Contribution](#fire-contribution)
  - [Branches](#cactus-branches)
  - [Guideline](#exclamation-guideline)
- [FAQ](#question-faq)
- [Resources](#page_facing_up-resources)
- [Gallery](#camera-gallery)
- [Credit/Acknowledgment](#star2-creditacknowledgment)
- [License](#lock-license)

---

## :beginner: About

**AGRI-MOTION Frontend** adalah aplikasi lintas platform (*cross-platform*) berbasis **Flutter** yang menjadi antarmuka utama dalam ekosistem *Smart Farming* **AGRI-MOTION**. Proyek ini menghubungkan perangkat keras IoT lapangan (ESP32 sensor & kontroler pompa), server backend **NestJS + PostgreSQL**, layanan **Machine Learning (DSS & EWS)**, serta broker **MQTT** ke dalam satu basis kode (*single codebase*) yang melayani dua kebutuhan operasional utama:

1. **Web Platform (Landing Page Publik & Portal Admin)** — menyajikan profil program, statistik telemetri publik secara *live*, serta panel administrasi penuh untuk pemantauan seluruh demplot, manajemen kader digital, audit log aktivitas, peringatan anomali, hingga terminal *Server Monitor*.
2. **Mobile Application (Aplikasi Lapangan Petani & Kader Digital)** — difokuskan pada pemantauan lahan secara *real-time*, manajemen siklus tanam (*Crop Cycle*), pengendalian aktuator pompa secara langsung via **MQTT** dengan bantuan **Decision Support System (DSS)** & proteksi **Early Warning System (EWS)**, analitik kesuburan tanah, serta ekspor laporan analitik dalam format **PDF**.

Saat ini sistem terintegrasi dengan **3 Demplot aktif** di Desa Nyanglan, Banjarangkan, Klungkung:

| Index | Demplot | Komoditas | Farm UUID | Node Sensor | Device UUID |
| :---: | :--- | :--- | :--- | :---: | :--- |
| `0` | **Demplot 1** | 🌸 Bunga Pacah | `11111111-1111-1111-1111-111111111111` | `node-1a` | `10000000-0000-0000-0000-000000000001` |
| `1` | **Demplot 2** | 🥬 Sawi | `22222222-2222-2222-2222-222222222222` | `node-2a` | `20000000-0000-0000-0000-000000000001` |
| `2` | **Demplot 3** | 🌶️ Cabai | `33333333-3333-3333-3333-333333333333` | `node-3a` | `30000000-0000-0000-0000-000000000001` |

---

### Arsitektur Dual-Platform

Titik masuk utama aplikasi berada pada `lib/main.dart`, yang secara otomatis mendeteksi target eksekusi menggunakan konstanta `kIsWeb`:

- **Jika berjalan di Web (`kIsWeb == true`) → `runWebPlatform()` (`lib/main_web.dart`)**:
  - Mengaktifkan `usePathUrlStrategy()` agar URL bersih tanpa tanda `#` (contoh: `/admin/overview`).
  - Menginisialisasi format tanggal lokal Indonesia (`id_ID`) dan `CacheService` (`SharedPreferences`) yang di-override ke dalam `ProviderScope` (Riverpod).
  - Menjalankan `MaterialApp.router` dengan `GoRouter` (`routerProvider`), dukungan **Light Mode & Dark Mode** (`themeProvider`), serta *auth guard* reaktif melalui `RouterNotifier`.
  - **Rute Web**:
    - `/` — **Landing Page** publik (Hero + live telemetry preview, keunggulan, statistik demplot, profil tim PPKO, kontak).
    - `/admin/login` — Halaman login khusus role **`ADMIN`**.
    - `/admin/overview` — Ringkasan KPI seluruh lahan, status server, kondisi demplot, dan *quick actions*.
    - `/admin/farms` — Detail telemetri per demplot, grafik tren NPK/kelembaban/suhu/pH, serta ekspor data **CSV & JSON**.
    - `/admin/alerts` — Pemantauan peringatan anomali sensor (Kritis, Waspada, Informasi) dengan pencarian & filter.
    - `/admin/users` — Manajemen akun pengguna & kader digital (`ADMIN`, `KADER_DIGITAL`, `OPERATOR`, `USER`).
    - `/admin/server-monitor` — Metrik perangkat keras server (CPU, RAM, uptime, PostgreSQL, MQTT) dan *live terminal log viewer*.
    - `/admin/activity-logs` — Audit log sistem dengan 2 tab: Riwayat Login Kader & Riwayat Penyiraman/Aktuasi.

- **Jika berjalan di Mobile / Native (`kIsWeb == false`) → `runMobileApp()` (`lib/main_mobile.dart`)**:
  - Secara otomatis membuka koneksi persisten ke broker MQTT (`MqttService.instance.connect()`) dengan mekanisme *auto-reconnect*.
  - Menjalankan `MobileMainLayout` berbasis `BottomNavigationBar` dengan 4 layar utama:
    1. **Dashboard (`DashboardView`)**: Pemilihan Demplot, Banner Siklus Tanam (*Crop Cycle*), Status Sistem & MQTT, Kartu Risiko EWS Ulat, Kartu KPI Sensor (Suhu, Kelembaban Udara, Kelembaban Tanah, pH, NPK, Cahaya/Lux), Grafik Tren Kelembaban Tanah 7 Hari, Kontrol Pompa DSS (Pupuk Cair, Pestisida, Air Bersih + Emergency Stop), dan Riwayat Penyiraman Terbaru.
    2. **Analitik (`AnalyticsView`)**: Switcher Demplot & periode (`7d` / `30d`), Ringkasan KPI, *Soil Health Score* (0–100), Ekstrem & Tren Harian NPK, Catatan Aktivitas Budidaya (tambah & filter `WATERING`, `FERTILIZATION`, `SPRAYING`), serta tombol **Ekspor Laporan PDF**.
    3. **Peringatan (`AlertsView`)**: Evaluasi aturan ambang batas sensor secara otomatis untuk mendeteksi node offline, kekeringan kritis, dan suhu ekstrem.
    4. **Perangkat (`DevicesView`)**: Pemantauan konektivitas `ONLINE`/`OFFLINE`, kekuatan sinyal, daya baterai, dan waktu kirim terakhir tiap node ESP32 per demplot.

---

### Alur Kerja & Proses Sistem

Berikut adalah gambaran menyeluruh arsitektur komunikasi dan aliran data pada ekosistem **AGRI-MOTION**:

```mermaid
flowchart LR
    subgraph Field["Lahan Pertanian (IoT Hardware)"]
        ESP_S["ESP32 Sensor Nodes<br/>(node-1a, node-2a, node-3a)"]
        ESP_P["ESP32 Pumps Controller<br/>(Relay Pupuk, Pestisida, Air)"]
    end

    subgraph Cloud["VPS Server (103.174.114.65 / agrimotion.id)"]
        MQTT["MQTT Broker<br/>(Port 1883)"]
        API["NestJS Backend API<br/>(HTTPS /api + WSS + SSE)"]
        DB[("PostgreSQL Database")]
        ML["ML / DSS & EWS Engine"]
    end

    subgraph Frontend["AGRI-MOTION Frontend (Flutter)"]
        WEB["Web Platform<br/>(Landing + Admin Portal)<br/>Riverpod + GoRouter + SWR Cache"]
        MOB["Mobile App<br/>(Petani & Kader Digital)<br/>Dashboard + DSS/EWS + PDF"]
    end

    ESP_S -->|Publish Telemetri| MQTT
    MQTT -->|Ingest Data| API
    API <--> DB
    API <--> ML

    WEB <-->|REST API + JWT + Health Poll| API
    MOB <-->|REST API Polling 10s| API
    MOB -->|Publish Cmd: agrimotion/device/pumps/cmd| MQTT
    MQTT -->|Forward Cmd| ESP_P
    ESP_P -->|Publish Feedback: agrimotion/device/pumps/status| MQTT
    MQTT -->|Subscribe Status| MOB
```

#### 1. Alur Autentikasi, Keamanan & HTTP Client (`ApiClient` & `AuthNotifier`)
1. Pada portal Web Admin, `AuthNotifier` memeriksa sesi tersimpan di `TokenStorage` (`SharedPreferences`) saat startup.
2. Saat admin login di `/admin/login`, kredensial dikirim ke `POST /api/auth/login`.
3. Respons JWT diurai dan **role diverifikasi secara ketat** — hanya akun dengan role `ADMIN` yang diizinkan masuk ke `/admin/*`.
4. `RouterNotifier` mendengarkan perubahan `authProvider` dan memicu evaluasi `redirect` di `GoRouter` (mencegah akses tanpa sesi dan mencegah flicker saat `AuthStatus.loading`).
5. Setiap request terautentikasi melalui `ApiClient` secara otomatis:
   - Menyisipkan header `Authorization: Bearer <token>` dan header anti-cache (`Cache-Control: no-cache, no-store, must-revalidate`).
   - Melakukan **auto-retry hingga 2 kali** (jeda 1,5 detik) untuk permintaan `GET` jika terjadi HTTP `502`/`503`, `NetworkException`, atau timeout (`15 detik`).
   - Jika server mengembalikan HTTP `401 Unauthorized`, sesi lokal langsung dibersihkan (`clearSession()`) dan `forceLogout()` dipanggil untuk mengarahkan pengguna kembali ke halaman login.
   - Memantau status online/offline server secara global via `serverOnlineStateProvider`.

#### 2. Alur Pemantauan Telemetri Real-Time & Polling Cerdas (Mobile)
1. `DashboardView` mengambil seluruh telemetri terbaru via `SensorService.fetchAllLatestTelemetry()` (`GET /api/telemetry/latest`) dan memetakannya berdasarkan `deviceId` (UUID) dengan urutan *timestamp* terbaru (*descending*).
2. **Concurrency Guard (`_isFetching`)**: Mencegah penumpukan HTTP request paralel jika jaringan sedang lambat.
3. **Polling Berkala + Exponential Backoff**:
   - Kondisi normal: polling setiap **10 detik**.
   - Jika gagal berturut-turut ≥ 3 kali (`maxConsecutiveFailures`), interval polling meningkat secara eksponensial mulai dari **5 detik** hingga maksimal **60 detik**, lalu kembali normal otomatis saat koneksi pulih.
4. **Deteksi Data Usang (*Staleness Detection*)**: Jika server merespons HTTP `200`, tetapi timestamp data terbaru lebih lama dari **5 menit**, banner peringatan data usang akan ditampilkan untuk mendeteksi kemungkinan gangguan node ESP32 atau broker MQTT.
5. **Lifecycle Awareness (`WidgetsBindingObserver`)**: Saat aplikasi masuk ke *background* (`paused`), timer polling dihentikan untuk menghemat baterai; saat pengguna kembali (`resumed`), aplikasi segera melakukan *force-fetch* dan memulai ulang timer bersih.

#### 3. Alur Kontrol Aktuator Pompa: DSS + EWS Guardrail + MQTT
Proses penyiraman, pemupukan, dan penyemprotan pestisida dirancang aman dengan lapisan validasi agronomi:

```mermaid
sequenceDiagram
    actor User as Petani / Kader
    participant Dialog as DssActuationDialog
    participant Calc as ActuationCalculator (Lokal)
    participant API as Backend ML (DSS/EWS)
    participant MQTT as MqttService (Broker)
    participant ESP as ESP32 Pumps Controller

    User->>Dialog: Pilih aksi (Pupuk / Pestisida / Air)
    Dialog->>Calc: Hitung rekomendasi & estimasi awal (Offline-ready)
    alt Pupuk Cair
        Dialog->>API: GET /api/dss/recommendation/:demplotId
        API-->>Dialog: Rekomendasi dosis ML + alasan
    else Pestisida
        Dialog->>API: GET /api/ews/status/:demplotId
        API-->>Dialog: Status risiko hama ulat & flag pesticideAllowed
    end
    User->>Dialog: Konfirmasi dosis
    Dialog->>Calc: Validasi EWS Guardrail & konversi ke detik (+ flush delay)
    Dialog->>MQTT: Publish "D{n}_{PUPUK|PESTI|AIR}_ON"
    MQTT->>ESP: Forward perintah relay ON
    ESP-->>MQTT: Publish "STATUS: ... ON"
    MQTT-->>User: Tampilkan SnackBar Feedback ESP32
    Note over Dialog,User: Countdown timer berjalan di UI
    Dialog->>MQTT: Publish "D{n}_{PUPUK|PESTI|AIR}_OFF" saat waktu habis / stop manual
    MQTT->>ESP: Matikan relay pompa
```

- **Rumus Konversi Fisik ke Durasi Pompa (`ActuationCalculator`)**:
  - **Pupuk Cair** (debit $0.125\text{ g/s}$): $\text{durasi} = \text{round}\left(\frac{\text{gram}}{0.125} + \text{flushDelay}\right)$
  - **Pestisida** (debit $0.042\text{ mL/s}$): $\text{durasi} = \text{round}\left(\frac{\text{mL}}{0.042} + \text{flushDelay}\right)$
  - **Air Bersih** (debit $0.05\text{ L/s}$, tanpa *flush delay*): $\text{durasi} = \text{round}\left(\frac{\text{Liter}}{0.05}\right)$
  - **Kompensasi *Flushing Dead Volume* Pipa**: Demplot 1 = `2.0 detik`, Demplot 2 = `3.5 detik`, Demplot 3 = `5.0 detik`.
- **Guardrail Batas Aman (EWS)**:
  - **Pupuk Cair**: Diizinkan `5.0 – 60.0 gram` (mencegah defisiensi dan *fertilizer burn*).
  - **Pestisida**: Diizinkan `0.5 – 3.0 mL` (mencegah fitotoksisitas) + **Kunci Panen (*Harvest Lock*)** jika `pesticideAllowed == false` (misalnya Sawi pada HST ≥ 35 hari dilarang disemprot pestisida kimia demi keamanan konsumsi).
  - **Air Bersih**: Diizinkan `2.0 – 25.0 Liter` dan **ditolak otomatis** jika kelembaban tanah saat ini > 80% (mencegah *waterlogging* & busuk akar).
- **Emergency Fail-Safe**: Tersedia perintah darurat `ALL_OFF` yang mematikan seluruh relay ESP32, termasuk listener `onBeforeUnload`/`onUnload` ketika diakses melalui web agar pompa tidak tertinggal menyala saat tab ditutup.

#### 4. Alur Evaluasi Peringatan Dini (`AlertService`)
Data telemetri terbaru dari tiap node dikelompokkan dan dievaluasi secara otomatis terhadap ambang batas:
- **Node Offline (`INFO`)**: Node tidak mengirim data selama ≥ 1 jam.
- **Kelembaban Tanah**: Kritis jika < 25%; Peringatan jika 25% – 30%.
- **Suhu Udara**: Kritis jika > 35°C; Peringatan jika 32°C – 35°C.
- Hasil peringatan diurutkan berdasarkan tingkat keparahan (**Critical → Warning → Info**) lalu berdasarkan waktu terbaru.

#### 5. Alur Caching (SWR), Siklus Tanam & Ekspor Laporan (PDF/CSV/JSON)
- **Stale-While-Revalidate (SWR) Cache (`CacheService`)**: Pada Web Landing Page, Admin Overview, User List, dan Activity Logs, data dari memori/`SharedPreferences` langsung dirender ke layar untuk respon instan, sementara pembaruan data berjalan di latar belakang (*background revalidation*).
- **Siklus Tanam (`CropCycleService`)**: Petani dapat memulai siklus tanam baru (`POST /api/crop-cycles/start`), memantau **HST (Hari Setelah Tanam)**, fase pertumbuhan, dan progres panen secara langsung pada banner dashboard, mencatat panen beserta hasil panen dalam kg (`POST /api/crop-cycles/harvest/:id`), serta meninjau riwayat siklus.
- **Laporan PDF (`AnalyticsPdfGenerator`)**: Mengambil data laporan teragregasi (`weekly` 7 hari, `monthly` 30 hari, atau `cycle` satu siklus tanam) via `GET /api/reports/demplot/:id`. Jika endpoint laporan mengembalikan `401` atau `404`, `SensorService` secara otomatis merakit **fallback report** secara paralel dari 5 endpoint aktif (`analytics/overview`, `analytics/demplot`, `activities`, `trends/soil-moisture`, dan `crop-cycles/active`), lalu merender dokumen PDF A4 siap cetak/bagikan menggunakan `pdf` & `printing`.
- **Ekspor CSV & JSON (Web)**: Pada halaman `/admin/farms`, admin dapat mengunduh rekaman telemetri historis dalam format `.csv` maupun `.json` menggunakan `file_saver`.

---

### Teknologi & Pustaka yang Digunakan

| Kategori | Teknologi / Package | Versi | Kegunaan |
| :--- | :--- | :---: | :--- |
| **Framework & SDK** | Flutter & Dart SDK | `^3.6.0` | Cross-platform UI framework (Web, Android, iOS, Desktop) |
| **State Management** | `flutter_riverpod` | `^2.6.1` | State management reaktif, dependency injection & providers (Web) |
| **Routing** | `go_router` | `^14.8.1` | Declarative URL routing, `ShellRoute`, dan auth redirect guard |
| **Web URL Strategy** | `flutter_web_plugins` | SDK | Path-based URL strategy (`usePathUrlStrategy`) tanpa `#` |
| **HTTP Networking** | `http` | `^1.4.0` | Komunikasi REST API ke server NestJS & SSE streaming |
| **IoT Messaging** | `mqtt_client` | `^10.5.1` | Komunikasi MQTT TCP langsung ke broker untuk kontrol pompa ESP32 |
| **Realtime Stream** | `web_socket_channel` | `^3.0.2` | Konsumsi stream WebSocket (`wss://`) dengan exponential backoff |
| **Charts & Visualisasi** | `fl_chart` | `^0.70.2` | Grafik tren telemetri, dual-axis chart, dan tren kelembaban 7 hari |
| **Local Storage** | `shared_preferences` | `^2.5.2` | Penyimpanan sesi JWT (`TokenStorage`) dan SWR cache (`CacheService`) |
| **PDF & Printing** | `pdf` & `printing` | `^3.13.0` / `^5.15.0` | Pembuatan dokumen laporan analitik A4 PDF & dialog cetak/simpan |
| **File Export & Web** | `file_saver` & `universal_html` | `^0.2.14` / `^2.3.0` | Ekspor file CSV/JSON serta fail-safe `onBeforeUnload` di Web |
| **UI, Icons & Font** | `google_fonts`, `lucide_icons`, `cupertino_icons` | `^6.2.1` / `^0.257.0` / `^1.0.8` | Tipografi Inter, ikon modern, dan desain Material 3 (Light/Dark) |
| **Format & Lokalisasi** | `intl` | `^0.20.2` | Format tanggal, waktu, dan angka lokal Indonesia (`id_ID`) |
| **Dev & Linting** | `flutter_lints`, `flutter_launcher_icons` | `^5.0.0` / `^0.14.3` | Analisis statis kode Dart & generator ikon aplikasi multi-platform |

---

### Konfigurasi Demplot, API & MQTT

#### Endpoint Backend Utama (`lib/core/constants/api_constants.dart`)
Base URL default: **`https://agrimotion.id/api`** *(dapat di-override saat build/run via `--dart-define=API_URL=...`)*.

| Modul | Method & Endpoint | Deskripsi |
| :--- | :--- | :--- |
| **Auth** | `POST /auth/login`, `POST /auth/register`, `GET /auth/profile` | Autentikasi JWT & profil pengguna |
| **Telemetri** | `GET /telemetry/latest`, `GET /telemetry/history` | Data sensor terbaru & riwayat terpaginasi |
| **Tren & Analitik** | `GET /telemetry/trends/soil-moisture/:demplotId`, `GET /telemetry/analytics/overview`, `GET /analytics/demplot/:demplotId` | Tren kelembaban 7 hari, ringkasan metrik, *Soil Health Score*, & ekstrem harian |
| **DSS & EWS (ML)** | `GET /api/dss/recommendation/:demplotId`, `GET /api/ews/status/:demplotId` | Rekomendasi dosis pupuk ML & status risiko hama ulat |
| **Siklus Tanam** | `GET /api/crop-cycles/active/:demplotId`, `POST /api/crop-cycles/start`, `POST /api/crop-cycles/harvest/:id`, `GET /api/crop-cycles/history/:demplotId` | Manajemen siklus tanam, HST, panen, & histori |
| **Aktivitas & Laporan** | `GET/POST /api/activities`, `GET /api/activities/summary/:demplotId`, `GET /api/reports/demplot/:demplotId`, `GET /api/actuations/analytics/water-usage` | Log budidaya, analisis penggunaan air, & data laporan PDF |
| **Lahan & Perangkat** | `GET /farms`, `GET /devices`, `GET /devices/status` | Daftar demplot & status konektivitas perangkat |
| **Manajemen User** | `GET/POST /users`, `DELETE /users/:id` | CRUD akun admin, kader digital, & operator |
| **Alerts & Audit Log** | `GET /alerts`, `GET /user-logins`, `GET /watering-logs` | Peringatan anomali, log login kader, & log penyiraman |
| **Server Monitor** | `GET /health`, `GET /system/info`, `GET /server/logs/sse`, `WSS wss://agrimotion.id/ws` | Kesehatan database/MQTT, metrik CPU/RAM, & live stream log |

#### Konfigurasi MQTT (`lib/core/config/mqtt_config.dart`)
- **Broker Host**: `103.174.114.65` | **Port**: `1883` (TCP)
- **Client ID**: `agrimotion-mobile-<timestamp_ms>` (unik per perangkat)
- **Topik Publish (Perintah ke ESP32)**: `agrimotion/device/pumps/cmd`
  - Format payload: `D1_PUPUK_ON`, `D1_PUPUK_OFF`, `D2_PESTI_ON`, `D3_AIR_ON`, dst., serta `ALL_OFF` (*Emergency Stop*).
- **Topik Subscribe (Feedback dari ESP32)**: `agrimotion/device/pumps/status`
- **Keep-Alive**: `30 detik` | **Reconnect Delay**: `5 detik` | **Connect Timeout**: `10 detik`.

---

## :zap: Usage

### :electric_plug: Installation

Ikuti langkah berikut untuk menginstal dan menyiapkan proyek di mesin lokal Anda (**macOS**, **Linux**, maupun **Windows**):

1. **Pastikan Flutter SDK sudah terpasang** dan berada di `PATH` sistem:
   ```bash
   flutter --version
   flutter doctor
   ```

2. **Clone repositori**:
   ```bash
   git clone https://github.com/PPK-Ormawa-BEMFMIPAUNUD/agrimotion-frontend.git
   cd agrimotion-frontend
   ```

3. **Unduh seluruh dependensi Dart & Flutter**:
   ```bash
   flutter pub get
   ```

4. **(Khusus macOS / iOS)** Pasang dependensi CocoaPods apabila menargetkan iOS atau macOS:
   ```bash
   cd ios && pod install && cd ..
   ```

5. **Verifikasi perangkat target yang tersedia** (Chrome, Android Emulator, iOS Simulator, atau perangkat fisik):
   ```bash
   flutter devices
   ```

---

### :package: Commands

#### Menjalankan Aplikasi (Development)

```bash
# 1. Jalankan secara otomatis sesuai platform target (lib/main.dart mendeteksi kIsWeb)
flutter run

# 2. Jalankan Web Platform (Landing Page & Admin Portal) di Google Chrome
flutter run -d chrome -t lib/main_web.dart

# 3. Jalankan Mobile App di Android / iOS Emulator atau perangkat fisik
flutter run -t lib/main_mobile.dart

# 4. Jalankan dengan Custom Backend API URL (misalnya backend lokal)
flutter run -d chrome -t lib/main_web.dart --dart-define=API_URL=http://localhost:3000/api
```

#### Perintah Utilitas & Kualitas Kode

```bash
# Analisis statis (linting & pengecekan error Dart)
flutter analyze

# Format seluruh kode Dart sesuai standar resmi
dart format lib/

# Regenerasi launcher icon (Android, iOS, Web, Windows) dari assets/icon/icon.png
dart run flutter_launcher_icons

# Bersihkan cache build jika terjadi konflik dependensi/build
flutter clean && flutter pub get
```

---

## :wrench: Development

### :notebook: Pre-Requisites

Pastikan lingkungan pengembangan Anda telah dilengkapi dengan komponen berikut:

- **Flutter SDK** (kompatibel dengan Dart SDK `^3.6.0`)
- **Git** untuk kontrol versi
- **IDE**: Visual Studio Code (dengan ekstensi *Flutter* & *Dart*) atau Android Studio
- **Target Android**:
  - Java Development Kit (**JDK 17**) — sesuai `android/app/build.gradle`
  - Android SDK & Android NDK (`28.2.13676358`)
- **Target iOS / macOS** *(khusus macOS)*:
  - Xcode terbaru & Xcode Command Line Tools
  - CocoaPods (`gem install cocoapods`)
- **Target Web**:
  - Google Chrome atau browser berbasis Chromium

---

### :nut_and_bolt: Development Environment

1. **Fork & Clone repositori** ke workstation lokal Anda, lalu jalankan `flutter pub get`.
2. **Konfigurasi Endpoint & IoT (Opsional untuk Staging/Lokal)**:
   - **Backend API URL**: Gunakan flag `--dart-define=API_URL=<url>` saat menjalankan perintah `flutter run` atau sesuaikan default di `lib/core/constants/api_constants.dart`.
   - **MQTT Broker**: Host, port, dan nama topik diatur terpusat pada `lib/core/config/mqtt_config.dart`.
   - **Mapping Demplot & Device UUID**: Apabila ada penambahan Demplot atau Node ESP32 baru pada database PostgreSQL backend, sinkronkan UUID-nya pada `lib/core/config/demplot_config.dart`.
3. **Pengujian Dual Mode**:
   - Karena `lib/main.dart` menggunakan `kIsWeb` untuk memilih antara `runWebPlatform()` dan `runMobileApp()`, pastikan kode bersama di `lib/core/` yang digunakan oleh Web **tidak** mengimpor `dart:io` secara langsung (contohnya `ApiClient` hanya menangkap `http.ClientException`, bukan `SocketException`).

---

### :file_folder: File Structure

```text
agrimotion-frontend/
├── android/                                # Konfigurasi native Android (Gradle, JDK 17)
├── ios/                                    # Konfigurasi native iOS (Xcode, Podfile)
├── web/                                    # Entry point Web (index.html, manifest.json, icons)
├── linux/ | macos/ | windows/              # Konfigurasi platform Desktop
├── assets/
│   ├── logo.png                            # Logo resmi AGRI-MOTION (UI & Header PDF)
│   └── icon/icon.png                       # Sumber launcher icon multi-platform
├── lib/
│   ├── main.dart                           # Entry point universal (switch kIsWeb -> Web / Mobile)
│   ├── main_web.dart                       # Bootstrap Web Platform (Riverpod, GoRouter, CacheService)
│   ├── main_mobile.dart                    # Bootstrap Mobile App (MQTT auto-connect, MobileMainLayout)
│   ├── core/
│   │   ├── config/
│   │   │   ├── api_config.dart             # Adapter konfigurasi API (delegasi ke ApiConstants)
│   │   │   ├── demplot_config.dart         # Single source of truth pemetaan Demplot <-> Node UUID
│   │   │   └── mqtt_config.dart            # Konfigurasi Broker MQTT, port, topik, dan timeout
│   │   ├── constants/
│   │   │   ├── api_constants.dart          # Seluruh URL endpoint REST, SSE, WSS, & interval polling
│   │   │   └── app_constants.dart          # Konstanta aplikasi, threshold sensor, breakpoint, enum role
│   │   ├── models/                         # Data model (SensorData, EwsStatus, CropCycle, Analytics, Report, dll.)
│   │   ├── network/
│   │   │   ├── api_client.dart             # HTTP wrapper: JWT injection, retry, 401 handler, error mapping
│   │   │   └── sse_client.dart             # Konsumen SSE & WebSocket + ServerLogStreamService
│   │   ├── router/
│   │   │   └── app_router.dart             # Definisi GoRouter, ShellRoute admin, & auth guard
│   │   ├── services/
│   │   │   ├── activity_log_service.dart   # Fetch log login kader & log penyiraman (dengan fallback)
│   │   │   ├── alert_service.dart          # Engine evaluasi aturan anomali sensor & node offline
│   │   │   ├── cache_service.dart          # SWR Cache layer (In-Memory + SharedPreferences)
│   │   │   ├── crop_cycle_service.dart     # API siklus tanam (active, start, harvest, history)
│   │   │   ├── ews_service.dart            # Fetch status EWS hama ulat + offline harvest-lock fallback
│   │   │   ├── mqtt_service.dart           # Singleton MQTT TCP client (connect, publish, status stream)
│   │   │   ├── sensor_service.dart         # Fetch telemetri, tren, analitik, aktivitas, & report fallback
│   │   │   ├── user_service.dart           # CRUD pengguna & kader digital (Riverpod providers)
│   │   │   └── watering_log_service.dart   # Riwayat penyiraman terbaru untuk dashboard mobile
│   │   ├── theme/
│   │   │   ├── app_theme.dart              # Tema Material 3 lengkap (Light Emerald & Dark Slate)
│   │   │   └── colors.dart                 # Design tokens palet warna AgriMotion & Terminal Monitor
│   │   └── utils/
│   │       ├── actuation_calculator.dart   # Kalkulasi debit pompa, flush delay, DSS lokal & guardrail EWS
│   │       ├── analytics_pdf_generator.dart# Generator laporan PDF A4 siap cetak/unduh
│   │       ├── pump_command.dart           # Builder payload perintah MQTT ESP32 (D1_PUPUK_ON, ALL_OFF)
│   │       ├── mock_control_helper.dart    # Helper dialog/snackbar notifikasi aksi simulasi
│   │       └── responsive_layout.dart      # Utilitas layout responsif
│   ├── features/                           # Modul Fitur Web Platform (Clean Feature-Based)
│   │   ├── landing/presentation/pages/     # landing_page.dart (Beranda publik + live telemetry)
│   │   ├── auth/                           # token_storage.dart, user_model.dart, auth_controller.dart, login_page.dart
│   │   ├── dashboard/presentation/pages/   # overview_page.dart (Admin KPI & overview demplot)
│   │   ├── telemetry/presentation/pages/   # farm_detail_page.dart (Grafik detail + ekspor CSV/JSON)
│   │   ├── alerts/presentation/pages/      # alerts_page.dart (Peringatan anomali admin)
│   │   ├── users/presentation/pages/       # user_list_page.dart (Manajemen kader digital)
│   │   ├── server_monitor/presentation/    # server_monitor_page.dart (Metrik VPS & live terminal log)
│   │   └── activity_logs/                  # activity_log_models.dart & activity_logs_page.dart
│   ├── shared/widgets/                     # Komponen UI bersama Web (AdminShellLayout, Sidebar, Topbar, MetricCard, StatusBadge, SkeletonLoader)
│   └── mobile/presentation/                # Modul UI Aplikasi Mobile (Petani & Kader)
│       ├── layout/                         # mobile_main_layout.dart & top_app_bar.dart
│       ├── dashboard/                      # dashboard_view.dart + widgets (CropCycleBanner, DssActuationDialog, SoilMoistureTrendCard, dll.)
│       ├── analytics/                      # analytics_view.dart + widgets (SoilHealthCard, DailyExtremesCard, TreatmentActivitySection, ReportPeriodDialog, dll.)
│       ├── alerts/                         # alerts_view.dart
│       ├── devices/                        # devices_view.dart
│       └── settings/                       # settings_view.dart
├── analysis_options.yaml                   # Konfigurasi Dart analyzer (flutter_lints)
└── pubspec.yaml                            # Manifest proyek, dependensi, aset, & launcher icons
```

| No | File / Direktori | Penjelasan |
| :-: | :--- | :--- |
| 1 | `lib/main.dart` | Entry point utama yang mengarahkan ke Web Platform (`kIsWeb`) atau Mobile App. |
| 2 | `lib/main_web.dart` | Inisialisasi Web Platform: `PathUrlStrategy`, locale `id_ID`, `CacheService`, Riverpod, dan `GoRouter`. |
| 3 | `lib/main_mobile.dart` | Inisialisasi Mobile App: koneksi persisten `MqttService` dan shell navigasi `MobileMainLayout`. |
| 4 | `lib/core/router/app_router.dart` | Pengaturan rute publik (`/`) dan rute terlindungi (`/admin/*`) dengan `RouterNotifier` auth guard. |
| 5 | `lib/core/network/api_client.dart` | Klien HTTP terpusat dengan auto-injeksi JWT Bearer, anti-cache, retry otomatis, dan proteksi 401. |
| 6 | `lib/core/services/mqtt_service.dart` | Singleton MQTT client untuk mengirim perintah pompa ke ESP32 dan menerima feedback status real-time. |
| 7 | `lib/core/services/sensor_service.dart` | Layanan utama pengambilan telemetri, tren, analitik, aktivitas budidaya, serta komposisi laporan PDF fallback. |
| 8 | `lib/core/utils/actuation_calculator.dart` | Kalkulator debit pompa, *flushing delay*, rekomendasi DSS offline, dan *guardrail* validasi keamanan EWS. |
| 9 | `lib/core/utils/analytics_pdf_generator.dart` | Generator dokumen laporan analitik format PDF A4 (header, ringkasan eksekutif, tabel harian). |
| 10 | `lib/core/config/demplot_config.dart` | Registri terpusat pemetaan 3 Demplot (`Bunga Pacah`, `Sawi`, `Cabai`) dan UUID node ESP32. |

---

### :hammer: Build

#### Build Web (Production)
```bash
# Build Flutter Web dengan base URL API produksi
flutter build web --release -t lib/main_web.dart --dart-define=API_URL=https://agrimotion.id/api
```
Output build tersedia di direktori `build/web/`.

#### Build Android (APK & App Bundle)
```bash
# Build Release APK (siap pasang langsung ke perangkat Android)
flutter build apk --release -t lib/main_mobile.dart --dart-define=API_URL=https://agrimotion.id/api

# Build Split-per-ABI APK (ukuran file lebih kecil per arsitektur CPU)
flutter build apk --release --split-per-abi -t lib/main_mobile.dart

# Build Android App Bundle (.aab) untuk distribusi Google Play Store
flutter build appbundle --release -t lib/main_mobile.dart
```
> **Catatan Signing Android**: Pada `android/app/build.gradle`, `buildTypes.release` saat ini masih menggunakan `signingConfigs.debug` dan `applicationId = "com.example.agrimotion"`. Untuk rilis produksi/Play Store, ubah `applicationId` (misalnya `id.agrimotion.app`) dan konfigurasikan `keystore` release signing terlebih dahulu.

#### Build iOS (macOS)
```bash
flutter build ios --release -t lib/main_mobile.dart --dart-define=API_URL=https://agrimotion.id/api
```
Selanjutnya buka `ios/Runner.xcworkspace` di Xcode untuk proses *Archive* dan distribusi.

---

### :rocket: Deployment

#### 1. Deployment Web Platform (VPS + Nginx)
Karena Web Platform menggunakan `usePathUrlStrategy()` (routing berbasis path tanpa `#`), web server **wajib** mengarahkan seluruh rute yang tidak cocok dengan file statis kembali ke `/index.html`:

```nginx
server {
    listen 443 ssl http2;
    server_name agrimotion.id;

    root /var/www/agrimotion-web;
    index index.html;

    # SPA fallback untuk GoRouter PathUrlStrategy
    location / {
        try_files $uri $uri/ /index.html;
    }

    # Reverse proxy ke NestJS Backend API
    location /api/ {
        proxy_pass http://127.0.0.1:3000/api/;
        proxy_http_version 1.1;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }

    # Proxy WebSocket untuk telemetri real-time
    location /ws {
        proxy_pass http://127.0.0.1:3000/ws;
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection "upgrade";
    }
}
```

Langkah deploy cepat ke VPS:
```bash
flutter build web --release -t lib/main_web.dart --dart-define=API_URL=https://agrimotion.id/api
rsync -avz --delete build/web/ user@103.174.114.65:/var/www/agrimotion-web/
```

#### 2. Distribusi Mobile App (Android)
1. Jalankan `flutter build apk --release -t lib/main_mobile.dart`.
2. Distribusikan file `build/app/outputs/flutter-apk/app-release.apk` kepada kader digital & petani di Desa Nyanglan (atau unggah `.aab` ke Google Play Console setelah konfigurasi release keystore).
3. Pastikan perangkat pengguna memiliki akses internet ke `https://agrimotion.id/api` (HTTPS/443) dan `103.174.114.65:1883` (TCP MQTT) agar telemetri dan kontrol pompa berjalan lancar.

---

## :cherry_blossom: Community

Repositori ini merupakan bagian dari ekosistem terbuka pengembangan **AGRI-MOTION** oleh **PPKO BEM FMIPA Universitas Udayana 2026**. Diskusi, pelaporan kendala lapangan, dan kolaborasi pengembangan fitur sangat terbuka bagi tim internal maupun kontributor eksternal.

- **Organisasi GitHub**: [PPK-Ormawa-BEMFMIPAUNUD](https://github.com/PPK-Ormawa-BEMFMIPAUNUD)
- **Repositori**: [agrimotion-frontend](https://github.com/PPK-Ormawa-BEMFMIPAUNUD/agrimotion-frontend)
- **Email Tim**: `ppkormawabemfmipaunud2026@gmail.com`

### :fire: Contribution

Kontribusi Anda sangat kami apresiasi. Berikut beberapa cara untuk berkontribusi pada proyek ini:

1. **Report a bug** <br>
   Jika Anda menemukan bug pada tampilan, telemetri, MQTT, atau ekspor PDF, silakan laporkan melalui [GitHub Issues](https://github.com/PPK-Ormawa-BEMFMIPAUNUD/agrimotion-frontend/issues) dengan menyertakan langkah reproduksi dan tangkapan layar.

2. **Request a feature** <br>
   Punya ide peningkatan fitur untuk petani atau admin? Ajukan proposal fitur baru melalui [GitHub Issues](https://github.com/PPK-Ormawa-BEMFMIPAUNUD/agrimotion-frontend/issues).

3. **Create a pull request** <br>
   Fork repositori ini, buat branch fitur baru, pastikan kode lolos `flutter analyze`, lalu ajukan [Pull Request](https://github.com/PPK-Ormawa-BEMFMIPAUNUD/agrimotion-frontend/pulls).

> Baru mengenal open-source? Pelajari panduan dasar di [Introduction to Open Source](https://www.digitalocean.com/community/tutorial_series/an-introduction-to-open-source) dan cara membuat PR di [How to Create a Pull Request on GitHub](https://www.digitalocean.com/community/tutorials/how-to-create-a-pull-request-on-github).

### :cactus: Branches

Pengembangan proyek mengikuti alur kerja berbasis fitur (*Feature Branch Workflow*):

1. **`main`** adalah branch utama/produksi yang selalu berada dalam kondisi stabil dan siap *build*.
2. **Branch fitur** dibuat dari `main` dengan prefiks yang deskriptif sesuai domain perubahan, seperti yang telah digunakan pada repositori ini:
   - `feat/web-landing-dashboard` — pengembangan fitur Web Landing Page & Portal Admin.
   - `feat/mobile-dss-actuation` — pengembangan fitur Mobile DSS, EWS, & aktuasi pompa.
   - Pola umum: `feat/<nama-fitur>`, `fix/<nama-bug>`, `chore/<deskripsi>`.

**Langkah bekerja dengan branch fitur:**
1. Buat branch baru dari `main`:
   ```bash
   git checkout main && git pull origin main
   git checkout -b feat/nama-fitur
   ```
2. Lakukan perubahan secara modular dan commit menggunakan *Conventional Commits*.
3. Jalankan `flutter analyze` untuk memastikan tidak ada error atau lint kritis.

**Langkah membuat Pull Request:**
1. Ajukan PR ke branch `main`.
2. Sertakan deskripsi perubahan yang jelas; jika perubahan menyentuh UI/UX, wajib melampirkan tangkapan layar (*before/after*).
3. Pastikan PR lolos review sebelum di-merge.

### :exclamation: Guideline

- **Lint & Analisis Statis**: Patuhi aturan `package:flutter_lints/flutter.yaml` yang dikonfigurasi di `analysis_options.yaml`. Jalankan `flutter analyze` sebelum commit.
- **Conventional Commits**: Gunakan format pesan commit standar seperti pada riwayat repositori ini:
  - `feat(mobile): ...` / `feat(analytics): ...` — penambahan fitur baru
  - `fix(sensor_service): ...` — perbaikan bug
  - `build: ...` — perubahan konfigurasi build atau dependensi
  - `docs: ...` — pembaruan dokumentasi
- **Kompatibilitas Web**: Jangan mengimpor `dart:io` pada file di `lib/core/` yang dipakai oleh Web Platform (`ApiClient`, `SseClient`, `CacheService`, dll.). Gunakan pengecekan `kIsWeb` atau `universal_html` bila diperlukan.
- **Keamanan & Kredensial**: Jangan pernah menuliskan *hardcoded token*, password admin, atau kunci pribadi ke dalam kode sumber.
- **Konvensi UUID**: Saat memanggil endpoint telemetri yang menerima `deviceId`, selalu gunakan UUID valid dari `DemplotConfig` (bukan kode string seperti `"node-1a"`) untuk menghindari error HTTP 400 dari validasi DTO NestJS.

---

## :question: FAQ

<details>
<summary><strong>1. Apa perbedaan antara <code>main.dart</code>, <code>main_web.dart</code>, dan <code>main_mobile.dart</code>?</strong></summary>
<p>
<code>lib/main.dart</code> adalah entry point universal yang otomatis memeriksa <code>kIsWeb</code>: jika dijalankan di browser maka memuat <code>main_web.dart</code> (Landing Page + Admin Dashboard), sedangkan jika dijalankan di Android/iOS/Desktop maka memuat <code>main_mobile.dart</code> (Aplikasi Lapangan Petani dengan MQTT). Anda tetap bisa menjalankan masing-masing entry point secara eksplisit menggunakan flag <code>-t</code>.
</p>
</details>

<details>
<summary><strong>2. Mengapa login di Web Portal Admin ditolak meskipun email dan password benar?</strong></summary>
<p>
<code>AuthNotifier</code> menerapkan verifikasi role secara ketat. Hanya pengguna dengan role <code>ADMIN</code> yang diizinkan mengakses rute <code>/admin/*</code>. Akun dengan role <code>KADER_DIGITAL</code>, <code>OPERATOR</code>, atau <code>USER</code> akan ditolak di portal admin web.
</p>
</details>

<details>
<summary><strong>3. Mengapa tombol penyemprotan pestisida terkunci pada Demplot Sawi?</strong></summary>
<p>
Ini adalah fitur pengaman <strong>EWS Harvest Lock</strong>. Apabila status EWS dari backend mengembalikan <code>pesticideAllowed: false</code> (atau secara offline terdeteksi usia tanam Sawi ≥ 35 HST mendekati panen), aplikasi mengunci aktuasi pestisida kimia demi menjamin keamanan pangan hasil panen.
</p>
</details>

<details>
<summary><strong>4. Bagaimana perilaku aplikasi jika server backend atau broker MQTT sedang offline?</strong></summary>
<p>
Aplikasi dirancang tangguh terhadap gangguan jaringan lapangan:
<ul>
  <li><strong>Telemetry Polling</strong>: Otomatis menerapkan <em>exponential backoff</em> (5s → 60s) dan menampilkan banner peringatan <em>stale data</em> jika data &gt; 5 menit.</li>
  <li><strong>MQTT</strong>: <code>MqttService</code> otomatis mencoba koneksi ulang setiap 5 detik.</li>
  <li><strong>DSS & EWS</strong>: Jika API ML tidak terjangkau (timeout 4 detik), dialog otomatis beralih ke kalkulator agronomi lokal (<code>ActuationCalculator</code> / <code>EwsStatusModel.fallback</code>).</li>
  <li><strong>Web Portal</strong>: Data terakhir tetap tampil cepat berkat <code>CacheService</code> (pola SWR).</li>
</ul>
</p>
</details>

<details>
<summary><strong>5. Bagaimana cara mengarahkan aplikasi ke server backend lokal saat development?</strong></summary>
<p>
Gunakan argumen <code>--dart-define=API_URL=http://localhost:3000/api</code> pada perintah <code>flutter run</code> atau <code>flutter build</code>. Nilai ini dibaca langsung oleh <code>ApiConstants.baseUrl</code> tanpa perlu mengubah kode sumber.
</p>
</details>

---

## :page_facing_up: Resources

- [Flutter Official Documentation](https://docs.flutter.dev/)
- [Riverpod State Management Documentation](https://riverpod.dev/)
- [GoRouter Declarative Routing Package](https://pub.dev/packages/go_router)
- [FL Chart Visualization Library](https://pub.dev/packages/fl_chart)
- [MQTT Client for Dart/Flutter](https://pub.dev/packages/mqtt_client)
- [Dart PDF & Printing Package](https://pub.dev/packages/printing)
- [Organisasi GitHub PPK Ormawa BEM FMIPA UNUD](https://github.com/PPK-Ormawa-BEMFMIPAUNUD)

---

## :camera: Gallery

> *Tip: Simpan tangkapan layar aplikasi di folder `docs/screenshots/` lalu tautkan gambar-gambar di bawah ini agar tampil langsung di halaman repositori.*

| Modul | Deskripsi Tampilan | Preview |
| :--- | :--- | :---: |
| **Web Landing Page** | Beranda publik AGRI-MOTION dengan *live telemetry preview* dan profil demplot | *Tambahkan screenshot* |
| **Web Admin Overview** | Panel KPI utama, status konektivitas server, dan ringkasan 3 demplot | *Tambahkan screenshot* |
| **Web Server Monitor** | Terminal log *real-time* dengan filter level (`INFO`, `WARN`, `ERROR`, `HTTP`, `MQTT`) & metrik CPU/RAM | *Tambahkan screenshot* |
| **Mobile Dashboard & DSS** | Pemantauan sensor real-time, banner Siklus Tanam (HST), status EWS, & dialog aktuasi pompa MQTT | *Tambahkan screenshot* |
| **Mobile Analytics & PDF** | *Soil Health Score*, tren NPK harian, catatan budidaya, & pratinjau ekspor laporan PDF A4 | *Tambahkan screenshot* |

---

## :star2: Credit/Acknowledgment

Proyek **AGRI-MOTION** dikembangkan dan dikelola oleh:

- **Program & Pelaksana**: **PPKO BEM FMIPA Universitas Udayana 2026** — Gedung FH Bawah, Kampus FMIPA Bukit Jimbaran, Universitas Udayana, Bali.
- **Lokasi Mitra Implementasi**: **Desa Nyanglan, Kecamatan Banjarangkan, Kabupaten Klungkung, Bali**.
- **Kontributor Repositori**:
  - **Atha FajriPutra**
  - **SangPrabuNA**
  - Seluruh Tim PPKO BEM FMIPA Universitas Udayana 2026 (Divisi Frontend, Backend, IoT Hardware, Machine Learning, dan Kader Digital Desa Nyanglan).

---

## :lock: License

© 2026 **AGRI-MOTION — PPKO BEM FMIPA Universitas Udayana**. Seluruh Hak Cipta Dilindungi (*All Rights Reserved*).

Proyek ini berstatus *private package* (`publish_to: 'none'`) yang dikembangkan untuk keperluan implementasi program PPK Ormawa BEM FMIPA Universitas Udayana. Hubungi tim pengembang melalui `ppkormawabemfmipaunud2026@gmail.com` untuk informasi penggunaan lebih lanjut.
