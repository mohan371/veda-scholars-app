# Internal Architecture Breakdown

## 1. Frontend Architecture (Flutter)

The Flutter application is structured by **Features**, keeping related code together.

### Directory Structure
- `lib/core`: Global utilities, configuration, and services.
  - `config/app_config.dart`: Centralized env config.
  - `services/api_client.dart`: Singleton HTTP client with interceptors/retry.
  - `services/socket_service.dart`: Singleton WebSocket manager.
- `lib/features`: Distinct modules (Auth, Dashboard, Support, etc.).
  - `feature_name/presentation`: Screens, Widgets, Providers.
  - `feature_name/data`: Repositories, Models.
- `lib/shared`: Reusable widgets and UI constants.

### Key Components
- **ApiClient:** Handles all HTTP requests, error parsing, and token injection.
- **SocketService:** Manages WebSocket connection, ensuring stability and auto-reconnect.
- **AppProvider:** Global state management (Auth state, Theme).

## 2. Backend Architecture (Node.js)

The backend follows a standard MVC (Model-View-Controller) pattern, adapted for an API-first approach (no Views).

### Directory Structure
- `src/config`: DB connection (`db.js`).
- `src/controllers`: Request handlers (logic).
- `src/middleware`: Request processing (Auth, Validation, Error).
- `src/models`: Mongoose schemas.
- `src/routes`: API endpoint definitions.
- `src/services`: detached logic (e.g., `socketService.js`).

### Key Components
- **server.js:** Entry point, HTTP server creation, Socket.IO binding.
- **app.js:** Express app configuration, middleware setup, route mounting.
- **tenantMiddleware.js:** Resolves tenant context for requests.
- **socketService.js:** Handles backend-side socket events and room management.
