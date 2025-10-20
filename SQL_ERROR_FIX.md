# ✅ SQL SYNTAX ERROR - FIXED!

## 🐛 THE ERROR

**Error Message:**
```
ERROR: 42601: syntax error at or near "WHERE"
LINE 159: UNIQUE(user_id, is_primary) WHERE is_primary = true
```

---

## 🔍 WHAT WAS WRONG

### Original Code (Line 159):
```sql
CREATE TABLE emergency_contacts (
  ...
  UNIQUE(user_id, is_primary) WHERE is_primary = true  ❌ WRONG!
);
```

### The Problem:
PostgreSQL **does NOT** support `WHERE` clauses inside table-level `UNIQUE` constraints.

---

## ✅ THE FIX

### Updated Code:
```sql
CREATE TABLE emergency_contacts (
  ...
  -- No UNIQUE constraint here
);

-- Create partial unique index separately
CREATE UNIQUE INDEX idx_emergency_contacts_one_primary 
  ON emergency_contacts(user_id) 
  WHERE is_primary = true;
```

### What This Does:
- ✅ Ensures only **ONE** primary contact per user
- ✅ Allows multiple non-primary contacts
- ✅ Uses PostgreSQL's **partial unique index** feature

---

## 🚀 HOW TO USE

### Step 1: Copy Updated Schema
The `schema.sql` file has been fixed!

### Step 2: Run in Supabase SQL Editor

1. **Open Supabase Dashboard**
2. Go to **SQL Editor**
3. Click **New Query**
4. **Copy ALL contents** of `schema.sql`
5. **Paste** into SQL Editor
6. Click **RUN** (or Ctrl + Enter)

### Step 3: Verify Success
You should see:
```
Success. No rows returned
```

Then check **Table Editor** - you should see **8 tables**:
- ✅ users
- ✅ trips
- ✅ hazards
- ✅ emergency_contacts
- ✅ emergency_alerts
- ✅ notifications
- ✅ safety_tips
- ✅ system_statistics

---

## 📊 WHAT THE FIX DOES

### Example Scenario:

**✅ ALLOWED:**
```sql
-- User 123 can have ONE primary contact
INSERT INTO emergency_contacts VALUES 
  ('user-123', 'Mom', '123', 'Mother', true);

-- User 123 can have multiple non-primary contacts
INSERT INTO emergency_contacts VALUES 
  ('user-123', 'Dad', '456', 'Father', false),
  ('user-123', 'Sister', '789', 'Sibling', false);
```

**❌ PREVENTED:**
```sql
-- This will FAIL - user already has a primary contact
INSERT INTO emergency_contacts VALUES 
  ('user-123', 'Friend', '999', 'Friend', true);
  
-- ERROR: duplicate key violates unique constraint
```

---

## 🎯 VERIFICATION

After running the schema, test the constraint:

### Test 1: Create Primary Contact
```sql
INSERT INTO emergency_contacts (user_id, name, phone_number, relationship, is_primary)
VALUES 
  ('your-user-id', 'Emergency Contact 1', '+233 24 111 1111', 'Mother', true);
```
✅ Should succeed

### Test 2: Try Second Primary
```sql
INSERT INTO emergency_contacts (user_id, name, phone_number, relationship, is_primary)
VALUES 
  ('your-user-id', 'Emergency Contact 2', '+233 24 222 2222', 'Father', true);
```
❌ Should fail with: `duplicate key violates unique constraint`

### Test 3: Add Non-Primary
```sql
INSERT INTO emergency_contacts (user_id, name, phone_number, relationship, is_primary)
VALUES 
  ('your-user-id', 'Emergency Contact 3', '+233 24 333 3333', 'Sister', false);
```
✅ Should succeed

---

## 📚 TECHNICAL EXPLANATION

### Partial Unique Index

**What it is:**
A unique index that only applies to rows matching a condition.

**Syntax:**
```sql
CREATE UNIQUE INDEX index_name 
  ON table_name(column) 
  WHERE condition;
```

**In our case:**
```sql
CREATE UNIQUE INDEX idx_emergency_contacts_one_primary 
  ON emergency_contacts(user_id) 
  WHERE is_primary = true;
```

**Means:**
- Among all rows where `is_primary = true`
- The `user_id` must be unique
- Therefore: Only ONE primary contact per user

---

## ✅ SUMMARY

| Item | Status |
|------|--------|
| **Error** | Fixed ✅ |
| **Schema File** | Updated ✅ |
| **Syntax** | Valid ✅ |
| **Ready to Run** | Yes ✅ |

---

## 🎉 NEXT STEPS

1. ✅ Open Supabase SQL Editor
2. ✅ Copy entire `schema.sql` file
3. ✅ Paste and RUN
4. ✅ Verify 8 tables created
5. ✅ Create storage buckets (avatars, hazard-photos)
6. ✅ Test your app!

---

**The schema is now fixed and ready to deploy!** 🚀
