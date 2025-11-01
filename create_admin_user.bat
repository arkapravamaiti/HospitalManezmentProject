@echo off
echo Creating admin user via API...
curl -X POST http://localhost:8080/auth/register ^
  -H "Content-Type: application/json" ^
  -d "{\"username\":\"Satyam\",\"password\":\"abcd@1234\",\"role\":\"ADMIN\"}"

echo.
echo Admin user creation completed!
pause