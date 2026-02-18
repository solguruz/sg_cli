# Models

> Data models used across the Max Architecture.

## 📂 File Structure

```
core/
├── models/
│   ├── user_model.dart              # User data
│   ├── filter_model.dart            # Abstract filter base (Equatable)
│   ├── wrapped_model.dart           # Wrapped<T> for optional value passing
│   ├── animated_tab_item_model.dart # Tab bar item data
│   ├── pagination_data_model.dart   # PaginationData<T> with offset loading
│   ├── password_validation_model.dart
│   ├── response/                    # API response parsing
│   │   ├── base_response_model.dart
│   │   ├── raw_response_model.dart
│   │   ├── normal_response_model.dart
│   │   └── pagination_response_model.dart
│   └── view_states/                 # BLoC state models
│       ├── view_state.dart
│       ├── data_state.dart
│       ├── data_state_with_filter.dart
│       ├── list_state.dart
│       └── list_state_with_filter.dart
└── fake_models/
    └── fake_user_model.dart         # Example Reactive model for development
```

## 📝 UserModel

The boilerplate `UserModel` — a typical mutable model:

```dart
class UserModel {
  String? id;
  String? firstName;
  String? lastName;
  String? email;
  String? status;
  String? token;
  String? googleId;
  String? appleId;
  String? name;

  UserModel({
    this.id,
    this.firstName,
    this.lastName,
    this.email,
    this.status,
    this.token,
    this.googleId,
    this.appleId,
    this.name,
  });

  UserModel.fromJson(Map<String, dynamic> json) {
    final userJson = json['user'];
    id = userJson['id'];
    firstName = userJson['first_name'];
    lastName = userJson['last_name'];
    email = userJson['email'];
    status = userJson['status'];
    token = userJson['token'];
    googleId = userJson['google_id'];
    appleId = userJson['apple_id'];
    name = userJson['name'];
  }

  Map<String, dynamic> toJson() {
    return {
      'user': {
        'id': id,
        'first_name': firstName,
        'last_name': lastName,
        'email': email,
        'status': status,
        'token': token,
        'google_id': googleId,
        'apple_id': appleId,
        'name': name,
      },
    };
  }

  UserModel copyWith({
    String? id,
    String? firstName,
    String? lastName,
    String? email,
    String? status,
    String? token,
    String? googleId,
    String? appleId,
    String? name,
  }) {
    return UserModel(
      id: id ?? this.id,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      email: email ?? this.email,
      status: status ?? this.status,
      token: token ?? this.token,
      googleId: googleId ?? this.googleId,
      appleId: appleId ?? this.appleId,
      name: name ?? this.name,
    );
  }

  bool get isSocialLogin => appleId != null || googleId != null;
}
```

### Creating a New Model

```dart
// core/models/product_model.dart
class ProductModel {
  String? id;
  String? name;
  double? price;
  String? imageUrl;

  ProductModel({
    this.id,
    this.name,
    this.price,
    this.imageUrl,
  });

  ProductModel.fromJson(Map<String, dynamic> json) {
    id = json['id']?.toString();
    name = json['name'];
    price = (json['price'] ?? 0).toDouble();
    imageUrl = json['image_url'];
  }
}
```

## 🎁 Wrapped

A lightweight wrapper for passing optional values (useful for distinguishing "not provided" from "provided as null"):

```dart
class Wrapped<T> {
  T? value;

  Wrapped.value(this.value);
}
```

## 🔍 FilterModel

An abstract base for building filter models. Extend this to create screen-specific filters:

```dart
abstract class FilterModel extends Equatable {
  const FilterModel();

  FilterModel clear();
  bool get hasFilters;
  int get filterCount;
  Map<String, dynamic> toJson();
}

// Example: custom filter for a product list
class ProductFilter extends FilterModel {
  String? category;
  double? minPrice;
  double? maxPrice;

  ProductFilter({this.category, this.minPrice, this.maxPrice});

  @override
  ProductFilter clear() => ProductFilter();

  @override
  bool get hasFilters => category != null || minPrice != null || maxPrice != null;

  @override
  int get filterCount => [category, minPrice, maxPrice].where((e) => e != null).length;

  @override
  Map<String, dynamic> toJson() => {
    if (category != null) 'category': category,
    if (minPrice != null) 'min_price': minPrice,
    if (maxPrice != null) 'max_price': maxPrice,
  };

  @override
  List<Object?> get props => [category, minPrice, maxPrice];
}
```

## 📊 PaginationData

Tracks pagination state with offset-based loading:

