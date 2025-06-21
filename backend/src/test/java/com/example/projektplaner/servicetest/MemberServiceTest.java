package com.example.projektplaner.servicetest;

import com.example.projektplaner.dto.MemberDto;
import com.example.projektplaner.entities.Member;
import com.example.projektplaner.entities.Project;
import com.example.projektplaner.entities.User;
import com.example.projektplaner.repository.MemberRepository;
import com.example.projektplaner.repository.ProjectRepository;
import com.example.projektplaner.repository.UserRepository;
import com.example.projektplaner.service.MemberService;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.mockito.Mockito;

import java.util.List;
import java.util.Optional;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.Mockito.*;

/**
 * Unit-Tests für MemberService.
 * Testet die wichtigsten CRUD-Methoden mit Mockito.
 */
class MemberServiceTest {
    private MemberRepository memberRepository;
    private UserRepository userRepository;
    private ProjectRepository projectRepository;
    private MemberService memberService;

    @BeforeEach
    void setUp() {
        memberRepository = Mockito.mock(MemberRepository.class);
        userRepository = Mockito.mock(UserRepository.class);
        projectRepository = Mockito.mock(ProjectRepository.class);
        memberService = new MemberService(memberRepository, userRepository, projectRepository);
    }

    /**
     * Testet, dass getAllMembers eine Liste von MemberDto zurückgibt,
     * die den Daten aus dem Repository entspricht.
     */
    @Test
    void getAllMembers_returnsDtos() {
        Member member = new Member();
        User user = new User(); user.setId(1L); user.setVorname("V"); user.setNachname("N"); user.setEmail("e@x.de");
        Project project = new Project(); project.setId(2L);
        member.setId(3L); member.setUser(user); member.setProject(project); member.setRole(com.example.projektplaner.entities.Role.MEMBER);
        when(memberRepository.findAll()).thenReturn(List.of(member));
        List<MemberDto> result = memberService.getAllMembers();
        assertEquals(1, result.size());
        assertEquals("V", result.get(0).getVorname());
    }

    /**
     * Testet, dass getAllMembers eine leere Liste zurückgibt, wenn keine Member vorhanden sind.
     */
    @Test
    void getAllMembers_returnsEmptyList() {
        when(memberRepository.findAll()).thenReturn(List.of());
        List<MemberDto> result = memberService.getAllMembers();
        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    /**
     * Testet, dass getMemberById ein MemberDto zurückgibt, wenn das Member existiert.
     */
    @Test
    void getMemberById_found() {
        Member member = new Member();
        User user = new User(); user.setId(1L); user.setVorname("V"); user.setNachname("N"); user.setEmail("e@x.de");
        Project project = new Project(); project.setId(2L);
        member.setId(3L); member.setUser(user); member.setProject(project); member.setRole(com.example.projektplaner.entities.Role.MEMBER);
        when(memberRepository.findById(3L)).thenReturn(Optional.of(member));
        MemberDto dto = memberService.getMemberById(3L);
        assertNotNull(dto);
        assertEquals("V", dto.getVorname());
    }

    /**
     * Testet, dass getMemberById null zurückgibt, wenn das Member nicht existiert.
     */
    @Test
    void getMemberById_notFound_returnsNull() {
        when(memberRepository.findById(123L)).thenReturn(Optional.empty());
        assertNull(memberService.getMemberById(123L));
    }

    /**
     * Testet, dass getMemberById null zurückgibt, wenn das Member nicht existiert.
     */
    @Test
    void getMemberById_notFound() {
        when(memberRepository.findById(99L)).thenReturn(Optional.empty());
        assertNull(memberService.getMemberById(99L));
    }

    /**
     * Testet, dass createMember das Member speichert und ein passendes MemberDto zurückgibt.
     */
    @Test
    void createMember_savesAndReturnsDto() {
        MemberDto dto = new MemberDto();
        dto.setId(3L); dto.setUserId(1L); dto.setProjectId(2L); dto.setRole("MEMBER");
        User user = new User(); user.setId(1L);
        Project project = new Project(); project.setId(2L);
        when(userRepository.findById(1L)).thenReturn(Optional.of(user));
        when(projectRepository.findById(2L)).thenReturn(Optional.of(project));
        Member saved = new Member(); saved.setId(3L); saved.setUser(user); saved.setProject(project); saved.setRole(com.example.projektplaner.entities.Role.MEMBER);
        when(memberRepository.save(any(Member.class))).thenReturn(saved);
        MemberDto result = memberService.createMember(dto);
        assertEquals(3L, result.getId());
    }

    /**
     * Testet, dass deleteMember die Methode deleteById des Repositories aufruft.
     */
    @Test
    void deleteMember_delegatesToRepo() {
        memberService.deleteMember(7L);
        verify(memberRepository).deleteById(7L);
    }

    /**
     * Testet, dass deleteMember eine Exception wirft, wenn das Member nicht existiert.
     */
    @Test
    void deleteMember_notFound_throwsException() {
        doThrow(new RuntimeException("Member nicht gefunden")).when(memberRepository).deleteById(999L);
        assertThrows(RuntimeException.class, () -> memberService.deleteMember(999L));
    }
} 