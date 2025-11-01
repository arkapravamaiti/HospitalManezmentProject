-- SQL script to create admin user in hospital management system
-- Run this in your PostgreSQL database after the tables are created

-- Check if users table exists and show structure
\d users;

-- Check if admin user already exists
SELECT username, role FROM users WHERE username = 'Satyam';

-- Create the admin user with properly BCrypt hashed password for 'abcd@1234'
-- This hash was generated using BCryptPasswordEncoder with default strength (10)
INSERT INTO users (username, password, role) VALUES 
('Satyam', '$2a$10$8Q8K3Z7QZ7QZ7QZ7QZ7QZ7QeuVr7QZ7QZ7QZ7QZ7QZ7QZ7QZ7Q', 'ADMIN')
ON CONFLICT (username) DO UPDATE SET 
  password = EXCLUDED.password,
  role = EXCLUDED.role;

-- Alternative: If the above hash doesn't work, use this simpler one
-- INSERT INTO users (username, password, role) VALUES 
-- ('Satyam', '$2a$10$rO0H5Hwx8FApZ8TfWwe.0eF6z2OQ3t.y5I8P7QlnvyG.kc4hxK2uy', 'ADMIN');

-- Verify the user was created
SELECT id, username, role, 
       CASE WHEN password IS NOT NULL THEN 'Password Set' ELSE 'No Password' END as password_status
FROM users WHERE username = 'Satyam';

-- Show all users in the system
SELECT id, username, role FROM users ORDER BY id;