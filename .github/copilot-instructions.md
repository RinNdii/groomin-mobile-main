# Groomin Mobile - AI Coding Agent Guide

## Project Overview
**Groomin** is a Flutter pet grooming mobile app (Android/iOS) built with Material Design 3. It's a service marketplace where users browse grooming services, book appointments, and manage profiles. The backend is a CodeIgniter 4 REST API with flexible JSON response formats.

## Architecture

### Three-Tier Pattern: ApiClient → Repositories → Screens
- **ApiClient** ([services/api_client.dart](services/api_client.dart)): Low-level HTTP wrapper with token management, flexible JSON parsing, debug logging, and CodeIgniter 4 error handling.
- **Repositories** ([repositories/](repositories/)): Data layer abstraction (Auth, Services, Booking, User, Cart). Each handles API calls, JSON extraction from variable response structures, and type conversions.
- **Screens/Pages**: UI layer using StatefulWidget patterns. Receive repositories via constructor, pass down to widgets.

### Dependency Injection via Constructor
Repositories initialized in `_GroominAppState.initState()` → passed to routes via MaterialApp routes and `onGenerateRoute`. Example: `HomePage(services: services, users: users, auth: auth)`

### JSON Response Flexibility
APIs return inconsistent JSON structures. Repositories use fallback chains:
```dart
final raw = res['data'] ?? res['service'] ?? res['layanan'] ?? res;
// Handles API returning: {data: {...}}, {service: {...}}, {layanan: {...}}, or flat object
```
Models (`User`, `Service`, `Booking`) parse flexible field names: `username|name|nama`, `price|harga`, `date_time|waktu`, etc.

## Key Files & Patterns

| Layer | Key Files | Pattern |
|-------|-----------|---------|
| HTTP/API | `services/api_client.dart` | Singleton-like usage; manages Bearer token via SharedPreferences; `_headers()` adds auth; flexible `_decode()` handles Lists/Maps/errors |
| Data Access | `repositories/*.dart` | Stateless; take ApiClient; return typed models; use fallback chain for JSON extraction |
| Models | `models/{user,service,booking}.dart` | `fromJson()` with fallbacks for field names; `toJson()` for serialization |
| Routes | `main.dart` L66+ | `onGenerateRoute` passes repositories + cast arguments (e.g., `serviceId as int`) |
| Screens | `screens/{home,login,services_list}_page.dart` | Stateful; receive repos in constructor; call repo methods in `initState()`/`build()`; pass to children |

## Development Workflows

### Running the App
```bash
# Load dependencies
flutter pub get

# Run on emulator/device
flutter run

# Hot reload in running app
r  # (in terminal)

# Build release
flutter build apk   # Android
flutter build ios   # iOS
```

### Configuration
- **API Base URL**: Set via `AppConfig.apiBaseUrl` (detects platform: Android uses `10.0.2.2:8080`, iOS/Web use `localhost:8080`)
- Override with env: `flutter run --dart-define=API_BASE_URL=https://api.example.com`

### Testing
- **Unit tests**: Place in `test/`; run with `flutter test`
- No state management framework (GetX/Provider); tests should mock `ApiClient` and repositories

## Critical Patterns & Conventions

### Auth Flow
1. Login/Register → `AuthRepository.login()` / `.register()` → saves token via `ApiClient.saveToken()`
2. Subsequent requests → `ApiClient._headers()` adds `Authorization: Bearer {token}`
3. Logout → `AuthRepository.logout()` → `ApiClient.clearToken()`
4. Token loaded on app start: `api.loadToken()` in `initState()`

### Navigation with Arguments
- Named routes: `Navigator.pushReplacementNamed(context, '/home')`
- Routes with args (serviceId, dates): via `onGenerateRoute`:
  ```dart
  if (settings.name == '/service_detail') {
    final id = settings.arguments as int;  // Type cast required
    return MaterialPageRoute(builder: (_) => ServiceDetailPage(serviceId: id, ...));
  }
  ```

### Async Data Loading
- Screens call repo methods in `initState()` + `setState()` for UI updates OR use `FutureBuilder`
- Error handling: catch `ApiException` (contains `statusCode` + `message`)
- No streaming/reactive patterns; explicit setState patterns

### Localization Hints
- Comments in Indonesian (e.g., `// Tambahkan import`) suggest future i18n
- Field names in models accept Indonesian variants (`alamat`, `jenis_kelamin`, `nama`, `no_hp`)

## When Adding Features

### New API Endpoint?
1. Add method to relevant Repository (or create new one)
2. Use existing ApiClient methods (`get()`, `post()`, `postForm()`, `put()`)
3. Implement JSON fallback chain for response extraction
4. Create/update model with flexible `fromJson()`

### New Screen/Page?
1. Create in `screens/` as StatefulWidget
2. Inject required Repositories via constructor
3. Call repo methods in `initState()` wrapped in try/catch
4. Use `setState()` or `FutureBuilder` to update UI
5. Register route in `main.dart` routes map or `onGenerateRoute`

### Modify API Response Parsing?
- Always add fallback keys in repositories (see `listServices()` pattern)
- Update model `fromJson()` to handle new field name variants
- Test with debug logs enabled in `ApiClient._decode()`

## Common Gotchas
- **Token not persisting?** Check `SharedPreferences` key: `'auth_token'`
- **API returning list directly?** Repositories check `res is List` before treating as Map
- **Field name mismatches?** Models support multiple field name variants (e.g., `username|name|nama`)
- **Routing with arguments?** Use `as Type` cast in `onGenerateRoute`; pass via Settings
- **API base URL on Android?** Use `10.0.2.2` not `localhost` for emulator
