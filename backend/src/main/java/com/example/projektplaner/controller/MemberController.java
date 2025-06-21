package com.example.projektplaner;

import com.example.projektplaner.dto.MemberDto;
import com.example.projektplaner.service.MemberService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;
import java.util.List;
import org.springframework.http.ResponseEntity;
import org.springframework.http.HttpStatus;
import jakarta.validation.Valid;

/**
 * REST-Controller zur Verwaltung von Projekt-Mitgliedschaften (inklusive Owner).
 * Diese Klasse ersetzt den alten OwnerController.
 *
 * Ticket #31: Umstellung von Owner-Logik auf allgemeine Member-Logik
 *
 * @author Team
 * @version Juni 2025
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
    public List<MemberDto> getAllMembers() {
        return memberService.getAllMembers();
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
            return ResponseEntity.status(HttpStatus.NOT_FOUND).build();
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
        MemberDto created = memberService.createMember(memberDto);
        return ResponseEntity.ok(created);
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
        } catch (RuntimeException e) {
            if ("Member nicht gefunden".equals(e.getMessage())) {
                return ResponseEntity.status(HttpStatus.NOT_FOUND).build();
            }
            throw e;
        }
    }
}
