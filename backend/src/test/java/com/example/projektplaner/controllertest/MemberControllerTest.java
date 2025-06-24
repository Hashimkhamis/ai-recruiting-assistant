package com.example.projektplaner.controllertest;

import com.example.projektplaner.controller.MemberController;
import com.example.projektplaner.dto.MemberDto;
import com.example.projektplaner.service.MemberService;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.mockito.Mockito;
import org.springframework.boot.test.autoconfigure.web.servlet.WebMvcTest;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.TestConfiguration;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Import;
import org.springframework.http.MediaType;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.beans.factory.annotation.Autowired;
import org.hamcrest.Matchers;
import org.springframework.context.annotation.ComponentScan;
import org.springframework.context.annotation.FilterType;

import java.util.List;

import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.doNothing;
import static org.mockito.Mockito.when;
import static org.mockito.Mockito.doThrow;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.*;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;

/**
 * Testklasse für {@link MemberController}, die das Verhalten der REST-Endpunkte
 * mit Hilfe von MockMvc und einem gemockten MemberService testet.
 * Security-Filter werden explizit ausgeschlossen.
 */
@WebMvcTest(controllers = MemberController.class, excludeFilters = {
    @ComponentScan.Filter(type = FilterType.ASSIGNABLE_TYPE, classes = com.example.projektplaner.security.JwtFilter.class)
})
@Import(MemberControllerTest.MockConfig.class)
@AutoConfigureMockMvc(addFilters = false)
public class MemberControllerTest {

    @Autowired
    private MockMvc mockMvc;

    @Autowired
    private MemberService memberService; // Wird durch MockConfig gemockt

    @Autowired
    private ObjectMapper objectMapper;

    private MemberDto sampleMember;

    @BeforeEach
    void setUp() {
        sampleMember = new MemberDto();
        sampleMember.setId(1L);
        sampleMember.setVorname("Anna");
        sampleMember.setNachname("Beispiel");
        sampleMember.setEmail("anna@example.com");
        sampleMember.setRole("OWNER");
        sampleMember.setUserId(2L);
        sampleMember.setProjectId(3L);
    }

    @TestConfiguration
    static class MockConfig {
        @Bean
        public MemberService memberService() {
            return Mockito.mock(MemberService.class);
        }
    }

    /**
     * Test für den GET-Endpunkt /api/members
     * Erwartet eine Liste mit einem Element.
     */
    @Test
    @DisplayName("GET /api/members gibt Liste mit einem Member zurück")
    void testGetAllMembers() throws Exception {
        when(memberService.getAllMembers()).thenReturn(List.of(sampleMember));

        mockMvc.perform(get("/api/members"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$", Matchers.hasSize(1)))
                .andExpect(jsonPath("$[0].vorname").value("Anna"));
    }

    /**
     * Test für den GET-Endpunkt /api/members/{id}
     * Erwartet Rückgabe eines konkreten MemberDto.
     */
    @Test
    @DisplayName("GET /api/members/{id} gibt spezifisches MemberDto zurück")
    void testGetMemberById() throws Exception {
        when(memberService.getMemberById(1L)).thenReturn(sampleMember);

        mockMvc.perform(get("/api/members/1"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.vorname").value("Anna"));
    }

    /**
     * Testet, dass GET /api/members/{id} mit nicht existierender ID einen 404-Status zurückgibt.
     */
    @Test
    @DisplayName("GET /api/members/{id} gibt 404 bei nicht existierender ID zurück")
    void testGetMemberById_notFound() throws Exception {
        when(memberService.getMemberById(999L)).thenReturn(null);
        mockMvc.perform(get("/api/members/999"))
                .andExpect(status().isNotFound());
    }

    /**
     * Test für den POST-Endpunkt /api/members
     * Erwartet erfolgreiche Erstellung und Rückgabe des Objekts.
     */
    @Test
    @DisplayName("POST /api/members erstellt neues Member und gibt es zurück")
    void testCreateMember() throws Exception {
        when(memberService.createMember(any(MemberDto.class))).thenReturn(sampleMember);

        mockMvc.perform(post("/api/members")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(sampleMember)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.vorname").value("Anna"));
    }

    /**
     * Testet, dass POST /api/members mit ungültigen Daten (fehlende Pflichtfelder) einen 400-Status zurückgibt.
     */
    @Test
    @DisplayName("POST /api/members gibt 400 bei ungültigen Daten zurück")
    void testCreateMember_invalidData() throws Exception {
        MemberDto invalidMember = new MemberDto(); // keine UserId, keine ProjectId, keine Rolle
        mockMvc.perform(post("/api/members")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(invalidMember)))
                .andExpect(status().isBadRequest());
    }

    /**
     * Test für den DELETE-Endpunkt /api/members/{id}
     * Erwartet Status 200 OK bei erfolgreichem Löschen.
     */
    @Test
    @DisplayName("DELETE /api/members/{id} löscht Member ohne Fehler")
    void testDeleteMember() throws Exception {
        doNothing().when(memberService).deleteMember(1L);

        mockMvc.perform(delete("/api/members/1"))
                .andExpect(status().isOk());
    }

    /**
     * Testet, dass DELETE /api/members/{id} mit nicht existierender ID einen 404-Status zurückgibt.
     */
    @Test
    @DisplayName("DELETE /api/members/{id} gibt 404 bei nicht existierender ID zurück")
    void testDeleteMember_notFound() throws Exception {
        doThrow(new RuntimeException("Member nicht gefunden")).when(memberService).deleteMember(999L);
        mockMvc.perform(delete("/api/members/999"))
                .andExpect(status().isNotFound());
    }
} 