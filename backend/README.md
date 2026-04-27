# دليل المحامين — Backend API

Laravel 11 REST API with MySQL and Laravel Sanctum for authentication.

## Requirements

- PHP 8.2+
- Composer
- MySQL 8.0+

## Setup

```bash
# 1. Install dependencies
composer install

# 2. Copy environment file
cp .env.example .env

# 3. Generate application key
php artisan key:generate

# 4. Configure your database in .env
# DB_HOST, DB_PORT, DB_DATABASE, DB_USERNAME, DB_PASSWORD

# 5. Run migrations
php artisan migrate

# 6. Seed the database (creates admin user + sample data)
php artisan db:seed

# 7. Start the development server
php artisan serve
```

## Default Admin Credentials

| Field    | Value                      |
|----------|----------------------------|
| Email    | admin@dilalmohamin.com     |
| Password | Admin@12345                |

> You can override these via `ADMIN_EMAIL` and `ADMIN_PASSWORD` in `.env`.

## Sample Lawyer Credentials

| Field    | Value                  |
|----------|------------------------|
| Email    | lawyer@example.com     |
| Password | Password@123           |

## API Endpoints

### Authentication

| Method | URL                   | Description         | Auth required |
|--------|-----------------------|---------------------|---------------|
| POST   | /api/auth/register    | Register new account | No           |
| POST   | /api/auth/login       | Login               | No            |
| POST   | /api/auth/logout      | Logout              | Yes           |
| GET    | /api/me               | Get current user    | Yes           |

### Profile

| Method | URL              | Description          | Auth required |
|--------|------------------|----------------------|---------------|
| GET    | /api/profile/me  | Get own profile      | Yes           |
| PUT    | /api/profile/me  | Update profile       | Yes           |

### Service Requests

| Method | URL                          | Description                 | Auth required |
|--------|------------------------------|-----------------------------|---------------|
| GET    | /api/requests                | List requests (paginated)   | Yes           |
| POST   | /api/requests                | Create new request          | Yes           |
| GET    | /api/requests/my             | My created requests         | Yes           |
| GET    | /api/requests/jobs           | My accepted jobs            | Yes           |
| GET    | /api/requests/{id}           | Get request details         | Yes           |
| PUT    | /api/requests/{id}           | Update request (creator)    | Yes           |
| POST   | /api/requests/{id}/accept    | Accept a request            | Yes           |
| POST   | /api/requests/{id}/complete  | Mark as completed           | Yes           |
| POST   | /api/requests/{id}/cancel    | Cancel a request            | Yes           |

### Query Parameters for GET /api/requests

| Parameter | Description           |
|-----------|-----------------------|
| city      | Filter by city        |
| specialty | Filter by specialty   |
| status    | Filter by status      |
| q         | Search title/desc     |
| page      | Page number           |

### Request Status Flow

```
open → in_progress → completed
open → canceled
in_progress → canceled (by creator)
```

## cURL Examples

### Register
```bash
curl -X POST http://localhost:8000/api/auth/register \
  -H "Content-Type: application/json" \
  -H "Accept: application/json" \
  -d '{"name":"محمد علي","email":"m@example.com","password":"Password@123","password_confirmation":"Password@123"}'
```

### Login
```bash
curl -X POST http://localhost:8000/api/auth/login \
  -H "Content-Type: application/json" \
  -H "Accept: application/json" \
  -d '{"email":"m@example.com","password":"Password@123"}'
```

### Create Request
```bash
curl -X POST http://localhost:8000/api/requests \
  -H "Content-Type: application/json" \
  -H "Accept: application/json" \
  -H "Authorization: Bearer YOUR_TOKEN" \
  -d '{"title":"حضور جلسة","description":"أحتاج محامٍ لحضور جلسة","city":"القاهرة","specialty":"تجاري","fee":500}'
```

### Accept a Request
```bash
curl -X POST http://localhost:8000/api/requests/1/accept \
  -H "Accept: application/json" \
  -H "Authorization: Bearer YOUR_TOKEN"
```

## Response Envelope

All responses follow this structure:

```json
{
  "success": true,
  "data": { ... },
  "message": "..."
}
```

Error responses:

```json
{
  "success": false,
  "message": "...",
  "errors": { ... }
}
```
