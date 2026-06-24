# Open Notebook - Huong Dan Chay Nhanh

Open Notebook la ung dung research assistant tu host, gom:

- Frontend Next.js: `http://localhost:8502`
- Backend FastAPI: `http://localhost:5055`
- Database SurrealDB: `http://localhost:8000`
- Worker xu ly nen: source, embedding, podcast, transformation

## Chay Bang Docker Compose

1. Tao file cau hinh:

```bash
cp .env.example .env
```

2. Sua cac bien quan trong trong `.env` hoac `docker-compose.yml`:

```bash
OPEN_NOTEBOOK_ENCRYPTION_KEY=doi-thanh-chuoi-bi-mat-cua-ban

# Nen bat neu deploy ra mang public
OPEN_NOTEBOOK_PASSWORD=mat-khau-manh-cua-ban

# Neu dung reverse proxy/domain rieng
# API_URL=https://notebook.example.com
# CORS_ORIGINS=https://notebook.example.com
```

3. Chay app:

```bash
docker compose up -d
```

4. Mo trinh duyet:

```text
http://localhost:8502
```

5. Cau hinh model trong UI:

```text
Settings -> API Keys -> Add Credential -> Test Connection -> Discover Models -> Register Models
Settings -> Models -> Auto-Assign Defaults
```

## Chay Tu Source De Dev

Can co:

- Python 3.11 hoac 3.12
- uv
- Node.js 22+
- Docker de chay SurrealDB

Chay database:

```bash
docker compose up -d surrealdb
```

Chay API:

```bash
uv run --env-file .env run_api.py
```

Chay worker o terminal khac:

```bash
uv run --env-file .env surreal-commands-worker --import-modules commands
```

Chay frontend o terminal khac:

```bash
cd frontend
npm ci
npm run dev
```

Frontend dev mac dinh:

```text
http://localhost:3000
```

## Lenh Huu Ich

```bash
# Xem log Docker
docker compose logs -f open_notebook

# Dung app
docker compose down

# Chay test backend neu da cai dev deps
uv run pytest

# Chay test frontend
cd frontend && npm test
```

API docs: `http://localhost:5055/docs`

## Bien Moi Truong Can Nho

```bash
# Bat buoc neu muon luu API key trong database
OPEN_NOTEBOOK_ENCRYPTION_KEY=your-secret

# Tuy chon, bat de bao ve instance
OPEN_NOTEBOOK_PASSWORD=your-password

# Database
SURREAL_URL=ws://surrealdb:8000/rpc
SURREAL_USER=root
SURREAL_PASSWORD=root
SURREAL_NAMESPACE=open_notebook
SURREAL_DATABASE=open_notebook

# Neu public/reverse proxy
API_URL=https://your-domain.com
CORS_ORIGINS=https://your-domain.com

# Embedding/chunking
OPEN_NOTEBOOK_CHUNK_SIZE=1500
OPEN_NOTEBOOK_CHUNK_OVERLAP=150
OPEN_NOTEBOOK_EMBEDDING_BATCH_SIZE=50
```

Luu y: `API_URL` khong them `/api` o cuoi. He thong tu them duong dan `/api`.

## Troubleshooting Nhanh

- Khong vao duoc UI: kiem tra `docker compose ps` va log `open_notebook`.
- UI bao khong ket noi API: kiem tra `API_URL`, `INTERNAL_API_URL`, reverse proxy, va port `5055`.
- Khong luu duoc API key: dat `OPEN_NOTEBOOK_ENCRYPTION_KEY`, restart app.
- Vector search/Ask khong chay: cau hinh default embedding model trong Settings.
- Source xu ly mai khong xong: dam bao worker `surreal-commands-worker` dang chay.
