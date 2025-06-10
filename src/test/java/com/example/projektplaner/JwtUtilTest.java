package com.example.projektplaner;

import io.jsonwebtoken.Claims;
import io.jsonwebtoken.Jwts;
import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.*;

/**
 *
 * @author Justin
 */
public class JwtUtilTest {

    private JwtUtil jwtUtil = new JwtUtil();

    @Test
    void generateToken_containsEmail() {
        String email = "test@example.com";
        String token = jwtUtil.generateToken(email);

        assertNotNull(token);

        Claims claims = Jwts.parserBuilder()
                .setSigningKey(jwtUtil.getKey())
                .build()
                .parseClaimsJws(token)
                .getBody();

        assertEquals(email, claims.getSubject());
    }
}
