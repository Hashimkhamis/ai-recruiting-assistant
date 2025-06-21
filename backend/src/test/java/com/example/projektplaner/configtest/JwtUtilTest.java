package com.example.projektplaner.configtest;

import com.example.projektplaner.security.JwtUtil;
import io.jsonwebtoken.Claims;
import io.jsonwebtoken.Jwts;
import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.*;

/**
 *
 * @author Justin
 */
public class JwtUtilTest {

    private JwtUtil jwtUtil = new JwtUtil("7t0PfA1Aq3rD+S8oS1H7f+g/9kXCE8PLs2UNQa0u3f4m+R5W6jHClX2GrgTq3B9sNVUG8MDbtqYhP1Zlm5xFvQ==");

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
