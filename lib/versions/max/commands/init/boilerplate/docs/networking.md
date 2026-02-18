# Networking

> How API calls work in Max Architecture — from client setup to response parsing.

## 🏗️ Architecture

```
Repository (your code)
    ↓ calls ApiClient.instance
RawResponse (raw parsed response)
    ↓ .getNormalResponse() or .getPaginationResponse()
NormalResponse<T> / PaginationResponse<T>
    ↓ returned to StateHandler
StateHandler emits ViewState (loading → success/error)
```

**Files involved:**
- `core/network/api/api_client.dart` — Dio wrapper with GET, POST, PUT, PATCH, DELETE, upload
- `core/network/api/api_interceptor.dart` — Adds auth token to requests
- `core/network/api/api_urls.dart` — All API endpoint URLs (`ApiLinks`)
- `core/models/response/raw_response_model.dart` — Raw response parser
- `core/models/response/normal_response_model.dart` — Single-object response
- `core/models/response/pagination_response_model.dart` — Paginated list response

## 🔌 ApiClient

The `ApiClient` is a singleton that wraps Dio. All methods return `RawResponse`:

```dart
// Access via singleton
final apiClient = ApiClient.instance;

// GET request
final apiData = await ApiClient.instance.get(ApiLinks.profile);

// POST request
final apiData = await ApiClient.instance.post(
  ApiLinks.login,
  body: {'email': email, 'password': password},
);

// PUT request
final apiData = await ApiClient.instance.put(
  ApiLinks.updateProfile,
  body: {'name': newName},
);

// PATCH request
final apiData = await ApiClient.instance.patch(
  ApiLinks.changePassword,
  body: {'current_password': oldPwd, 'new_password': newPwd},
);

// DELETE request
final apiData = await ApiClient.instance.delete(ApiLinks.deleteAccount);

// File upload (single)
final apiData = await ApiClient.instance.uploadImage(
  file: xFile,
  folder: 'avatars',
  onProgressChange: (progress) => print('$progress%'),
);

// File upload (multiple)
final apiData = await ApiClient.instance.uploadMultipleFiles(
  files: xFiles,
  folder: 'photos',
  onProgressChange: (progress) => print('$progress%'),
);
```

### How it's configured:

- **Base URL** — From `ApiLinks.baseUrl`, set per environment
- **Timeout** — 300 seconds (send, receive, connect)
- **Headers** — `Content-Type: application/json` by default
- **Interceptor** — `ApiInterceptor` automatically adds auth token
- **Cancel** — `ApiClient.instance.cancelAll()` to cancel in-flight requests
- **Reset** — `ApiClient.instance.reset()` on logout

## 🔐 ApiInterceptor

The interceptor automatically adds the auth token to every request:

```
Every request goes through:
1. onRequest → Adds "Authorization: Bearer <token>" header
2. onResponse → Passes response through
3. onError → Handles 401 (unauthorized) → logs out user
```

**How the token is stored:**
1. User logs in → token saved in `PrefManager`
2. `ApiInterceptor` reads token from `PrefManager` before each request
3. If token is expired (401 response) → app logs out automatically

## 📦 Response Models

### RawResponse

Every `ApiClient` method returns a `RawResponse`. This is the base that you convert into typed responses:

```dart
final apiData = await ApiClient.instance.get(ApiLinks.profile);

// Check raw status
apiData.isSuccess;   // bool
apiData.hasError;    // bool
apiData.message;     // String?
apiData.statusCode;  // int?
apiData.rawData;     // dynamic (raw Map)
```

### NormalResponse\<T\>

For single-object responses. Created via `rawResponse.getNormalResponse()`:

```dart
// Without data parsing (just message/status)
final apiData = await ApiClient.instance.post(ApiLinks.signUp, body: payload);
return apiData.getNormalResponse();
// Returns: NormalResponse (isSuccess, message, statusCode)

// With data parsing (typed model)
final apiData = await ApiClient.instance.post(ApiLinks.login, body: payload);
return apiData.getNormalResponse<UserModel>(
  dataParser: (data) => UserModel.fromJson(data['data']),
);
// Returns: NormalResponse<UserModel> (isSuccess, message, data, statusCode)
```

**Properties:**
- `isSuccess` — Whether the API call succeeded
- `hasError` — Inverse of `isSuccess`
- `message` — Server message or error string
- `data` — Parsed model (nullable `T?`)
- `statusCode` — HTTP status code

### PaginationResponse\<T\>

For paginated list responses. Created via `rawResponse.getPaginationResponse()`:

```dart
final apiData = await ApiClient.instance.get(
  ApiLinks.users,
  queryParameters: paginationData.toJson(),
);
return apiData.getPaginationResponse<UserModel>(
  dataParser: (data) => (data['data'] as List).map((e) => UserModel.fromJson(e)).toList(),
);
// Returns: PaginationResponse<UserModel>
```

**Properties:**
- `isSuccess` / `hasError` — Status flags
- `message` — Server message
- `paginationData` — `PaginationData<T>` containing:
  - `list` — `List<T>?` of parsed items
  - `limit` — Page size
  - `offset` — Current offset
  - `total` — Total item count
  - `canLoadMore` — Whether more pages exist

## ❌ Error Handling

