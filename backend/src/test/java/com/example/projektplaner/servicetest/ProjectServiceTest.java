package com.example.projektplaner.servicetest;

import com.example.projektplaner.dto.ProjectDto;
import com.example.projektplaner.entities.Project;
import com.example.projektplaner.exception.CustomExceptions;
import com.example.projektplaner.repository.ProjectRepository;
import com.example.projektplaner.repository.UserRepository;
import com.example.projektplaner.repository.MemberRepository;
import com.example.projektplaner.service.ProjectService;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.mockito.Mockito;

import java.util.List;
import java.util.Optional;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.Mockito.*;

/**
 * Unit-Tests für ProjectService.
 * Testet die wichtigsten CRUD-Methoden mit Mockito.
 * 
 * UPDATED: Fixed constructor to include MemberRepository and updated exception expectations.
 */
class ProjectServiceTest {
    private ProjectRepository projectRepository;
    private UserRepository userRepository;
    private MemberRepository memberRepository;
    private ProjectService projectService;

    @BeforeEach
    void setUp() {
        projectRepository = Mockito.mock(ProjectRepository.class);
        userRepository = Mockito.mock(UserRepository.class);
        memberRepository = Mockito.mock(MemberRepository.class);
        projectService = new ProjectService(projectRepository, userRepository);
    }

    /**
     * Testet, dass getAllProjects eine Liste von ProjectDto zurückgibt,
     * die den Daten aus dem Repository entspricht.
     */
    @Test
    void getAllProjects_returnsDtos() {
        Project project = new Project();
        project.setId(1L);
        project.setTitle("Projekt1");
        when(projectRepository.findAll()).thenReturn(List.of(project));
        List<ProjectDto> result = projectService.getAllProjects();
        assertEquals(1, result.size());
        assertEquals("Projekt1", result.get(0).getTitle());
    }

    /**
     * Testet, dass getAllProjects eine leere Liste zurückgibt, wenn keine Projekte vorhanden sind.
     */
    @Test
    void getAllProjects_returnsEmptyList() {
        when(projectRepository.findAll()).thenReturn(List.of());
        List<ProjectDto> result = projectService.getAllProjects();
        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    /**
     * Testet, dass getProjectById ein ProjectDto zurückgibt, wenn das Projekt existiert.
     */
    @Test
    void getProjectById_found() {
        Project project = new Project();
        project.setId(2L);
        project.setTitle("P2");
        when(projectRepository.findById(2L)).thenReturn(Optional.of(project));
        ProjectDto dto = projectService.getProjectById(2L);
        assertNotNull(dto);
        assertEquals("P2", dto.getTitle());
    }

    /**
     * UPDATED: Testet, dass getProjectById ResourceNotFoundException wirft, wenn das Projekt nicht existiert.
     */
    @Test
    void getProjectById_notFound_throwsResourceNotFoundException() {
        when(projectRepository.findById(123L)).thenReturn(Optional.empty());
        assertThrows(CustomExceptions.ResourceNotFoundException.class, 
                     () -> projectService.getProjectById(123L));
    }

    /**
     * Testet, dass createProject das Projekt speichert und ein passendes ProjectDto zurückgibt.
     */
    @Test
    void createProject_savesAndReturnsDto() {
        ProjectDto dto = new ProjectDto();
        dto.setTitle("Neu");
        Project saved = new Project();
        saved.setId(5L);
        saved.setTitle("Neu");
        when(projectRepository.save(any(Project.class))).thenReturn(saved);
        ProjectDto result = projectService.createProject(dto);
        assertEquals(5L, result.getId());
        assertEquals("Neu", result.getTitle());
    }

    /**
     * UPDATED: Testet, dass createProject ValidationException wirft bei leerem Titel.
     */
    @Test
    void createProject_emptyTitle_throwsValidationException() {
        ProjectDto dto = new ProjectDto();
        dto.setTitle(""); // Empty title
        assertThrows(CustomExceptions.ValidationException.class, 
                     () -> projectService.createProject(dto));
    }

    /**
     * UPDATED: Testet, dass deleteProject ResourceNotFoundException wirft, wenn das Projekt nicht existiert.
     */
    @Test
    void deleteProject_notFound_throwsResourceNotFoundException() {
        when(projectRepository.existsById(999L)).thenReturn(false);
        assertThrows(CustomExceptions.ResourceNotFoundException.class, 
                     () -> projectService.deleteProject(999L));
    }

    /**
     * Testet, dass deleteProject erfolgreich löscht, wenn das Projekt existiert.
     */
    @Test
    void deleteProject_success() {
        when(projectRepository.existsById(7L)).thenReturn(true);
        projectService.deleteProject(7L);
        verify(projectRepository).deleteById(7L);
    }
} 