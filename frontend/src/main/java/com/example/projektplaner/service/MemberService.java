package com.example.projektplaner.service;

import com.example.projektplaner.dto.MemberDto;
import com.example.projektplaner.entities.Member;
import com.example.projektplaner.repository.MemberRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.util.Collections;
import java.util.List;
import java.util.Optional;
import java.util.stream.Collectors;

@Service
public class MemberService {

    private final MemberRepository memberRepository;

    @Autowired
    public MemberService(MemberRepository memberRepository) {
        this.memberRepository = memberRepository;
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
        Member savedMember = memberRepository.save(member);
        return convertToDto(savedMember);
    }

    public void deleteMember(Long id) {
        memberRepository.deleteById(id);
    }

    private MemberDto convertToDto(Member member) {
        MemberDto dto = new MemberDto();
        dto.setId(member.getId());
        dto.setVorname(member.getVorname());
        dto.setNachname(member.getNachname());
        dto.setEmail(member.getEmail());
        // map other fields if necessary
        return dto;
    }

    private Member convertToEntity(MemberDto dto) {
        Member member = new Member();
        member.setId(dto.getId());
        member.setVorname(dto.getVorname());
        member.setNachname(dto.getNachname());
        member.setEmail(dto.getEmail());
        // map other fields if necessary
        return member;
    }
}