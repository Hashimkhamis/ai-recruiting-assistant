package com.example.projektplaner.configtest;

import com.example.projektplaner.security.JwtFilter;
import com.example.projektplaner.security.JwtUtil;
import com.example.projektplaner.service.UserDetailsServiceImpl;
import io.jsonwebtoken.JwtException;
import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.security.core.userdetails.UserDetails;

import java.io.IOException;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.Mockito.*;

/**
 * Unit-Tests für {@link JwtFilter}. Diese Tests prüfen das Verhalten des Filters beim
 * Verarbeiten von JWT-Token in HTTP-Anfragen.
 *
 * Der Filter wird direkt über {@code doFilterInternal()} getestet, um seine interne Logik
 * gezielt zu überprüfen. Das Setup verwendet Mockito zum Mocken aller Abhängigkeiten.
 *
 * Getestet werden u.a.:
 * - Verhalten bei fehlendem oder ungültigem Authorization-Header
 * - Tokenvalidierung und Benutzer-Authentifizierung
 * - Ausnahmen bei Tokenverarbeitung
 *
 * Wichtig: Diese Testklasse muss sich im selben Package befinden wie {@code JwtFilter},
 * da {@code doFilterInternal} protected ist.
 */
class JwtFilterTest {

    private JwtUtil jwtUtil;
    private UserDetailsServiceImpl userDetailsService;
    private JwtFilter jwtFilter;

    private HttpServletRequest request;
    private HttpServletResponse response;
    private FilterChain filterChain;

    /**
     * Initialisiert die Testumgebung vor jedem Test:
     * - Mocks für JwtUtil, UserDetailsService, Servlet-Komponenten
     * - Rücksetzen des Spring Security Contexts
     */
    @BeforeEach
    void setUp() {
        jwtUtil = mock(JwtUtil.class);
        userDetailsService = mock(UserDetailsServiceImpl.class);
        jwtFilter = new JwtFilter(jwtUtil, userDetailsService);

        request = mock(HttpServletRequest.class);
        response = mock(HttpServletResponse.class);
        filterChain = mock(FilterChain.class);

        SecurityContextHolder.clearContext();
    }

    /**
     * Test: Wenn kein Authorization-Header vorhanden ist,
     * soll der Filter die Anfrage ohne Authentifizierung weiterleiten.
     */
    @Test
    void shouldSkipFilterIfNoAuthorizationHeader() throws ServletException, IOException {
        when(request.getHeader("Authorization")).thenReturn(null);

        jwtFilter.testableDoFilterInternal(request, response, filterChain);

        verify(filterChain).doFilter(request, response);
        assertNull(SecurityContextHolder.getContext().getAuthentication());
    }

    /**
     * Test: Wenn der Authorization-Header nicht mit "Bearer " beginnt,
     * wird der Filter übersprungen.
     */
    @Test
    void shouldSkipFilterIfAuthorizationHeaderInvalid() throws ServletException, IOException {
        when(request.getHeader("Authorization")).thenReturn("InvalidToken");

        jwtFilter.testableDoFilterInternal(request, response, filterChain);

        verify(filterChain).doFilter(request, response);
        assertNull(SecurityContextHolder.getContext().getAuthentication());
    }

    /**
     * Test: Bei ungültigem JWT-Token (validierung schlägt fehl) soll der Filter
     * die Anfrage ohne Authentifizierung durchlassen.
     */
    @Test
    void shouldSkipFilterIfJwtValidationFails() throws ServletException, IOException {
        when(request.getHeader("Authorization")).thenReturn("Bearer invalid.jwt.token");
        when(jwtUtil.validateToken("invalid.jwt.token")).thenReturn(false);

        jwtFilter.testableDoFilterInternal(request, response, filterChain);

        verify(filterChain).doFilter(request, response);
        assertNull(SecurityContextHolder.getContext().getAuthentication());
    }

    /**
     * Test: Wenn beim Verarbeiten des JWT ein Fehler auftritt (z. B. Token beschädigt),
     * wird der Fehler abgefangen und die Anfrage geht ungeprüft weiter.
     */
    @Test
    void shouldSkipFilterIfJwtThrowsException() throws ServletException, IOException {
        when(request.getHeader("Authorization")).thenReturn("Bearer broken.token");
        when(jwtUtil.validateToken("broken.token")).thenThrow(new JwtException("Invalid"));

        jwtFilter.testableDoFilterInternal(request, response, filterChain);

        verify(filterChain).doFilter(request, response);
        assertNull(SecurityContextHolder.getContext().getAuthentication());
    }

    /**
     * Test: Wenn der Token gültig ist und der Benutzer noch nicht authentifiziert wurde,
     * lädt der Filter die UserDetails und setzt den Authentication-Kontext.
     */
    @Test
    void shouldSetAuthenticationIfTokenValidAndUserNotAuthenticated() throws ServletException, IOException {
        String token = "valid.jwt.token";
        String username = "testuser";

        when(request.getHeader("Authorization")).thenReturn("Bearer " + token);
        when(jwtUtil.validateToken(token)).thenReturn(true);
        when(jwtUtil.extractUsername(token)).thenReturn(username);

        UserDetails userDetails = mock(UserDetails.class);
        when(userDetails.getAuthorities()).thenReturn(null);
        when(userDetailsService.loadUserByUsername(username)).thenReturn(userDetails);

        jwtFilter.testableDoFilterInternal(request, response, filterChain);

        assertNotNull(SecurityContextHolder.getContext().getAuthentication());
        assertTrue(SecurityContextHolder.getContext().getAuthentication() instanceof UsernamePasswordAuthenticationToken);

        verify(filterChain).doFilter(request, response);
    }

    /**
     * Test: Wenn bereits eine Authentifizierung im SecurityContext vorliegt,
     * soll der Filter keine neue Authentifizierung setzen.
     */
    @Test
    void shouldNotSetAuthenticationIfAlreadyAuthenticated() throws ServletException, IOException {
        SecurityContextHolder.getContext().setAuthentication(mock(UsernamePasswordAuthenticationToken.class));

        when(request.getHeader("Authorization")).thenReturn("Bearer any.token");
        when(jwtUtil.validateToken(any())).thenReturn(true);
        when(jwtUtil.extractUsername(any())).thenReturn("user");

        jwtFilter.testableDoFilterInternal(request, response, filterChain);

        verify(filterChain).doFilter(request, response);
        verify(userDetailsService, never()).loadUserByUsername(any());
    }
}

