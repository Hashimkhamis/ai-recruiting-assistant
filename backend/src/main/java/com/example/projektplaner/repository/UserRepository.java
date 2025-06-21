package com.example.projektplaner.repository;

import com.example.projektplaner.entities.User;
import org.springframework.stereotype.Repository;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.Optional;

/**
 * Repository-Interface für die User-Entität.
 *
 * Erlaubt CRUD-Operationen und spezifische Abfragen (z. B. findByEmail)
 * über JPA gegen die Datenbank.
 *
 * Ursprünglich für Member konzipiert und im Zuge der Strukturumstellung angepasst.
 *
 * @author Justin Hübner, Komeil Azizyar
 * @version Juni 2025
 */
@Repository
public interface UserRepository extends JpaRepository<User, Long> {
    Optional<User> findByEmail(String email);
    boolean existsByEmail(String email);
}
