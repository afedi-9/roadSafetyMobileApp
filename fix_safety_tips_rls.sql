-- ============================================
-- FIX: Safety Tips RLS Policies
-- ============================================
-- Run this in Supabase SQL Editor to fix the 403 error

-- Enable RLS on safety_tips table (if not already enabled)
ALTER TABLE safety_tips ENABLE ROW LEVEL SECURITY;

-- Policy 1: Anyone can view ACTIVE safety tips
CREATE POLICY "Anyone can view active safety tips" ON safety_tips
  FOR SELECT USING (is_active = true);

-- Policy 2: Admins can view ALL safety tips (including inactive)
CREATE POLICY "Admins can view all safety tips" ON safety_tips
  FOR SELECT USING (
    EXISTS (
      SELECT 1 FROM users WHERE id = auth.uid() AND role = 'admin'
    )
  );

-- Policy 3: Admins can INSERT safety tips
CREATE POLICY "Admins can insert safety tips" ON safety_tips
  FOR INSERT WITH CHECK (
    EXISTS (
      SELECT 1 FROM users WHERE id = auth.uid() AND role = 'admin'
    )
  );

-- Policy 4: Admins can UPDATE safety tips
CREATE POLICY "Admins can update safety tips" ON safety_tips
  FOR UPDATE USING (
    EXISTS (
      SELECT 1 FROM users WHERE id = auth.uid() AND role = 'admin'
    )
  );

-- Policy 5: Admins can DELETE safety tips
CREATE POLICY "Admins can delete safety tips" ON safety_tips
  FOR DELETE USING (
    EXISTS (
      SELECT 1 FROM users WHERE id = auth.uid() AND role = 'admin'
    )
  );

-- ============================================
-- VERIFICATION
-- ============================================
-- Check if policies were created successfully
SELECT schemaname, tablename, policyname 
FROM pg_policies 
WHERE tablename = 'safety_tips';

-- Should show 5-6 policies (some might exist already)
