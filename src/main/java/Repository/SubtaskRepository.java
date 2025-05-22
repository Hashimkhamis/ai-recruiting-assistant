package Repository;

import Entities.Project;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

/**
 * Dieses Interface der Subtask-Klasse ist für die JPA wichtig
 * und bietet CRUD-Operationen und Query-Methoden speicherungen in der DB an.
 *
 * @author Justin Hübner
 * @Version Mai 2025
 */
@Repository
public interface SubtaskRepository extends JpaRepository<Project, Integer> {
    List<Project> findAllByProject(Project project);
    // TODO: Es wurden nicht alle Operationen von mir bedacht, daher bei Bedarf einfach einfügen
}
