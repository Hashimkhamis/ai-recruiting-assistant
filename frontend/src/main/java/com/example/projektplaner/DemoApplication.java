package com.example.projektplaner;

import com.example.projektplaner.entities.Project;
import com.example.projektplaner.entities.Status;
import com.example.projektplaner.entities.Task;
import com.example.projektplaner.repository.ProjectRepository;
import com.example.projektplaner.repository.TaskRepository;
import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;

import org.springframework.boot.CommandLineRunner;
import org.springframework.context.annotation.Bean;
import com.example.projektplaner.entities.Habit;
import com.example.projektplaner.repository.HabitRepository;

import java.time.LocalDate;
import java.util.ArrayList;
import java.util.Date;
import java.util.List;

/**
 * Startet die Anwendung. Bisher ist keine Logik implementiert.
 *
 * @author Justin, Komeil, Hashim
 * @version Mai 2025
 */
@SpringBootApplication
public class DemoApplication {

    /**
     * Der Einstiegspunkt für die Spring Boot-Anwendung.
     * Startet den eingebetteten Webserver und lädt den Anwendungskontext
     *
     * @param args Die Befehlszeilenargumente, die beim Start übergeben werden.
     */
    public static void main(String[] args) {
        SpringApplication.run(DemoApplication.class, args);
    }

    // Auskommentiert, weil die persistenz getestet wurde (von Justin)
    // Bei Bedarf wieder einkommentieren, ansonsten bald löschen, danke!

//    @Bean
//    CommandLineRunner initTestData(HabitRepository habitRepository, ProjectRepository projectRepository, TaskRepository taskRepository) {
//        return args -> {
//            if (habitRepository.count() == 0) {
//                habitRepository.save(new Habit("Trinken", "2 Liter Wasser trinken", 50, 3));
//                habitRepository.save(new Habit("Sport", "30 Minuten Laufen", 80, 5));
//                habitRepository.save(new Habit("Lesen", "10 Seiten Buch lesen", 30, 2));
//            }
//            Project project1 = new Project("Projekt Alpha", "Description", LocalDate.of(2025, 6, 1), LocalDate.of(2025, 8, 1));
//            Project project2 = new Project("Projekt Beta", "Description", LocalDate.of(2025, 7, 15), LocalDate.of(2025, 9, 30));
//            projectRepository.saveAll(List.of(project1, project2));
//
//            Task task1 = new Task("Design UI", "Start mit Entwurf", LocalDate.of(2025,6,1), "HIGH",Status.TODO, project1);
//            Task task2 = new Task("Setup DB", "Datenbankstruktur", LocalDate.of(2025,6,1),"HIGH", Status.TODO, project2);
//            Task task3 = new Task("Marketing Plan", "Strategie erstellen", LocalDate.of(2025,6,1),"HIGH",Status.TODO, project2);
//            Task task4 = new Task("Design UI", "Start mit Entwurf", LocalDate.now().plusDays(2), "HIGH", Status.TODO, project1);
//            taskRepository.saveAll(List.of(task1, task2, task3, task4));
//        };
//    }
}
