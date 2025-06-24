package com.example.projektplaner.repository;

import com.example.projektplaner.entities.Habit;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;
import java.util.List;
import java.util.Locale;
import java.util.Optional;

/**
 * Dieses Interface der Habit-Klasse ist für die JPA wichtig
 * und bietet CRUD-Operationen und Query-Methoden für speicherungen in der DB an.
 *
 * @author Justin Hübner, Komeil Azizyar
 * @Version Mai 2025
 */
@Repository
public interface HabitRepository extends JpaRepository<Habit, Long> {
    List<Habit> findByMemberId(Long memberId);
    Optional<Habit> findByIdAndMemberId(Long id, Long memberId);
}