```dart
class PaginationData<T> {
  int? limit;
  int? offset;
  int? total;
  String? search;
  DateTime? date;
  List<T>? list;

  PaginationData({this.limit, this.offset, this.total, this.search, this.list, this.date});

  PaginationData.initial({this.limit = 10, this.search, this.date}) {
    offset = 0 - limit!;
    total = 0;
  }

  bool get canLoadMore {
    if (limit == null || offset == null || total == null) return false;
    return (offset ?? 0) + (limit ?? 0) < (total ?? 0);
  }

  void clearData() => list = null;
}
```

## ⚛️ Making Models Reactive

Models can participate in **cross-BLoC synchronization** using the `Reactive` mixin. When a model is updated in one BLoC, all other BLoCs and widgets holding the same model (matched by `id`) get updated automatically.

The boilerplate includes a ready-made example at `core/fake_models/fake_user_model.dart`:

### Step 1: Add `Reactive` mixin to your model

```dart
// core/fake_models/fake_user_model.dart
class FakeUserModel with Reactive {
  @override
  final String? id;
  String? name;
  String? email;
  String? internalId;

  FakeUserModel({
    this.id,
    this.name,
    this.email,
    this.internalId,
  });

  @override
  void reactiveCopy(FakeUserModel source) {
    name = source.name;
    email = source.email;
  }

  FakeUserModel copyWith({String? id, String? name, String? email, String? internalId}) {
    return FakeUserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      internalId: internalId ?? this.internalId,
    );
  }
}
```

