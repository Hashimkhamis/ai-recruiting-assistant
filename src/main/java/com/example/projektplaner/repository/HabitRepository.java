package com.example.projektplaner.repository;

import com.example.projektplaner.entities.Habit;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;
import java.util.List;

/**
 * Dieses Interface der Habit-Klasse ist für die JPA wichtig
 * und bietet CRUD-Operationen und Query-Methoden für speicherungen in der DB an.
 *
 * @author Justin Hübner
 * @Version Mai 2025
 */
@Repository
public interface HabitRepository extends JpaRepository<Habit, Integer> {
//    List<Habit> findByHabitId(int id);
    // TODO: Es wurden nicht alle Operationen von mir bedacht, daher bei Bedarf einfach einfügen
}
