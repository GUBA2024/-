# دليل المحامين

منصة متخصصة للمحامين لتبادل الخدمات القانونية — نشر طلبات وقبول مهام بين المحامين.

## Repository Structure

```
/
├── backend/     Laravel 11 REST API
├── mobile/      Flutter mobile app (Material 3, RTL)
└── README.md    This file
```

## Quick Start

### Prerequisites

- PHP 8.2+ & Composer
- MySQL 8.0+
- Flutter SDK ≥ 3.16.0

---

### 1. Backend (Laravel API)

```bash
cd backend

# Install dependencies
composer install

# Setup environment
cp .env.example .env
php artisan key:generate

# Configure DB in .env
# DB_HOST=127.0.0.1
# DB_DATABASE=dilal_mohamin
# DB_USERNAME=your_user
# DB_PASSWORD=your_password

# Create database (MySQL)
mysql -u root -p -e "CREATE DATABASE dilal_mohamin CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;"

# Run migrations + seed
php artisan migrate --seed

# Start server
php artisan serve
# API available at http://localhost:8000/api
```

**Default Admin:** `admin@dilalmohamin.com` / `Admin@12345`  
**Sample Lawyer:** `lawyer@example.com` / `Password@123`

---

### 2. Mobile App (Flutter)

```bash
cd mobile

# Get packages
flutter pub get

# Run on Android emulator (API 21+)
flutter run
```

> The app connects to `http://10.0.2.2:8000/api` by default (Android emulator → localhost).  
> To change the server URL, edit `mobile/lib/core/api/api_client.dart`.

---

## API Endpoints (summary)

| Method | Endpoint                           | Description              |
|--------|------------------------------------|--------------------------|
| POST   | /api/auth/register                 | Register                 |
| POST   | /api/auth/login                    | Login                    |
| POST   | /api/auth/logout                   | Logout                   |
| GET    | /api/me                            | Current user             |
| GET    | /api/profile/me                    | Get profile              |
| PUT    | /api/profile/me                    | Update profile           |
| GET    | /api/requests                      | List requests            |
| POST   | /api/requests                      | Create request           |
| GET    | /api/requests/my                   | My requests              |
| GET    | /api/requests/jobs                 | My accepted jobs         |
| GET    | /api/requests/{id}                 | Request details          |
| PUT    | /api/requests/{id}                 | Update request           |
| POST   | /api/requests/{id}/accept          | Accept request           |
| POST   | /api/requests/{id}/complete        | Complete request         |
| POST   | /api/requests/{id}/cancel          | Cancel request           |

---

## Tech Stack

### Backend
- **Laravel 11** (PHP 8.2+)
- **MySQL** 8.0+
- **Laravel Sanctum** (token auth)

### Mobile
- **Flutter** (Dart 3.2+)
- **Riverpod** (state management)
- **Dio** (HTTP)
- **go_router** (navigation)
- **Material 3 + RTL Arabic + Cairo font**

---

## Database Schema

```
users              id, name, email(unique), password, role(lawyer|admin)
lawyer_profiles    id, user_id, city, bio, years_experience, phone, whatsapp, show_contact_after_accept
service_requests   id, created_by, title, description, city, specialty, scheduled_at, fee,
                   status(open|in_progress|completed|canceled), accepted_by, accepted_at
personal_access_tokens  (Sanctum)
```

---

See `backend/README.md` and `mobile/README.md` for detailed setup instructions.
