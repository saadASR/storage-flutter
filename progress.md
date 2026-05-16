# Stock Manager Project Progress

## Overview
A full-stack inventory management system with Django backend and Flutter mobile app.

---

## ✅ Django Backend (Web) - C:\Users\Saad\Documents\storage

### API Endpoints Added
- `POST /api/auth/login/` - Login with username/password (returns token + user)
- `POST /api/auth/logout/` - Logout
- `GET /api/auth/user/` - Get current user

### Permission Fixes Made
- Changed `IsAuthenticated` → `IsAuthenticatedOrReadOnly` for products/categories/employees
- Allows read access without authentication, write access requires auth

### Database Models
- Product (with stock management)
- Category
- Employee  
- ProductHistory (stock movement logs)
- Custom User (with is_manager, is_admin flags)

### Web Features
- Bootstrap 5 dark/light theme
- Responsive sidebar
- Dashboard with stats
- CRUD for products, categories, employees
- Stock movement tracking
- User management (admin only)

---

## ✅ Flutter Mobile App - C:\Users\Saad\StudioProjects\Storage

### Dependencies Added
```yaml
dependencies:
  flutter_riverpod: ^2.5.1
  go_router: ^14.0.0
  dio: ^5.4.0
  flutter_secure_storage: ^9.0.0
  intl: ^0.19.0
```

### Theme Applied (White & Red from Web App)
- Primary/Accent: #e94560 (red)
- Success: #22c55e
- Warning: #f59e0b  
- Error: #ef4444
- Dark/Light mode support

### Screens Created
1. **Login** - Authentication with token storage
2. **Home** - Dashboard with stats (products, employees, categories)
3. **Products List** - Filter/search, CRUD (managers only)
4. **Product Detail** - Info + stock history
5. **Product Form** - Create/Edit products
6. **Categories List** - CRUD categories
7. **Employees List** - Filter/search, CRUD (managers only)
8. **Employee Detail** - Employee info
9. **Employee Form** - Create/Edit employees
10. **Stock Movement** - Add/remove stock
11. **Profile** - User info + logout

### Providers (Riverpod)
- authProvider - Authentication state
- productsProvider - Product list
- categoriesProvider - Category list
- employeesProvider - Employee list

### Bug Fixes Applied
1. ✅ Fixed API login response parsing (Map vs dynamic)
2. ✅ Fixed product list response parsing  
3. ✅ Fixed all model fromJson methods (handle dynamic data)
4. ✅ Fixed type '_Map<String, dynamic>' is not a subtype errors
5. ✅ Fixed dropzone dropdown issues with Category objects (using index-based)
6. ✅ Fixed floatingActionButton Hero tag conflicts
7. ✅ Applied red theme from web app

### API Configuration
```dart
static const String baseUrl = 'http://192.168.11.101:8000/api';
```

---

## 🔗 Connection

**Django Server (PC):**
```bash
python manage.py runserver 0.0.0.0:8000
```

**Mobile App:**
- Uses token-based authentication
- Connects to `http://192.168.11.101:8000/api`
- Token stored in flutter_secure_storage

---

## 📱 Build Commands

**Mobile:**
```bash
# Build debug APK
flutter build apk --debug

# Run on device
flutter run
```

**Web:**
```bash
python manage.py runserver 0.0.0.0:8000
```

---

## 🐛 Known Issues Fixed

1. "Non autorisé, veuillez vous reconnecter" → Added IsAuthenticatedOrReadOnly permissions
2. Type errors → Fixed all model parsing to handle dynamic data  
3. Dropdown errors → Changed to index-based dropdown for categories
4. Hero errors → Added unique heroTag to all FABs
5. Price/salary type errors → Added proper type conversion

---

## 📄 Files Modified

### Django Backend
- `products/api_urls.py` - Added auth endpoints
- `accounts/api_views.py` - Created API login/logout views
- `products/api_views.py` - Fixed permissions
- `employees/api_views.py` - Fixed permissions
- `stock_manager/settings.py` - REST framework config

### Flutter Mobile
- `pubspec.yaml` - Dependencies
- `lib/core/theme/app_theme.dart` - Red theme
- `lib/core/constants/app_constants.dart` - API URL + colors
- `lib/models/*.dart` - Fixed fromJson methods
- `lib/providers/*.dart` - Fixed list parsing
- `lib/screens/*/*.dart` - Multiple bug fixes

---

*Last Updated: April 26, 2026*