# PlotTool

Monorepo starter for temperature plotting from XML input:
- `backend/` Python FastAPI service that parses XML and serves normalized JSON.
- `frontend/` Flutter app that loads temperature points and renders charts.

## Architecture

1. XML data is uploaded from the Flutter app to the backend.
2. Backend parses readings and returns normalized JSON.
3. Flutter draws a line chart from returned points.

## Backend quick start

```bash
cd backend
python -m venv .venv
.venv\Scripts\activate
pip install -r requirements.txt
uvicorn app.main:app --reload --port 8000
```

Open API docs at `http://127.0.0.1:8000/docs`.

## Frontend quick start

If you have not initialized a Flutter app in `frontend/`, run:

```bash
cd frontend
flutter create .
```

Then run:

```bash
flutter pub get
flutter run
```

Default API base URL in Flutter is `http://10.0.2.2:8000` for Android emulator.
Update it in `lib/services/api_service.dart` for iOS simulator/device if needed.

## Sample XML format

```xml
<temperature_data>
  <reading timestamp="2026-04-08T08:00:00Z" value="20.4" sensor="A1" />
  <reading timestamp="2026-04-08T09:00:00Z" value="21.1" sensor="A1" />
</temperature_data>
```

The backend also accepts common alternatives such as `<temperature>`, `temp_c`, and `temperature_c`.
