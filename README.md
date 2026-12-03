# SmartHire AI — AI-Powered Mock Interview & Candidate Assessment Platform

[![CI Pipeline](https://github.com/jaiyan-th/SmartHire-AI/actions/workflows/ci.yml/badge.svg)](https://github.com/jaiyan-th/SmartHire-AI/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![Django: 5.2+](https://img.shields.io/badge/Django-5.2%2B-092E20?logo=django)](https://djangoproject.com/)
[![React: 19](https://img.shields.io/badge/React-19-61DAFB?logo=react&logoColor=black)](https://react.dev/)
[![TypeScript: 5.8](https://img.shields.io/badge/TypeScript-5.8-3178C6?logo=typescript&logoColor=white)](https://www.typescriptlang.org/)

---

## 1. Project Overview

**SmartHire AI** is a full-stack, AI-powered interview preparation and candidate assessment platform built with a **React 19 + TypeScript + Vite** Single Page Application frontend and a **Django 5.2+ / Django REST Framework** backend.

### Core Capabilities

- **Multi-Discipline Mock Interview Studio**: Conducts Technical, HR, Behavioral (STAR method), and Quantitative Aptitude interviews with both **Web Speech API** voice transcription (WPM & filler-word detection) and an integrated **code editor** mode.
- **Client-Side Computer Vision Telemetry**: Real-time webcam analysis (`LiveVisionTracker`) measuring eye-contact stability, attention, engagement, and behavioral expression locally in the browser without streaming raw video to external servers, with graceful camera-optional fallback.
- **ATS Resume Analyzer**: Ingests `PDF`, `DOCX`, and `TXT` resumes with magic-byte validation, extracts categorized skills (`languages`, `frameworks`, `databases`, `tools`, `concepts`), computes job-description alignment scores, and identifies skill gaps.
- **Deterministic 4-Pillar Scoring Engine**:
  $$\text{Overall Score} = (C \times 0.30) + (K \times 0.25) + (T \times 0.30) + (P \times 0.15)$$
  Evaluates **Communication ($C$, 30%)**, **Confidence ($K$, 25%)**, **Technical Relevance ($T$, 30%)**, and **Professionalism ($P$, 15%)** with rating bands (`Excellent`, `Good`, `Average`, `Needs Improvement`, `Poor`) and per-question critique.
- **AI Mentor Assistant & Growth Roadmap**: Context-aware `MentorChatbot` (text and voice input) backed by `/api/core/assistant/chat`, plus a personalized skill-gap roadmap with interactive milestone tracking.
- **Recruiter Portal**: Privacy-isolated candidate roster (only recruiter-assigned or candidate-shared sessions), side-by-side candidate comparison, CSV export, persistent review statuses, and custom interview template builder.
- **Admin Governance Terminal**: Platform metrics overview, RBAC user management, live `AuditLog` stream, AI usage/token tracking (`AIUsageRecord`), and runtime `PlatformConfig` controls (LLM backend, temperature, token budget, maintenance mode).
- **Tamper-Resistant PDF Dossiers**: ReportLab-generated PDF evaluation dossiers (`/api/reports/download-pdf`) stamped with an HMAC-SHA256 verification digest and public verification endpoint (`/api/reports/verify/<uuid>`).

---

## 2. Technology Stack

### Frontend (`frontend/`)
- **Core**: React 19, TypeScript 5.8, Vite 6.3, React Router DOM 7
- **Styling & UI**: Tailwind CSS 3.4 (CSS-variable light/dark themes, `#C9F45B` accent, `Space Grotesk` / `Inter` / `JetBrains Mono`), Radix UI (`Dialog`, `Tooltip`), Lucide React
- **3D & Motion**: Three.js (`HeroIntelligenceSphere`, `StudioAIOrb`), Framer Motion 12, GSAP 3.13, Lenis smooth scroll
- **Data Visualization**: Recharts 2.15
- **Browser APIs**: Web Speech API, MediaDevices/WebRTC, Canvas / `FaceDetector` computer vision (`src/lib/visionBehavior.ts`)

### Backend (`backend/`)
- **Framework**: Python 3.12+, Django 5.2+, Django REST Framework, `drf-spectacular` (OpenAPI 3 / Swagger UI at `/api/docs/`)
- **Authentication & Security**: SimpleJWT (access/refresh rotation & token blacklisting), RBAC (`candidate`, `recruiter`, `admin`), optional Google & GitHub OAuth2, scoped rate throttling, security & request-correlation middleware
- **Database & Cache**: PostgreSQL (`psycopg2-binary`, `dj-database-url`, Neon PostgreSQL pooled/unpooled support), Redis + Celery (with eager in-process fallback for local dev)
- **AI Gateway (`backend/integrations/ai/provider.py`)**: Multi-provider LLM service with Pydantic schema validation and prompt-injection sanitization:
  - **Groq** (`llama-3.3-70b-versatile`, `llama-3.1-8b-instant`, `openai/gpt-oss-120b`, etc. with model discovery)
  - **Google Gemini** (`gemini-2.0-flash`)
  - **OpenAI** (`gpt-4o-mini` or custom `OPENAI_BASE_URL`)
  - **Local Ollama** (`OLLAMA_BASE_URL`)
  - **Deterministic Local Fallback** (works with zero external API keys)
- **Document & PDF Processing**: `PyPDF2`, `python-docx`, `ReportLab`

### DevOps & Deployment
- **CI/CD**: GitHub Actions (`.github/workflows/ci.yml`) running Django tests against PostgreSQL 16 and frontend `test` / `typecheck` / `build` on Node 22
- **Cloud**: Render Blueprint (`render.yaml` + `build.sh`) serving both the Gunicorn API and built React SPA via WhiteNoise
- **Containers**: `docker-compose.yml` (PostgreSQL 16, Redis 7, Gunicorn backend, Nginx frontend)

---

## 3. Repository Structure

```text
SmartHire-AI/
├── .github/workflows/ci.yml        # GitHub Actions CI (backend tests + frontend build/typecheck)
├── backend/
│   ├── apps/
│   │   ├── accounts/               # Custom User model, RBAC, SimpleJWT, OAuth2, password/email tokens
│   │   ├── analytics/              # Multi-session insights, skill-gap analysis & milestones
│   │   ├── core/                   # Health probes, AuditLog, PlatformConfig, MentorChat, Admin Terminal
│   │   ├── evaluations/            # Deterministic 4-pillar scoring engine & Evaluation model
│   │   ├── interviews/             # Session lifecycle, question bank, speech analysis, recruiter views
│   │   ├── reports/                # ReportLab PDF dossier generator & HMAC verification
│   │   └── resumes/                # PDF/DOCX/TXT magic-byte validation, Celery tasks, ATS parser
│   ├── config/                     # Django settings, root URLs (+ SPA fallback), WSGI/ASGI, Celery
│   ├── integrations/ai/            # Multi-provider AI gateway (Groq, Gemini, OpenAI, Ollama, fallback)
│   ├── tests/                      # Unit, integration, RBAC, and hardening test suites
│   └── manage.py
├── frontend/
│   ├── src/
│   │   ├── components/             # AppShell, MentorChatbot, Primitives, Three.js 3D visuals
│   │   ├── context/                # AuthContext, ThemeContext, ToastContext
│   │   ├── lib/                    # Typed API client (api.ts), visionBehavior.ts + tests, types.ts
│   │   ├── motion/                 # Framer Motion transition presets
│   │   ├── pages/                  # 11 lazy-loaded pages (Landing, Auth, Dashboard, Setup, Studio,
│   │   │                           # Insights, Resume, Growth, Dossier, Recruiter, Admin)
│   │   ├── App.tsx                 # Routes, ProtectedRoute RBAC guards, legacy .html redirects
│   │   └── main.tsx
│   ├── index.html
│   ├── package.json
│   ├── tailwind.config.js
│   └── vite.config.ts
├── docs/                           # Architecture, API spec, database schema, security & privacy docs
├── scripts/e2e_browser_test.py     # Headless Chrome E2E verification script
├── build.sh                        # Render production build script (frontend build + collectstatic)
├── docker-compose.yml              # Multi-container orchestration (Postgres, Redis, Backend, Nginx)
├── Dockerfile.backend
├── Dockerfile.frontend
├── render.yaml                     # Render deployment blueprint
└── requirements.txt
```

---

## 4. Quick Start Guide (Local Development)

### Prerequisites
- **Python 3.12+**
- **Node.js 22+** (or 20+) and `npm`
- **PostgreSQL** (local instance or [Neon](https://neon.tech/) `DATABASE_URL`)

### 1. Clone & Configure Environment
```bash
git clone https://github.com/jaiyan-th/SmartHire-AI.git
cd SmartHire-AI
cp .env.example .env
```
Update `.env` with your PostgreSQL connection (`DATABASE_URL` or `POSTGRES_*`) and optional AI provider keys (e.g., `GROQ_API_KEY`). Without external AI keys, the backend automatically uses its deterministic local fallback.

### 2. Setup Backend (Django API)
```bash
python -m venv venv
# Windows:
.\venv\Scripts\activate
# Linux / macOS:
source venv/bin/activate

pip install -r requirements.txt
python backend/manage.py migrate
python backend/manage.py seed_data --demo
python backend/manage.py runserver 127.0.0.1:8000
```
- Backend API: `http://127.0.0.1:8000/`
- Swagger UI: `http://127.0.0.1:8000/api/docs/`
- Health Check: `http://127.0.0.1:8000/health`

> **Note:** Running `seed_data` without `--demo` initializes only `PlatformConfig` for a clean production database. Pass `--demo` to create demo accounts and sample interview/resume records.

### 3. Setup Frontend (React + Vite)
In a separate terminal:
```bash
cd frontend
npm install
npm run dev
```
Visit `http://localhost:5500/` in your browser.

> **Proxy Note:** `frontend/vite.config.ts` proxies `/api` to `VITE_BACKEND_URL` (defaulting to `http://127.0.0.1:8001`). If your Django server runs on port `8000`, start Vite with `VITE_BACKEND_URL=http://127.0.0.1:8000 npm run dev` (or on Windows PowerShell: `$env:VITE_BACKEND_URL="http://127.0.0.1:8000"; npm run dev`), or serve the built `frontend/dist` directly from Django on `http://127.0.0.1:8000/`.

---

## 5. Demo Accounts (when seeded with `--demo`)

| Role | Email | Password | Access Privileges |
|---|---|---|---|
| **Candidate** | `candidate@demo.com` | `Demo@1234` | Dashboard, Resume ATS, Mock Interview Studio, Growth Roadmap, Insights, PDF Dossier |
| **Recruiter** | `recruiter@demo.com` | `Demo@1234` | Candidate Roster, Dossier Review, Candidate Comparison, CSV Export, Template Builder |
| **Administrator** | `admin@demo.com` | `Demo@1234` | System Overview, User RBAC Management, Audit Logs, AI Model Settings |

---

## 6. Key API Endpoints

| Prefix | Module | Highlights |
|---|---|---|
| `/api/auth/` | `accounts` | `register`, `login`, `logout`, `refresh`, `me`, `change-password`, `forgot-password`, `reset-password`, `verify-email`, `providers`, `oauth/<provider>/start\|callback`, `bootstrap-admin`, `export-data` |
| `/api/resume/` | `resumes` | `analyze`, `history`, `<uuid:pk>` |
| `/api/interview/` | `interviews` | `start`, `answer`, `transcribe`, `finish`, `history`, `<uuid:pk>`, `<uuid:pk>/cancel`, `<uuid:pk>/telemetry`, `<uuid:pk>/share` |
| `/api/evaluations/` | `evaluations` | `latest` |
| `/api/analytics/` | `analytics` | `insights`, `skill-gap`, `skill-gap/milestone` |
| `/api/reports/` | `reports` | `download-pdf`, `verify/<uuid:pk>` |
| `/api/recruiter/` | `interviews` | `candidates`, `candidates/<uuid:pk>/review`, `assign`, `compare`, `export-csv`, `templates`, `templates/<uuid:pk>` |
| `/api/core/` | `core` | `health/live`, `health/ready`, `assistant/chat`, `notifications` |
| `/api/admin-terminal/` | `core` | `overview`, `users`, `users/<uuid:pk>`, `logs`, `settings` |

Full OpenAPI documentation is available at `/api/docs/` and `/api/schema/` when the backend is running.

---

## 7. Running Tests & Checks

### Backend Tests
```bash
python backend/manage.py test tests --verbosity=2
```
Covers authentication & JWT rotation, RBAC & IDOR protection, deterministic 4-pillar scoring & rating bands, interview lifecycle & PDF dossiers, resume magic-byte validation, and production hardening.

### Frontend Checks
```bash
cd frontend
npm test
npm run typecheck
npm run build
```

---

## 8. Production Deployment

### Option A: Docker Compose
```bash
docker-compose up --build -d
```
Starts PostgreSQL (`5432`), Redis (`6379`), Gunicorn Django API (`8000`), and Nginx serving the built React SPA (`5500`) with `/api/` proxied to the backend.

### Option B: Render (`render.yaml`)
1. Connect the repository to Render using `render.yaml`.
2. Set `DATABASE_URL` (e.g. Neon PostgreSQL) and `GROQ_API_KEY` (optional).
3. `build.sh` builds `frontend/dist`, installs Python dependencies, and runs `collectstatic`; Render runs `migrate`, `seed_data`, and starts Gunicorn serving both the API and React SPA.

---

## 9. License & Acknowledgments

Developed as part of the **Infosys Springboard Capstone Project (AI & Talent Intelligence track)**. Released under the [MIT License](LICENSE).
