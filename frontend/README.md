# Frontend (Flutter)

## Setup

1. If not already initialized:

```bash
flutter create .
```

2. Install dependencies:

```bash
flutter pub get
```

3. Run app:

```bash
flutter run
```

## API URL

The base URL is set in `lib/services/api_service.dart`:

- Android emulator: `http://10.0.2.2:8000`
- iOS simulator: `http://localhost:8000`
- Physical device: `http://<your-lan-ip>:8000`