> **You do NOT need `try-catch` blocks.** The `ApiClient` catches Dio errors internally
> and returns a `RawResponse` with `isSuccess = false`. `StateHandlers` then emit
> the error state automatically.

**Error mapping (handled inside `RawResponse.from()`):**

| Condition | Message |
|-----------|---------|
| No internet | `"No internet connection"` |
| Timeout | `"Request timed out"` |
| 401 Unauthorized | Auto-logout via interceptor |
| 400–499 | Server error message from response body |
| 500+ | `"Server error. Please try again later."` |
| Parse failure (dev) | `"Failed to parse"` |
| Parse failure (prod) | `"Something went wrong"` |

**Flow:**
```
ApiClient catches Dio error
    ↓ returns RawResponse(isSuccess: false, message: "...")
Repository calls .getNormalResponse() or .getPaginationResponse()
    ↓ returns NormalResponse/PaginationResponse with hasError = true
StateHandler checks hasError
    ↓ emits error ViewState automatically
ViewStateWidget shows error UI
```

## 🔗 ApiLinks

All API endpoint URLs in one place. Base URL comes from environment config:

```dart
class ApiLinks {
  ApiLinks._();

  static final baseUrl = apiBaseUrls[currentEnvironment] ?? 'http://localhost:3000';

  // Auth
  static final login = '$baseUrl/auth/login-email';
  static final signUp = '$baseUrl/auth/signup/send-email-link';
  static final logout = '$baseUrl/auth/logout';

  // Users
  static final deleteAccount = '$baseUrl/users/account';
  static final changePassword = '$baseUrl/users/change-password';
}
```

### Adding a new endpoint:

```dart
// 1. Add the URL in ApiLinks
static final products = '$baseUrl/products';

// 2. Use it in your repository
final apiData = await ApiClient.instance.get(ApiLinks.products);
```

## 📝 Adding a New API Call

### Step 1: Add URL to ApiLinks

```dart
static final orders = '$baseUrl/orders';
```

### Step 2: Create Repository Method

```dart
class OrderRepository {
  OrderRepository._();

  static Future<NormalResponse<OrderModel>> createOrder(Map<String, dynamic> data) async {
    final apiData = await ApiClient.instance.post(ApiLinks.orders, body: data);
    return apiData.getNormalResponse<OrderModel>(
      dataParser: (data) => OrderModel.fromJson(data['data']),
    );
  }

  static Future<PaginationResponse<OrderModel>> getOrders(PaginationData paginationData) async {
    final apiData = await ApiClient.instance.get(
      ApiLinks.orders,
      queryParameters: paginationData.toJson(),
    );
    return apiData.getPaginationResponse<OrderModel>(
      dataParser: (data) => (data['data'] as List).map((e) => OrderModel.fromJson(e)).toList(),
    );
  }

  static Future<NormalResponse> deleteOrder(String orderId) async {
    final apiData = await ApiClient.instance.delete('${ApiLinks.orders}/$orderId');
    return apiData.getNormalResponse();
  }
}
```

### Step 3: Use in BLoC via StateHandler

```dart
// For single data
late final _createHandler = StateHandler<OrdersState, OrderModel>(
  emit: emit,
  getState: () => state,
  apiCall: () => OrderRepository.createOrder(data),
);

// For paginated list
late final _listHandler = PaginatedListHandler<OrdersState, OrderModel>(
  emit: emit,
  getState: () => state,
  apiCall: (paginationData) => OrderRepository.getOrders(paginationData),
);
```

## ⚠️ CRITICAL: No Safety Checks in `dataParser`

> **This is the #1 mistake new developers make.**

Your `dataParser` callback must be a **dumb, direct parser**. No null checks, no try-catch, no "safety" logic. Just parse the data and let exceptions propagate naturally.

```dart
// ❌ WRONG — All of these are "safety" antipatterns
dataParser: (data) => UserModel.fromJson(data?['data'] ?? {}),
dataParser: (data) => data != null ? UserModel.fromJson(data['data']) : UserModel.empty(),
dataParser: (data) {
  try {
    return UserModel.fromJson(data['data']);
  } catch (e) {
    return UserModel.empty();
  }
}

// ✅ CORRECT — Direct access, no safety, let exceptions come
dataParser: (data) => UserModel.fromJson(data['data']),
```

**Why no safety checks?**

The `getNormalResponse()` and `getPaginationResponse()` methods already handle errors smartly:
- API returned an error → `hasError` is `true`, your `dataParser` is **never even called**
- Response body is null → handled before your parser runs
- If your parser throws → the response is returned as a **failed call**

When you write `data?['data'] ?? {}`, you're silently creating a garbage model with empty data instead of exposing a broken API contract. The exception should propagate so the repo returns a failed response, which the `StateHandler` shows as an error state in the UI. That's the correct behavior.

> 📖 Also see: [Repositories — No Safety Checks](repositories.md#%EF%B8%8F-critical-no-safety-checks-in-dataparser)

## 📚 Related Docs

- [Repositories](repositories.md) — Repository pattern
- [State Handlers](state-handlers.md) — Connecting API to BLoC
- [Environments](environments.md) — Setting base URL per environment
- [Models](models.md) — PaginationData, response models
