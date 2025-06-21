package com.example.projektplaner.service;

import com.example.projektplaner.dto.MemberDto;
import com.example.projektplaner.entities.Member;
import com.example.projektplaner.entities.Project;
import com.example.projektplaner.entities.User;
import com.example.projektplaner.repository.MemberRepository;
import com.example.projektplaner.repository.ProjectRepository;
import com.example.projektplaner.repository.UserRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.util.List;
import java.util.Optional;
import java.util.stream.Collectors;

/**
 * Service zur Verwaltung von Projektmitgliedschaften.
 *
 * Ticket #31: Ersetzt OwnerService durch MemberService, um Rollen flexibel zu verwalten.
 *
 * @author Team
 * @version Juni 2025
 */
@Service
public class MemberService {

    private final MemberRepository memberRepository;
    private final UserRepository userRepository;
    private final ProjectRepository projectRepository;

    @Autowired
    public MemberService(MemberRepository memberRepository,
                         UserRepository userRepository,
                         ProjectRepository projectRepository) {
        this.memberRepository = memberRepository;
        this.userRepository = userRepository;
        this.projectRepository = projectRepository;
    }

    public List<MemberDto> getAllMembers() {
        return memberRepository.findAll().stream()
                .map(this::convertToDto)
                .collect(Collectors.toList());
    }

    public MemberDto getMemberById(Long id) {
        Optional<Member> optionalMember = memberRepository.findById(id);
        return optionalMember.map(this::convertToDto).orElse(null);
    }

    public MemberDto createMember(MemberDto dto) {
        Member member = convertToEntity(dto);
        Member saved = memberRepository.save(member);
        return convertToDto(saved);
    }

    public void deleteMember(Long id) {
        memberRepository.deleteById(id);
    }

    private MemberDto convertToDto(Member member) {
        MemberDto dto = new MemberDto();
        dto.setId(member.getId());
        dto.setUserId(member.getUser().getId());
        dto.setProjectId(member.getProject().getId());
        dto.setVorname(member.getUser().getVorname());
        dto.setNachname(member.getUser().getNachname());
        dto.setEmail(member.getUser().getEmail());
        dto.setRole(member.getRole().name());
        return dto;
    }

    private Member convertToEntity(MemberDto dto) {
        User user = userRepository.findById(dto.getUserId())
                .orElseThrow(() -> new IllegalArgumentException("User not found"));
        Project project = projectRepository.findById(dto.getProjectId())
                .orElseThrow(() -> new IllegalArgumentException("Project not found"));

        Member member = new Member();
        member.setId(dto.getId());
        member.setUser(user);
        member.setProject(project);
        member.setRole(Enum.valueOf(com.example.projektplaner.entities.Role.class, dto.getRole()));
        return member;
    }
}