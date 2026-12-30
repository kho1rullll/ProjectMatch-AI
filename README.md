<div align="center">

<img src="flutter-app/assets/images/splash_logo.png" alt="ProjectMatch AI Logo" width="92" height="92" />

# ProjectMatch AI

**Platform Link-and-Match Proyek & Karier Mahasiswa Berbasis AI & Analisis Portofolio GitHub**

*Menghubungkan profil kompetensi mahasiswa dengan proyek kolaboratif kampus dan peluang industri secara semantik melalui Web, Mobile, dan AI Matching Engine.*

[![CI Pipeline](https://github.com/kho1rullll/ProjectMatch-AI/actions/workflows/ci.yml/badge.svg)](https://github.com/kho1rullll/ProjectMatch-AI/actions/workflows/ci.yml)
[![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?style=flat-square&logo=flutter&logoColor=white)](https://flutter.dev/)
[![Next.js](https://img.shields.io/badge/Next.js-16-000000?style=flat-square&logo=nextdotjs&logoColor=white)](https://nextjs.org/)
[![FastAPI](https://img.shields.io/badge/FastAPI-0.115+-009688?style=flat-square&logo=fastapi&logoColor=white)](https://fastapi.tiangolo.com/)
[![Tailwind CSS](https://img.shields.io/badge/Tailwind_CSS-v4-38BDF8?style=flat-square&logo=tailwindcss&logoColor=white)](https://tailwindcss.com/)
[![Groq AI](https://img.shields.io/badge/Groq-Llama_3.1-F55036?style=flat-square)](https://groq.com/)
[![Docker](https://img.shields.io/badge/Docker-Compose-2496ED?style=flat-square&logo=docker&logoColor=white)](https://www.docker.com/)

[Tentang Sistem](#-tentang-sistem) •
[Fitur Utama](#-fitur-utama) •
[Arsitektur](#️-arsitektur-sistem) •
[Tech Stack](#-tech-stack) •
[Cara Menjalankan](#-cara-menjalankan) •
[Pengujian](#-pengujian--ci)

</div>

---

## 💡 Tentang Sistem

**ProjectMatch AI** adalah ekosistem aplikasi *multi-platform* (**Web + Mobile + REST/WebSocket API**) yang dirancang untuk menjembatani kompetensi mahasiswa—terutama yang terekam pada repositori GitHub publik—dengan kebutuhan proyek riset kampus, kolaborasi tim mahasiswa, maupun lowongan industri.

Alih-alih pencocokan kata kunci statis, ProjectMatch AI mengekstraksi bahasa pemrograman, topik proyek, dan aktivitas kontribusi mahasiswa dari **GitHub REST API**, memetakannya ke dalam **Radar Kompetensi 5 Dimensi** (*AI/ML, Frontend, Backend, Database, Architecture*), lalu menghitung skor kecocokan semantik (*Cosine Similarity* + **Groq Llama 3.1**) untuk memberikan rekomendasi proyek yang relevan secara *real-time*.

---

## ✨ Fitur Utama

### 📱 Mobile App (`flutter-app`) — Mahasiswa First
- **Royal Blue + Liquid Glass Design System:** Mendukung *Light Mode*, *Dark Mode*, dan *Ikuti Sistem* secara dinamis.
- **Motion & Micro-Interactions 60fps:**
  - *Native Splash* dengan transisi `Hero` logo dan *Skeleton Handoff* langsung ke Beranda.
  - *Onboarding* 3 slide interaktif dengan *auto-slide* dan indikator halus.
  - Transisi **Login ↔ Register 4 Fase** (*Zoom Out `easeInBack` → Card Slide Down → Swap State & Reset Scroll → Card Slide Up → Bouncy Stagger Zoom In `easeOutBack`*) dengan logo jangkar tetap diam.
- **Beranda Cerdas & Rekomendasi AI:** Kartu **Rekomendasi AI Untukmu** dengan skor kecocokan, statistik ringkas (*Cocok Tinggi, Proyek Aktif, Skor GitHub*), dan daftar *Proyek & Milestone Aktif* (mendukung status GitHub terhubung maupun belum terhubung).
- **Eksplorasi, Pencarian & Workspace:** Pencarian dengan transisi *Hero Search Bar*, filter kategori proyek, halaman detail proyek, *bookmark*, serta *Workspace* pelacakan milestone tim.
- **Sinkronisasi GitHub & Komunitas:** Pemetaan skill otomatis dari username GitHub publik, *Competency Radar Chart*, pencarian rekan tim (*Find Peers*), profil publik, dan pusat notifikasi.

### 🌐 Web Platform (`nextjs-app`) — Mahasiswa & Admin Kampus
- **Landing Page Modern:** Tema *Royal Blue + Liquid Glass* dengan *Hero iPhone Mockup* interaktif, animasi *Framer Motion*, dan elemen visual 3D (*Three.js*).
- **Dashboard Mahasiswa:**
  - **Radar Kompetensi 5 Dimensi** interaktif (*Recharts*) dengan *overlay* perbandingan kompetensi mahasiswa vs syarat proyek/lowongan.
  - **Rekomendasi Lowongan AI** lengkap dengan modal *drill-down* rincian skor kecocokan.
  - **Eksplorasi Multi-Platform** (LinkedIn, Upwork, Fiverr), manajemen *Bookmark*, dan sinkronisasi portofolio GitHub.
  - **Notifikasi Real-Time** via koneksi WebSocket (`NotificationBell`) saat ditemukan peluang dengan kecocokan ≥ 80%.
- **Panel Administrator Kampus:** Agregasi statistik platform, manajemen akun pengguna (aktivasi/nonaktivasi & peran), serta pemicu sinkronisasi *Job Feed Ingestion*.

### ⚙️ Backend & AI Engine (`backend-api`)
- **Keamanan Standar Industri:** Hashing kata sandi menggunakan **Argon2id** dan autentikasi stateless berbasis **JWT (PyJWT)**.
- **AI Semantic Matching Engine:** Integrasi **Groq Cloud (`llama-3.1-8b-instant`)**, vektor *embedding*, dan perhitungan *Cosine Similarity* beserta *score breakdown*.
- **GitHub Portfolio Ingestion:** Penarikan metadata repositori, distribusi bahasa pemrograman, dan analisis profil teknis dari GitHub REST API.
- **Real-Time WebSocket Broadcast:** Jalur `/ws/notifications` terautentikasi JWT untuk pengiriman notifikasi instan.
- **Dokumentasi OpenAPI Interaktif:** Swagger UI tersedia otomatis di `/api/v1/docs`.

---

## 🏗️ Arsitektur Sistem

ProjectMatch AI menerapkan *Three-Tier Decoupled Architecture* yang memisahkan lapisan presentasi (*Web & Mobile*), lapisan aplikasi (*FastAPI + AI Engine*), dan lapisan data (*SQLite / PostgreSQL + pgvector*).

```mermaid
flowchart TB
    subgraph Clients["Presentation Tier (Clients)"]
        WEB["🌐 Next.js 16 Web App\nReact 19 • Tailwind v4 • Recharts\n(Port 3000)"]
        MOB["📱 Flutter Mobile App\nAndroid • iOS • Material 3\nLiquid Glass & 60fps Motion"]
    end

    subgraph API["Application Tier (Backend & AI Engine)"]
        FAST["⚡ FastAPI + Uvicorn ASGI\nREST API /api/v1 & WebSocket /ws\n(Port 8000)"]
        AUTH["🔐 Auth & Security\nArgon2id • PyJWT"]
        AI["🤖 AI Matching Engine\nGroq Llama 3.1 • Embeddings\nCosine Similarity"]
        GH["🐙 GitHub Client\nPortfolio & Repo Analyzer"]
    end

    subgraph Data["Data Tier & External Services"]
        DB[("🗄️ Database\nSQLite (Dev)\nPostgreSQL + pgvector (Prod)")]
        GROQ["☁️ Groq Cloud API"]
        GHAPI["☁️ GitHub REST API"]
    end

    WEB -- "HTTP REST / Reverse Proxy\n& WebSocket (JWT)" --> FAST
    MOB -- "HTTP REST\n& WebSocket (JWT)" --> FAST
    FAST --> AUTH
    FAST --> AI
    FAST --> GH
    FAST -- "SQLAlchemy ORM 2.0" --> DB
    AI --> GROQ
    GH --> GHAPI
```

---

## 🛠️ Tech Stack

| Lapisan | Teknologi Utama |
| :--- | :--- |
| **Mobile App** | Flutter 3, Dart, `google_fonts`, `lucide_icons_flutter`, `flutter_animate`, `skeletonizer`, `web_socket_channel`, `shared_preferences`, `flutter_native_splash` |
| **Web Frontend** | Next.js 16 (App Router + Turbopack), React 19, TypeScript 5, Tailwind CSS v4, Framer Motion, Recharts, Three.js, TanStack Query, Zustand, Zod, Prisma |
| **Backend API** | Python 3.11+, FastAPI, Uvicorn (ASGI), Pydantic v2, SQLAlchemy 2.0, Argon2id (`argon2-cffi`), PyJWT, HTTPX, WebSockets |
| **AI & Integrasi** | Groq API (`llama-3.1-8b-instant`), NumPy, Semantic Vector Embeddings & Cosine Similarity, GitHub REST API |
| **Database** | SQLite (Development), PostgreSQL 15 + `pgvector` (Production) |
| **DevOps & QA** | Docker & Docker Compose, Render (`render.yaml`), GitHub Actions CI, Vitest, Flutter Test, FastAPI TestClient |

---

## 📂 Struktur Direktori

```text
ProjectMatch AI/
├── backend-api/                  # Backend FastAPI, AI Matching Engine & WebSocket
│   ├── app/
│   │   ├── core/                 # Config, database, security (Argon2id & JWT)
│   │   ├── models/               # SQLAlchemy ORM models
│   │   ├── routers/              # auth, jobs, recommendations, profile, admin, notifications, ws
│   │   ├── schemas/              # Pydantic request/response schemas
│   │   └── services/             # groq_service, embedding_service, matching_engine, github_client
│   ├── tests/                    # Backend API test suite
│   ├── Dockerfile
│   └── requirements.txt
├── nextjs-app/                   # Aplikasi Web (Landing Page, Dashboard Mahasiswa & Admin)
│   ├── src/                      # App Router pages, components, API client, hooks
│   ├── prisma/                   # Schema & seed data
│   └── package.json
├── flutter-app/                  # Aplikasi Mobile Mahasiswa (Android / iOS)
│   ├── lib/
│   │   ├── core/                 # Theme, motion routes, API service, session state, widgets
│   │   └── features/             # splash, onboarding, auth, main, projects, search, github, community, profile, notifications
│   ├── test/                     # Widget & unit tests (Stage 1–4)
│   └── pubspec.yaml
├── .github/workflows/ci.yml      # GitHub Actions CI (Next.js + FastAPI + Flutter)
├── docker-compose.yml            # Orkestrasi container Backend & Web Frontend
├── start-all.bat / start-all.ps1 # Skrip peluncur cepat lokal (Windows)
├── test_e2e.py                   # Pengujian integrasi End-to-End Frontend ↔ Backend
├── PANDUAN_DEMO_DOSEN.md         # Panduan skenario demonstrasi sistem
└── .env.example                  # Template variabel lingkungan
```

---

## 🚀 Cara Menjalankan

### Prasyarat
- **Python 3.11+** (untuk `backend-api`)
- **Node.js 20+** & npm (untuk `nextjs-app`)
- **Flutter SDK (Stable)** (untuk `flutter-app`)
- Opsional: **Docker & Docker Compose**

### 1. Konfigurasi Environment
Salin `.env.example` menjadi `.env` (di root dan/atau `backend-api/.env`), lalu lengkapi kredensial bila menggunakan Groq AI / GitHub API token:

```bash
cp .env.example .env
```

```env
GROQ_API_KEY=your_groq_api_key
GITHUB_TOKEN=your_github_personal_access_token
```

### 2. Menjalankan Backend + Web Sekaligus

**Opsi A — Sekali Klik (Windows):**
```powershell
.\start-all.ps1
# atau klik ganda start-all.bat
```

**Opsi B — Docker Compose:**
```bash
docker compose up --build
```

Setelah aktif:
- **Web App:** `http://localhost:3000`
- **Backend API:** `http://localhost:8000`
- **Swagger API Docs:** `http://localhost:8000/api/v1/docs`

### 3. Menjalankan Secara Manual per Layanan

<details>
<summary><b>⚡ Backend FastAPI (Port 8000)</b></summary>

```bash
cd backend-api
python -m venv .venv
# Windows: .venv\Scripts\activate | Linux/macOS: source .venv/bin/activate
pip install -r requirements.txt
python -m uvicorn app.main:app --host 0.0.0.0 --port 8000 --reload
```

</details>

<details>
<summary><b>🌐 Web Frontend Next.js (Port 3000)</b></summary>

```bash
cd nextjs-app
npm install
npm run dev
```

</details>

<details>
<summary><b>📱 Mobile App Flutter (Android / iOS / Emulator)</b></summary>

```bash
cd flutter-app
flutter pub get
flutter run
```

> **Catatan:** Aplikasi mobile mendukung mode demonstrasi mandiri (*mock mode* aktif secara default pada `lib/core/config/app_config.dart`) maupun koneksi langsung ke server FastAPI lokal/produksi.

</details>

---

## 🔑 Akun Demo

| Peran | Email | Kata Sandi | Keterangan |
| :--- | :--- | :--- | :--- |
| **Mahasiswa** | `satria@student.itb.ac.id` | `password123` | Profil mahasiswa dengan sinkronisasi portofolio GitHub |
| **Admin Kampus** | `admin@projectmatch.ac.id` | `password123` | Akses penuh Panel Administrator Kampus (`/admin`) |

---

## 🧪 Pengujian & CI

Repositori ini dilengkapi pipeline **GitHub Actions** ([`.github/workflows/ci.yml`](.github/workflows/ci.yml)) yang memverifikasi seluruh komponen pada setiap *push* dan *pull request*:

```bash
# 1. Uji Mobile Flutter (Static Analysis & Widget Tests)
cd flutter-app
flutter analyze
flutter test

# 2. Uji Web Next.js (Typecheck, Lint, Vitest, Build)
cd nextjs-app
npx tsc --noEmit
npm run lint
npm test

# 3. Uji Backend FastAPI
cd backend-api
python tests/test_backend.py

# 4. Uji End-to-End Frontend <-> Backend (saat server berjalan)
python test_e2e.py
```

---

## 📚 Dokumentasi Tambahan

- 📖 [Panduan Demo & Skenario Pengujian](PANDUAN_DEMO_DOSEN.md)
- 🎨 File Desain Mobile FigCraft: `ProjectMatch-AI-Mobile.figcraft`

---

<div align="center">

Dikembangkan untuk ekosistem proyek & portofolio mahasiswa  
**D3 Teknik Informatika PSDKU Madiun — Universitas Sebelas Maret (UNS)**

</div>
