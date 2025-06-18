package com.example.projektplaner.service;

import com.example.projektplaner.dto.RegisterRequest;
import com.example.projektplaner.entities.Member;
import com.example.projektplaner.repository.MemberRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;

@Service
public class AuthService {

    private final MemberRepository memberRepository;
    private final PasswordEncoder passwordEncoder;

    @Autowired
    public AuthService(MemberRepository memberRepository, PasswordEncoder passwordEncoder) {
        this.memberRepository = memberRepository;
        this.passwordEncoder = passwordEncoder;
    }

    public void register(RegisterRequest request) {
        if (memberRepository.existsByEmail(request.getEmail())) {
            throw new RuntimeException("E-Mail ist bereits registriert");
        }

        Member member = new Member();
        member.setVorname(request.getVorname());
        member.setNachname(request.getNachname());
        member.setEmail(request.getEmail());
        member.setPassword(passwordEncoder.encode(request.getPassword()));

        memberRepository.save(member);
    }
}
