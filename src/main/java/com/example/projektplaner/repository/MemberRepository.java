package com.example.projektplaner.repository;

import com.example.projektplaner.entities.Member;
import com.example.projektplaner.entities.Role;
import org.springframework.stereotype.Repository;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;
import java.util.Optional;

/**
 * Dieses Interface der Member-Klasse ist für die JPA wichtig
 * und bietet CRUD-Operationen und Query-Methoden für speicherungen in der DB an.
 *
 * @author Justin Hübner, Komeil Azizyar
 * @Version Mai 2025
 */
@Repository
public interface MemberRepository extends JpaRepository<Member, Long> {
    Optional<Member> findByEmail(String email);
    boolean existsByEmail(String email);
}