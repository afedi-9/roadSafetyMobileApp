# Supabase Backend Setup for Drive Smart Ghana

## 🚀 Complete Backend Implementation

This folder contains the complete Supabase backend configuration for the Drive Smart Ghana mobile app.

---

## 📋 Setup Instructions

### Step 1: Create Supabase Project

1. Go to [https://supabase.com](https://supabase.com)
2. Click "Start your project"
3. Sign up/Login
4. Click "New Project"
5. Fill in details:
   - **Name:** Drive Smart Ghana
   - **Database Password:** (save this securely!)
   - **Region:** Choose closest to Ghana (EU-West recommended)
6. Click "Create new project"
7. Wait 2-3 minutes for project creation

### Step 2: Run Database Schema

1. In Supabase Dashboard, go to **SQL Editor**
2. Click "New Query"
3. Copy entire content from `schema.sql`
4. Paste into SQL Editor
5. Click "Run" button
6. Wait for success message ✅

### Step 3: Get API Keys

1. Go to **Project Settings** (gear icon)
2. Click **API** tab
3. Copy these values:
   - **Project URL**: `https://xxxxx.supabase.co`
   - **anon public key**: `eyJ...` (long string)

### Step 4: Configure Flutter App

1. Create `.env` file in project root:
   ```env
   SUPABASE_URL=https://your-project.supabase.co
   SUPABASE_ANON_KEY=your-anon-key-here
   ```

2. Add to `pubspec.yaml`:
   ```yaml
   dependencies:
     supabase_flutter: ^2.0.0
     flutter_dotenv: ^5.1.0
   ```

3. Run:
   ```bash
   flutter pub get
   ```

### Step 5: Enable Storage

1. In Supabase Dashboard, go to **Storage**
2. Create buckets:
   - `avatars` (public)
   - `hazard-photos` (public)
3. Set bucket policies to allow public access

### Step 6: Configure Authentication

1. Go to **Authentication** → **Providers**
2. Enable **Email** provider
3. Configure email templates (optional)
4. Enable **Google** provider (optional):
   - Get OAuth credentials from Google Cloud Console
   - Add to Supabase

---

## 🗄️ Database Structure

### Tables

| Table | Purpose | Records |
|-------|---------|---------|
| `users` | User accounts & profiles | All users |
| `trips` | Trip tracking data | Driver trips |
| `hazards` | Road hazard reports | Community reports |
| `emergency_contacts` | User emergency contacts | Per user |
| `emergency_alerts` | SOS alerts | Active emergencies |
| `notifications` | User notifications | System messages |
| `safety_tips` | Safety education | Tips library |
| `system_statistics` | Analytics | Daily stats |

### Key Features

✅ **PostGIS** - Geographic location queries
✅ **Row Level Security** - Secure data access
✅ **Real-time** - Live updates
✅ **Triggers** - Auto-update stats
✅ **Functions** - Complex queries
✅ **Views** - Analytics dashboards

---

## 🔐 Security (Row Level Security)

All tables have RLS policies:

- **Users**: Can only see/edit own data
- **Trips**: Users see only their trips
- **Hazards**: Public read, auth write
- **Emergency Contacts**: Private to user
- **Notifications**: Private to user
- **Admins**: Can access all data

---

## 📊 API Endpoints (Auto-generated)

```
GET    /rest/v1/users
GET    /rest/v1/trips?user_id=eq.{id}
GET    /rest/v1/hazards?status=eq.active
POST   /rest/v1/hazards
GET    /rest/v1/emergency_contacts?user_id=eq.{id}
POST   /rest/v1/emergency_alerts
```

---

## 🔄 Real-time Subscriptions

```dart
// Listen to new hazards
supabase
  .from('hazards')
  .stream(primaryKey: ['id'])
  .eq('status', 'active')
  .listen((data) {
    // Update UI
  });
```

---

## 📍 Geographic Queries

```sql
-- Find hazards within 5km
SELECT * FROM get_nearby_hazards(5.6037, -0.1870, 5000);
```

---

## 🎯 Testing

### Test Data

```sql
-- Create test user
INSERT INTO users (email, full_name, role)
VALUES ('test@example.com', 'Test Driver', 'driver');

-- Create test hazard
INSERT INTO hazards (type, severity, latitude, longitude, reported_by)
VALUES ('pothole', 'high', 5.6037, -0.1870, '<user_id>');
```

---

## 💰 Costs

### Free Tier (Current)
- ✅ 500MB Database
- ✅ 1GB Storage
- ✅ 2GB Bandwidth
- ✅ 50,000 Monthly Active Users

**Perfect for: 1,000-5,000 users**
**Cost: $0/month**

### Pro Tier (If Needed)
- 8GB Database
- 100GB Storage
- 250GB Bandwidth
- **Cost: $25/month**

---

## 📚 Documentation

- [Supabase Docs](https://supabase.com/docs)
- [Flutter Integration](https://supabase.com/docs/guides/getting-started/tutorials/with-flutter)
- [PostGIS](https://postgis.net/docs/)

---

## ✅ Features Covered

- [x] User Authentication
- [x] User Profiles
- [x] Trip Tracking
- [x] Hazard Reporting
- [x] Emergency Contacts
- [x] Emergency Alerts
- [x] Notifications
- [x] Safety Tips
- [x] Analytics
- [x] Real-time Updates
- [x] Geographic Queries
- [x] File Storage
- [x] Admin Features

**EVERYTHING IS INCLUDED!** 🎉
