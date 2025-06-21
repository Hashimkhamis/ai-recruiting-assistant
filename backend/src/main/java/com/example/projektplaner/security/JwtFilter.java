package com.example.projektplaner.security;

import com.example.projektplaner.service.UserDetailsServiceImpl;
import io.jsonwebtoken.JwtException;
import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.security.core.userdetails.UserDetails;
import org.springframework.security.web.authentication.WebAuthenticationDetailsSource;
import org.springframework.stereotype.Component;
import org.springframework.web.filter.OncePerRequestFilter;

import java.io.IOException;

/**
 * Filter zur Überprüfung und Validierung von JWT-Token bei jedem eingehenden HTTP-Request.
 * Wird automatisch einmal pro Anfrage aufgerufen (OncePerRequestFilter).
 *
 * Extrahiert das JWT aus dem Authorization-Header, prüft seine Gültigkeit
 * und setzt die Benutzer-Authentifizierung im Spring Security Context.
 *
 * @author Team
 * @version Juni 2025
 */
@Component
public class JwtFilter extends OncePerRequestFilter {

    private final JwtUtil jwtUtil;
    private final UserDetailsServiceImpl userDetailsService;

    public JwtFilter(JwtUtil jwtUtil, UserDetailsServiceImpl userDetailsService) {
        this.jwtUtil = jwtUtil;
        this.userDetailsService = userDetailsService;
    }

    /**
     * Hauptlogik für das Filtern jeder Anfrage: Extrahiert und validiert den JWT-Token,
     * lädt Benutzerinformationen und setzt die Authentifizierung im SecurityContext.
     *
     * @param request  HTTP-Anfrage
     * @param response HTTP-Antwort
     * @param filterChain Filter-Kette
     * @throws ServletException bei Servlet-Fehlern
     * @throws IOException bei Ein-/Ausgabefehlern
     */
    @Override
    protected void doFilterInternal(HttpServletRequest request,
                                    HttpServletResponse response,
                                    FilterChain filterChain) throws ServletException, IOException {

        final String authHeader = request.getHeader("Authorization");
        final String token;
        final String username;

        if (authHeader == null || !authHeader.startsWith("Bearer ")) {
            filterChain.doFilter(request, response);
            return;
        }

        token = authHeader.substring(7);

        try {
            if (!jwtUtil.validateToken(token)) {
                filterChain.doFilter(request, response);
                return;
            }
            username = jwtUtil.extractUsername(token);
        } catch (JwtException e) {
            filterChain.doFilter(request, response);
            return;
        }

        if (username != null && SecurityContextHolder.getContext().getAuthentication() == null) {
            UserDetails userDetails = userDetailsService.loadUserByUsername(username);

            if (jwtUtil.validateToken(token)) {
                UsernamePasswordAuthenticationToken authToken = new UsernamePasswordAuthenticationToken(
                        userDetails,
                        null,
                        userDetails.getAuthorities()
                );
                authToken.setDetails(new WebAuthenticationDetailsSource().buildDetails(request));

                SecurityContextHolder.getContext().setAuthentication(authToken);
            }
        }

        filterChain.doFilter(request, response);
    }

    /**
     * Öffentliche Hilfsmethode für Testzwecke, um die geschützte Methode aufzurufen.
     * Nicht produktiv verwenden.
     */
    public void testableDoFilterInternal(HttpServletRequest request,
                                         HttpServletResponse response,
                                         FilterChain filterChain) throws ServletException, IOException {
        doFilterInternal(request, response, filterChain);
    }
}
