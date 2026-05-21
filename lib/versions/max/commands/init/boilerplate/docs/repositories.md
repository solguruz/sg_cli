# Repositories

> How to organize API calls using the Repository pattern.

## 🏗️ What is a Repository?

A repository is a class that **wraps API calls** and returns typed response objects. It sits between your BLoC and the `ApiClient`:

```
BLoC (via StateHandler) → Repository → ApiClient → Server
```

**Why?**
- BLoCs don't need to know about HTTP, URLs, or JSON parsing
- Repositories handle all data transformation
- Clean separation of concerns

## 📂 File Location

```
core/repositories/
├── auth_repository.dart
└── miscellaneous_repository.dart
```

## 📝 AuthRepository Example

Based on the actual [`auth_repository.dart`](../lib/core/repositories/auth_repository.dart):

```dart
class AuthRepository {
  AuthRepository._();

  static Future<NormalResponse<void>> signUpWithEmail({
    required String? email,
    required String? password,
  }) async {
    final payload = {
      "email": email,
      "password": password,
    };
    final apiData = await ApiClient.instance.post(ApiLinks.signUp, body: payload);
    return apiData.getNormalResponse();
  }

  static Future<NormalResponse<UserModel>> loginWithEmail({
    required String email,
    required String password,
  }) async {
    final payload = {
      "email": email,
      "password": password,
      "device_id": getDeviceId(),
      "device_os": Platform.operatingSystem,
      "os_version": await getOSVersion(),
    };
    final apiData = await ApiClient.instance.post(ApiLinks.login, body: payload);
    return apiData.getNormalResponse<UserModel>(
      dataParser: (data) => UserModel.fromJson(data['data']),
    );
  }

  static Future<NormalResponse<void>> logOut() async {
    final apiData = await ApiClient.instance.get(ApiLinks.logout);
    return apiData.getNormalResponse();
  }
}
```

## 📝 Creating a New Repository

### Step 1: Create the file

```dart
// core/repositories/product_repository.dart

class ProductRepository {
  ProductRepository._();

  // Single object response
  static Future<NormalResponse<ProductModel>> getProduct(String id) async {
    final apiData = await ApiClient.instance.get('${ApiLinks.products}/$id');
    return apiData.getNormalResponse<ProductModel>(
      dataParser: (data) => ProductModel.fromJson(data['data']),
    );
  }

  // Paginated list response
  static Future<PaginationResponse<ProductModel>> getProducts(PaginationData paginationData) async {
    final apiData = await ApiClient.instance.get(
      ApiLinks.products,
      queryParameters: paginationData.toJson(),
    );
    return apiData.getPaginationResponse<ProductModel>(
      dataParser: (data) => (data['data'] as List).map((e) => ProductModel.fromJson(e)).toList(),
    );
  }

  // Action without data (just success/error)
  static Future<NormalResponse<void>> createProduct(Map<String, dynamic> data) async {
    final apiData = await ApiClient.instance.post(ApiLinks.products, body: data);
    return apiData.getNormalResponse();
  }

  // Action with typed response
  static Future<NormalResponse<ProductModel>> updateProduct(String id, Map<String, dynamic> data) async {
    final apiData = await ApiClient.instance.put('${ApiLinks.products}/$id', body: data);
    return apiData.getNormalResponse<ProductModel>(
      dataParser: (data) => ProductModel.fromJson(data['data']),
    );
  }

  // Delete
  static Future<NormalResponse<void>> deleteProduct(String id) async {
    final apiData = await ApiClient.instance.delete('${ApiLinks.products}/$id');
    return apiData.getNormalResponse();
  }
}
```

### Step 2: Add URL to ApiLinks

```dart
static final products = '$baseUrl/products';
```

### Step 3: Use in BLoC via StateHandler

```dart
class ProductsBloc extends BaseBloc<ProductsEvent, ProductsState> {
  ProductsBloc() : super(ProductsState()) {
    // Paginated list
    late final _listHandler = PaginatedListHandler<ProductsState, ProductModel>(
      emit: emit,
      getState: () => state,
      apiCall: (paginationData) => ProductRepository.getProducts(paginationData),
    );

    // Single data fetch
    late final _detailHandler = StateHandler<ProductsState, ProductModel>(
      emit: emit,
      getState: () => state,
      apiCall: () => ProductRepository.getProduct(productId),
    );
  }
}
```

## ⚠️ CRITICAL: No Safety Checks in `dataParser`

> **This is the #1 mistake new developers make.** Read this carefully.

Your `dataParser` callback must **never** contain null checks, try-catch, or any "safety" logic. Just parse and let exceptions fly if something is wrong.

```dart
// ❌ WRONG — Null-safety operators, fallbacks, try-catch — ALL wrong
dataParser: (data) => UserModel.fromJson(data?['data'] ?? {}),
dataParser: (data) => data['data'] != null ? UserModel.fromJson(data['data']) : UserModel.empty(),
dataParser: (data) {
  try {
    return UserModel.fromJson(data['data']);
  } catch (e) {
    return UserModel.empty();
  }
}

// ✅ CORRECT — Direct access, no safety, let it crash if something is wrong
dataParser: (data) => UserModel.fromJson(data['data']),
```

**Why let exceptions happen?**

The `getNormalResponse()` and `getPaginationResponse()` methods **already handle all error scenarios** before your parser even runs:
- API returned an error → `hasError` is `true`, `dataParser` is **never called**
- Response body is null → handled before parsing
- If your parser still crashes → the response is returned as a **failed call** with the error

When you add `?`, `?? {}`, `try-catch`, or null checks, you're **hiding real bugs**:
- `data?['data'] ?? {}` → silently creates an empty model with garbage data instead of telling you the API response changed
- `try-catch` with fallback → you'll ship a "working" app that shows wrong data to users

**If it crashes, it means either:**
1. Your `fromJson` is wrong → **fix the model**
2. The API response structure changed → **fix the API contract**

Both should crash loudly during development. The pipeline catches the exception and returns it as a failed response — which the `StateHandler` shows as an error state in the UI. That's the correct behavior.

## ✅ Repository Rules

1. **Private constructor** — Use `RepositoryName._()` with `static` methods
2. **Return response objects** — Always return `NormalResponse<T>` or `PaginationResponse<T>`, never unwrapped data
3. **No business logic** — Just data fetching and parsing
4. **No error handling** — `RawResponse` handles errors internally; `StateHandlers` catch them
5. **No safety checks in parsers** — Let exceptions propagate; the pipeline handles them
6. **One repository per domain** — `AuthRepository`, `ProductRepository`, `OrderRepository`

## 📚 Related Docs

- [Networking](networking.md) — ApiClient, RawResponse, and response models
- [State Handlers](state-handlers.md) — Connecting repositories to BLoCs
- [Models](models.md) �� Data models returned by repositories
