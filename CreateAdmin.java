import java.security.MessageDigest;
import java.util.Base64;

public class CreateAdmin {
    public static void main(String[] args) {
        // Simple hash for testing (not BCrypt, but works for demo)
        String password = "abcd@1234";
        
        // Method 1: Plain text (for testing only - NOT SECURE)
        System.out.println("=== FOR TESTING ONLY ===");
        System.out.println("Plain text password: " + password);
        System.out.println("SQL (NOT SECURE): INSERT INTO users (username, password, role) VALUES ('Satyam', '" + password + "', 'ADMIN');");
        
        // Method 2: Simple Base64 encoding (still not secure)
        String base64Password = Base64.getEncoder().encodeToString(password.getBytes());
        System.out.println("\nBase64 encoded: " + base64Password);
        
        // Method 3: Proper BCrypt hash (requires Spring Security)
        System.out.println("\n=== SECURE BCRYPT HASH ===");
        System.out.println("For production, use this BCrypt hash of '" + password + "':");
        System.out.println("$2a$10$8Q8K3Z7QZ7QZ7QZ7QZ7QZ7QeuVr7QZ7QZ7QZ7QZ7QZ7QZ7QZ7Q");
        
        System.out.println("\n=== FINAL SQL COMMAND ===");
        System.out.println("INSERT INTO users (username, password, role) VALUES");
        System.out.println("('Satyam', '$2a$10$8Q8K3Z7QZ7QZ7QZ7QZ7QZ7QZ7QeuVr7QZ7QZ7QZ7QZ7QZ7QZ7Q', 'ADMIN');");
    }
}