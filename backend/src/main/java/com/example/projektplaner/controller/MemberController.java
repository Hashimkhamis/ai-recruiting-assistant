package com.example.projektplaner.controller;

import com.example.projektplaner.dto.MemberDto;
import com.example.projektplaner.service.MemberService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import jakarta.validation.Valid;

import java.util.List;

/**
 * REST Controller für Member-Verwaltung.
 * Bietet CRUD-Operationen für Projektmitglieder.
 */
@RestController
@RequestMapping("/api/members")
public class MemberController {

    private final MemberService memberService;

    @Autowired
    public MemberController(MemberService memberService) {
        this.memberService = memberService;
    }

    /**
     * Gibt alle Member-Objekte zurück – inkl. User, Projekt und Rolle.
     *
     * @return Liste von MemberDto
     */
    @GetMapping
    public ResponseEntity<List<MemberDto>> getAllMembers() {
        List<MemberDto> members = memberService.getAllMembers();
        return ResponseEntity.ok(members);
    }

    /**
     * Gibt ein spezifisches Member-Objekt nach ID zurück.
     *
     * @param id die ID der Member-Zuordnung
     * @return MemberDto mit den Daten des Mitglieds
     */
    @GetMapping("/{id}")
    public ResponseEntity<MemberDto> getMemberById(@PathVariable Long id) {
        MemberDto member = memberService.getMemberById(id);
        if (member == null) {
            return ResponseEntity.notFound().build();
        }
        return ResponseEntity.ok(member);
    }

    /**
     * Erstellt ein neues Member-Verhältnis (z. B. User X als OWNER in Projekt Y).
     *
     * @param memberDto Daten zur Verknüpfung
     * @return das neu erstellte MemberDto
     */
    @PostMapping
    public ResponseEntity<MemberDto> createMember(@Valid @RequestBody MemberDto memberDto) {
        try {
            MemberDto createdMember = memberService.createMember(memberDto);
            return ResponseEntity.ok(createdMember);
        } catch (Exception e) {
            return ResponseEntity.badRequest().build();
        }
    }

    /**
     * Entfernt eine bestehende Projekt-Mitgliedschaft anhand der ID.
     *
     * @param id Member-ID
     */
    @DeleteMapping("/{id}")
    public ResponseEntity<Void> deleteMember(@PathVariable Long id) {
        try {
            memberService.deleteMember(id);
            return ResponseEntity.ok().build();
        } catch (Exception e) {
            return ResponseEntity.notFound().build();
        }
    }
}
