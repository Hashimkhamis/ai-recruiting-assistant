package com.example.projektplaner.service;

import com.example.projektplaner.entities.Member;
import com.example.projektplaner.repository.MemberRepository;
import lombok.Getter;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.security.core.userdetails.*;
import org.springframework.stereotype.Service;

import java.util.Collections;

/**
 * Dieser Service gibt User-Daten für den Login (aus der DB) zurück.
 *
 * @author Justin Hübner
 */
@Getter
@Service
public class MemberDetailsService implements UserDetailsService {

    private MemberRepository memberRepository;

    @Autowired
    public MemberDetailsService(MemberRepository memberRepository) {
        this.memberRepository = memberRepository;
    }

    @Override
    public UserDetails loadUserByUsername(String email) throws UsernameNotFoundException {
        Member member = memberRepository.findByEmail(email)
                .orElseThrow(() -> new UsernameNotFoundException("Member mit E-Mail " + email + " nicht gefunden"));

        return new User(
                member.getEmail(),
                member.getPassword(),
                Collections.emptyList()
        );
    }
}