**Key points:**
- `id` is declared as `@override final String? id` — the `Reactive` mixin uses this to match instances across BLoCs
- `reactiveCopy()` copies **mutable** fields from the source (don't copy `id`)
- Other fields like `name`, `email` stay mutable (`String?`, not `final`)

### Step 2: Notify all instances after mutation

```dart
// In any BLoC or handler
user.name = 'Updated Name';
user.notifyEveryWhere();
// All other BLoCs and Reactor widgets holding the same user (by id) update automatically
```

### Step 3: Listen in UI with `Reactor` widget

```dart
Reactor<FakeUserModel>(
  model: user,
  builder: (context) {
    return Text(user.name ?? '');
  },
)
```

> For full details, see [Reactor](reactor.md).

## 🧪 Fake Model Strategy

**Fake models** are placeholder models you use while the backend API is still being developed. They let you build your entire UI, BLoC, and screen layer without waiting for the API — and without breaking anything when the real API arrives.

### Why Use Fake Models?

In real projects, the backend and frontend are often built in parallel. Instead of blocking UI work until APIs are ready, you:

1. **Create a fake model** with the expected fields (based on API spec or best guess)
2. **Build everything** — screens, BLoCs, repositories — using the fake model
3. **Replace with the real model** once the API is implemented
4. **Delete the fake model** when it's no longer referenced anywhere

This approach gives you:

| Benefit | Why It Matters |
|---------|---------------|
| **No UI blocking** | Frontend developers can build screens while backend is WIP |
| **Clarity** | Fake models live in `core/fake_models/` — everyone knows what's real vs temporary |
| **No surprises** | The real model will have the same fields — just add `fromJson`/`toJson` |
| **No accidental shipping** | Fake models are obviously fake — you won't ship hardcoded data by accident |
| **Minimal migration** | When the API is ready, swap the model class and add serialization — no major UI rewrites |

### Workflow

```
Step 1: API not ready yet
─────────────────────────
core/fake_models/
└── fake_product_model.dart   ← Build UI with this

Step 2: API is ready
────────────────────
core/models/
└── product_model.dart        ← Create real model with fromJson/toJson

Step 3: Migration done
──────────────────────
core/fake_models/
└── (deleted)                 ← Delete fake_product_model.dart — no longer needed
```

> **Rule:** Once a fake model has been fully replaced by its real counterpart and **no code references it anymore**, delete it from `fake_models/`. Don't let dead fake models accumulate in the project.

## 📦 Response Models

See [Networking](networking.md) for detailed docs on:
- `RawResponseModel` — Raw API response
- `NormalResponseModel<T>` — Single object response
- `PaginationResponseModel<T>` — Paginated list response

## 📊 ViewState Models

See [State Management](state-management.md) for detailed docs on:
- `ViewState` — Base state class
- `DataState` — Single data with process state
- `ListState` — List data with pagination
- `DataStateWithFilter` / `ListStateWithFilter` — Filtered variants

## 🏗️ Model Design Best Practices

> **💡 Why hand-craft models in the age of AI and code-gen?**
>
> Yes — setting up proper object-oriented models with custom `fromJson`/`toJson` takes more effort upfront than just using raw `Map<String, dynamic>` or auto-generated code. In modern times with AI assistants and packages like `json_serializable` or `freezed`, it might feel like unnecessary burden.
>
> But here's the truth: **this upfront investment becomes the master key for your entire project.** When your model parses a `"1"` into a `bool` and a `"2024-01-15"` into a `DateTime` right at the boundary, every widget, every BLoC, every test downstream works with clean, typed data. You eliminate an entire class of bugs — no more `if (status == "1")` scattered across 30 widgets. No more `DateTime.parse()` calls in your UI. No more crashes when the backend changes `"active"` to `"1"`.
>
> **The ROI is massive:**
> - 🐛 **Fewer bugs** — type errors caught at compile time, not runtime
> - ⚡ **Faster development** — IDE autocomplete works on `DateTime`, not on `String`
> - 🔄 **Easier backend changes** — update one `fromJson`, not 50 widgets
> - 🧪 **Simpler testing** — test the parser once, trust it everywhere
> - 🤖 **AI-friendly** — AI assistants write better code when models are strongly typed
>
> Think of it like building a house: the foundation takes time, but every floor you add afterward is faster and more stable because of it.

### Keep Models Modular (Single Responsibility)

Each model should represent **one entity** from the backend. Avoid creating monolithic models that combine data from multiple endpoints or domains.

```dart
// ❌ BAD — one model doing too much
class UserWithOrdersAndSettingsModel {
  String? userId;
  String? userName;
  List<Map<String, dynamic>>? orders;
  String? theme;
  String? language;
  bool? notificationsEnabled;
}

// ✅ GOOD — separate, modular models
class UserModel { ... }           // core/models/user_model.dart
class OrderModel { ... }          // core/models/order_model.dart
class UserSettingsModel { ... }   // core/models/user_settings_model.dart
```

**Why?** Modular models are easier to test, reuse across screens, and update when only one API changes. They also map cleanly to backend endpoints.

### One Entity = One Model (Even With Inconsistent Backends)

A common real-world scenario: the backend returns **different JSON shapes** for the same entity across different endpoints. For example, a `Product` might come back differently from the listing API, the detail API, and the search API:

```
GET /products         → { "id": 1, "title": "Phone", "price": "999.00" }
GET /products/1       → { "product": { "product_id": 1, "name": "Phone", "cost": 999, "description": "..." } }
GET /search?q=phone   → { "results": [{ "item_id": "1", "label": "Phone", "amount": "999" }] }
```

**Do NOT create three separate models** (`ProductListModel`, `ProductDetailModel`, `SearchProductModel`). This fragments your codebase — your UI ends up with `if model is ProductListModel` checks, and updating a field requires touching three files.

Instead, keep **one single `ProductModel`** and write multiple named `fromJson` constructors to absorb the differences:

```dart
// ❌ BAD — 3 models for the same entity
class ProductListModel { ... }
class ProductDetailModel { ... }
class SearchResultProductModel { ... }

// ✅ GOOD — one model, multiple parsers
class ProductModel {
  String? id;
  String? name;
  double? price;
  String? description;

  ProductModel({this.id, this.name, this.price, this.description});

  // Listing API: flat object
  ProductModel.fromListJson(Map<String, dynamic> json) {
    id = json['id']?.toString();
    name = json['title'];
    price = double.tryParse(json['price']?.toString() ?? '');
  }

  // Detail API: nested under 'product'
  ProductModel.fromDetailJson(Map<String, dynamic> json) {
    final p = json['product'];
    id = p['product_id']?.toString();
    name = p['name'];
    price = (p['cost'] ?? 0).toDouble();
    description = p['description'];
  }

  // Search API: different field names
  ProductModel.fromSearchJson(Map<String, dynamic> json) {
    id = json['item_id']?.toString();
    name = json['label'];
    price = double.tryParse(json['amount']?.toString() ?? '');
  }
}
```

**The entire rest of your app** (widgets, BLoCs, tests, Reactor) works with a single `ProductModel`. The complexity of backend inconsistency is **isolated to the model's constructors** and never leaks into your UI or business logic.

> **Rule:** If it's the same *thing* in your domain, it should be the same model — no matter how many different ways the backend sends it. Push backend weirdness down into named constructors. Your app code should never know or care which API shape the data originally came from.

### Stay Consistent With Backend

Try to **mirror the backend's data structure** in your models. If the backend nests data under a key, parse from that key. If the backend returns flat JSON, keep your model flat.

```dart
// Backend returns: { "user": { "first_name": "..." } }
UserModel.fromJson(Map<String, dynamic> json) {
  final userJson = json['user'];
  firstName = userJson['first_name'];
}
```

If the backend can't provide a consistent structure (different shapes per endpoint), write **custom `fromJson`/`toJson`** methods to normalize the data on your side (as shown above with named constructors like `fromListJson`, `fromDetailJson`, etc.).

### Use Object-Oriented Types, Not Raw Strings

Backend APIs often return data as loose strings, integers, or inconsistent formats. **Don't mirror those primitives in your model** — parse them into proper Dart types in `fromJson`:

| Backend Sends | Don't Store As | Store As |
|---------------|---------------|----------|
| `"1"` or `1` or `true` | `String?` / `int?` | `bool?` |
| `"2024-01-15"` or `1705276800` | `String?` / `int?` | `DateTime?` |
| `"09:30"` | `String?` | `TimeOfDay?` |
| `"active"` / `"inactive"` | `String?` | `enum` (e.g. `UserStatus`) |
| `"100.50"` or `100` | `String?` / `int?` | `double?` |
| `"male"` / `"female"` / `"other"` | `String?` | `enum` (e.g. `Gender`) |

```dart
// ❌ BAD — raw backend types leak into your model
class EventModel {
  String? isActive;      // Backend sends "1" or "0"
  String? startDate;     // Backend sends "2024-01-15"
  String? startTime;     // Backend sends "09:30"
  String? status;        // Backend sends "pending" / "confirmed"
}

// ✅ GOOD — object-oriented, parsed in fromJson
class EventModel {
  bool? isActive;
  DateTime? startDate;
  TimeOfDay? startTime;
  EventStatus? status;

  EventModel.fromJson(Map<String, dynamic> json) {
    isActive = _parseBool(json['is_active']);
    startDate = DateTime.tryParse(json['start_date'] ?? '');
    startTime = _parseTime(json['start_time']);
    status = EventStatus.tryFromString(json['status']);
  }
}

// Helper parsers — keep in a shared utility
bool? _parseBool(dynamic value) {
  if (value == null) return null;
  if (value is bool) return value;
  if (value is int) return value == 1;
  if (value is String) return value == '1' || value.toLowerCase() == 'true';
  return null;
}

TimeOfDay? _parseTime(dynamic value) {
  if (value == null || value is! String) return null;
  final parts = value.split(':');
  if (parts.length < 2) return null;
  return TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1]));
}
```

**Why?** Your UI, BLoC, and business logic should never need to parse strings. Parse once in `fromJson`, use typed values everywhere else. This also catches backend inconsistencies early — if the API suddenly sends `"yes"` instead of `"1"`, only your parser needs updating, not 20 widgets.

### Custom `toJson` for Dynamic Backends

When the backend expects a different format than what you store, write `toJson` that converts back:

```dart
Map<String, dynamic> toJson() => {
  'is_active': isActive == true ? '1' : '0',    // Backend wants string "1"/"0"
  'start_date': startDate?.toIso8601String(),
  'start_time': startTime != null
      ? '${startTime!.hour.toString().padLeft(2, '0')}:${startTime!.minute.toString().padLeft(2, '0')}'
      : null,
  'status': status?.name,
};
```

## ✅ Model Rules

1. **Use mutable fields** — Max architecture uses mutable models (`String? name;` not `final String name;`) to support the Reactor pattern
2. **Handle null values** — API might return `null`, use nullable types (`String?`)
3. **Use `fromJson` named constructor** for deserialization (not `factory`)
4. **Add `toJson()`** for serialization when needed
5. **Add `copyWith()`** for creating modified copies
6. **Add `Reactive` mixin** if the model needs cross-BLoC synchronization
7. **Use fake models** while APIs are in development — migrate and delete when ready
8. **Keep models modular** — one entity per model, don't combine unrelated data
9. **Mirror backend structure** — keep field mapping consistent; if backend is inconsistent, normalize with custom `fromJson`
10. **Use object-oriented types** — parse raw strings/ints from backend into `bool`, `DateTime`, `TimeOfDay`, `enum` in `fromJson`
11. **Never leak raw backend types into UI** — parsing belongs in the model, not in widgets or BLoCs
12. **One entity = one model** — even if the backend sends different response shapes per endpoint, keep a single model with multiple named `fromJson` constructors

## 📚 Related Docs

- [Reactor](reactor.md) — Cross-BLoC synchronization with Reactive models
- [State Management](state-management.md) — ViewState models
- [Networking](networking.md) — Response models
- [Repositories](repositories.md) — Using models in repositories
