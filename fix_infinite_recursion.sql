-- ============================================
-- FIX: Infinite Recursion in RLS Policies
-- ============================================

-- Step 1: Drop the problematic admin policy
DROP POLICY IF EXISTS "Admins can view all users" ON users;

-- Step 2: Create a helper function that bypasses RLS
CREATE OR REPLACE FUNCTION is_admin()
RETURNS BOOLEAN AS $$
BEGIN
  RETURN (
    SELECT role = 'admin' 
    FROM users 
    WHERE id = auth.uid()
  );
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Step 3: Recreate the admin policy using the function
CREATE POLICY "Admins can view all users" ON users
  FOR SELECT USING (
    auth.uid() = id OR is_admin()
  );

-- Optional: Create similar functions for other role checks
CREATE OR REPLACE FUNCTION get_user_role()
RETURNS TEXT AS $$
BEGIN
  RETURN (
    SELECT role 
    FROM users 
    WHERE id = auth.uid()
  );
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;
