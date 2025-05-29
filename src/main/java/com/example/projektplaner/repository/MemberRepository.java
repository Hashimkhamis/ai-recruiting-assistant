package com.example.projektplaner.repository;

import com.example.projektplaner.entities.Member;
import com.example.projektplaner.entities.Role;
import org.springframework.stereotype.Repository;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;

/**
 * Dieses Interface der Member-Klasse ist für die JPA wichtig
 * und bietet CRUD-Operationen und Query-Methoden für speicherungen in der DB an.
 *
 * @author Justin Hübner
 * @Version Mai 2025
 */
@Repository
public interface MemberRepository extends JpaRepository<Member, Integer> {
//    Member findByEmail(String email);
//    List<Member> findByRole(Role role);
    // TODO: Es wurden nicht alle Operationen von mir bedacht, daher bei Bedarf einfach einfügen
}