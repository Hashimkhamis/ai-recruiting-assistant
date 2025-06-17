package com.example.projektplaner;

import com.example.projektplaner.entities.Member;
import com.example.projektplaner.repository.MemberRepository;
import com.example.projektplaner.service.MemberDetailsService;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.mockito.Mockito;
import org.springframework.security.core.userdetails.UserDetails;
import org.springframework.security.core.userdetails.UsernameNotFoundException;

import java.util.Optional;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.Mockito.when;


/**
 *
 * @author Justin
 */
public class MemberDetailsServiceTest {

    private MemberRepository memberRepository;
    private MemberDetailsService memberDetailsService;

    @BeforeEach
    void setup() {
        memberRepository = Mockito.mock(MemberRepository.class);
        memberDetailsService = new MemberDetailsService(memberRepository);
    }

    @Test
    void loadUserByUsernameFound() {
        Member member = new Member();
        member.setEmail("member@example.com");
        member.setPassword("encryptedPassword");

        when(memberRepository.findByEmail("member@example.com")).thenReturn(Optional.of(member));

        UserDetails userDetails = memberDetailsService.loadUserByUsername("member@example.com");

        assertEquals(member.getEmail(), userDetails.getUsername());
        assertEquals(member.getPassword(), userDetails.getPassword());
    }

    @Test
    void loadUserByUsernameNotFound() {
        when(memberRepository.findByEmail("missing@example.com")).thenReturn(Optional.empty());

        assertThrows(UsernameNotFoundException.class, () -> {
            memberDetailsService.loadUserByUsername("missing@example.com");
        });
    }
}
