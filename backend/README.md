# Backend (FastAPI)

## Endpoints

- `GET /health`
- `GET /api/temperatures/sample`
- `POST /api/temperatures/parse` with multipart form field `file` (`.xml`)

## Run

```bash
python -m venv .venv
.venv\Scripts\activate
pip install -r requirements.txt
uvicorn app.main:app --reload --port 8000
```
