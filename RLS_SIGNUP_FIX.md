# 🔒 ROW LEVEL SECURITY - SIGNUP FIX

## 🐛 THE ERROR

```
PostgrestException(message: new row violates row-level security policy for table "users", code: 42501)
```

**Status Code:** 401 Unauthorized

---

## 🔍 ROOT CAUSE

When you sign up:
1. ✅ Supabase Auth creates the authentication user
2. ❌ App tries to INSERT profile into `users` table
3. ❌ **RLS BLOCKS THE INSERT** - No INSERT policy exists!

**The Problem:**
We have RLS policies for:
- ✅ SELECT (view own data)
- ✅ UPDATE (update own data)
- ❌ **MISSING: INSERT (create profile during signup)**

---

## ✅ THE FIX

### **Run This SQL Command:**

Go to Supabase SQL Editor and run:

```sql
-- Allow users to insert their own profile during signup
CREATE POLICY "Users can insert own profile during signup" ON users
  FOR INSERT WITH CHECK (auth.uid() = id);
```

That's it! One line fixes everything! 🎉

---

## 🚀 STEP-BY-STEP

### **1. Open Supabase Dashboard**
Go to: https://supabase.com/dashboard

### **2. Go to SQL Editor**
Click "SQL Editor" in the left sidebar

### **3. Create New Query**
Click "New query"

### **4. Paste the Fix:**
```sql
CREATE POLICY "Users can insert own profile during signup" ON users
  FOR INSERT WITH CHECK (auth.uid() = id);
```

### **5. Click RUN**
You should see: `Success. No rows returned`

### **6. Try Signing Up Again!**
Go back to your app and register - it will work now! ✅

---

## 🎯 HOW IT WORKS

### **The Policy:**
```sql
CREATE POLICY "Users can insert own profile during signup" ON users
  FOR INSERT WITH CHECK (auth.uid() = id);
```

**Breakdown:**
- `FOR INSERT` - Applies to INSERT operations
- `WITH CHECK (auth.uid() = id)` - Only allow if user ID matches auth user ID
- This ensures users can only create their OWN profile
- Prevents users from creating profiles for others

### **Security:**
- ✅ User can create their own profile
- ❌ User CANNOT create profiles for others
- ❌ Anonymous users CANNOT create profiles
- ✅ Only authenticated users can insert

---

## 📊 COMPLETE RLS POLICIES FOR USERS TABLE

After the fix, you'll have:

### **1. SELECT Policies:**
```sql
-- Users can view their own data
CREATE POLICY "Users can view own data" ON users
  FOR SELECT USING (auth.uid() = id);

-- Admins can view all users
CREATE POLICY "Admins can view all users" ON users
  FOR SELECT USING (
    EXISTS (
      SELECT 1 FROM users WHERE id = auth.uid() AND role = 'admin'
    )
  );
```

### **2. INSERT Policy:** ⭐ NEW
```sql
-- Users can insert their own profile during signup
CREATE POLICY "Users can insert own profile during signup" ON users
  FOR INSERT WITH CHECK (auth.uid() = id);
```

### **3. UPDATE Policy:**
```sql
-- Users can update their own data
CREATE POLICY "Users can update own data" ON users
  FOR UPDATE USING (auth.uid() = id);
```

---

## 🧪 TEST THE FIX

### **Test 1: Sign Up New User**
1. Run your app
2. Go to Sign Up
3. Fill in:
   - Email: test@example.com
   - Password: Test123!
   - Name: Test User
   - Phone: +233 24 123 4567
   - Role: User
4. Click "Sign Up"
5. ✅ Should succeed!

### **Test 2: Verify in Supabase**
1. Go to Authentication → Users
2. ✅ See new user
3. Go to Table Editor → users
4. ✅ See user profile with all data

### **Test 3: Login**
1. Go to Login screen
2. Enter credentials
3. Click "Sign In"
4. ✅ Should login and route to dashboard

---

## 🔒 SECURITY VERIFICATION

### **What Users CAN Do:**
- ✅ Create their own profile during signup
- ✅ View their own profile
- ✅ Update their own profile

### **What Users CANNOT Do:**
- ❌ Create profiles for other users
- ❌ View other users' data (unless admin)
- ❌ Update other users' profiles

### **What Admins CAN Do:**
- ✅ View all users
- ✅ (Can add more admin policies later if needed)

---

## 📝 UPDATED SCHEMA

The `schema.sql` file has been updated with this fix.

**Location:** `C:\flutter_projects\myfirst_app\supabase\schema.sql`

**Lines 405-407:**
```sql
-- Users can insert their own profile during signup
CREATE POLICY "Users can insert own profile during signup" ON users
  FOR INSERT WITH CHECK (auth.uid() = id);
```

For future deployments, this policy will be included automatically.

---

## 🎓 UNDERSTANDING RLS

### **What is Row Level Security?**
RLS controls which rows in a table users can access based on policies.

### **Why RLS is Important:**
- 🔒 Prevents unauthorized data access
- 🔒 Users can't see other users' data
- 🔒 Enforced at database level (not just app level)
- 🔒 Production-grade security

### **Our RLS Strategy:**
1. **Enable RLS** on all tables
2. **Deny all** by default
3. **Explicitly allow** specific operations
4. **Users own their data** (can view/edit own records)
5. **Admins have elevated access**

---

## ⚠️ COMMON MISTAKES

### **Mistake 1: Forgetting INSERT Policy**
```sql
❌ Only SELECT and UPDATE policies
Result: Users can't sign up!
```

### **Mistake 2: Too Permissive Policy**
```sql
❌ FOR INSERT WITH CHECK (true);
Result: Anyone can create any profile!
```

### **Mistake 3: No RLS at All**
```sql
❌ Not enabling RLS
Result: All data is public!
```

---

## ✅ VERIFICATION CHECKLIST

After applying the fix:

- [ ] SQL command executed successfully
- [ ] No error messages in Supabase
- [ ] Can sign up new users in app
- [ ] User appears in Authentication → Users
- [ ] Profile appears in Table Editor → users
- [ ] Can login with new account
- [ ] Routes to correct dashboard
- [ ] No console errors in app

---

## 🎉 SUCCESS CRITERIA

**✅ Signup works when:**
1. User fills signup form
2. Clicks "Sign Up"
3. Loading indicator shows
4. Success message appears
5. Redirected to login
6. User exists in Supabase

**✅ Security works when:**
1. Users can only create their own profile
2. Users can only see their own data
3. Admins can see all users
4. No unauthorized access possible

---

## 📞 TROUBLESHOOTING

### **If signup still fails:**

**1. Check policy was created:**
```sql
SELECT policyname, tablename 
FROM pg_policies 
WHERE tablename = 'users';
```
Should show 4 policies including the INSERT policy.

**2. Verify RLS is enabled:**
```sql
SELECT tablename, rowsecurity 
FROM pg_tables 
WHERE tablename = 'users';
```
Should show `rowsecurity = true`

**3. Test policy directly:**
```sql
-- This should succeed
INSERT INTO users (id, email, full_name, role, phone_number)
VALUES (auth.uid(), 'test@example.com', 'Test User', 'user', '+233241234567');
```

---

## 🎊 FINAL RESULT

**After applying this fix:**
- ✅ Users can sign up
- ✅ Profiles are created
- ✅ Security is maintained
- ✅ Your app is fully functional
- ✅ Production-ready!

---

**🚀 GO RUN THE SQL COMMAND AND TRY SIGNING UP AGAIN!**
