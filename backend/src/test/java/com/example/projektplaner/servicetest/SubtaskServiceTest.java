package com.example.projektplaner.servicetest;

import com.example.projektplaner.dto.SubtaskDto;
import com.example.projektplaner.entities.Subtask;
import com.example.projektplaner.repository.SubtaskRepository;
import com.example.projektplaner.service.SubtaskService;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.mockito.Mockito;

import java.util.List;
import java.util.Optional;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.Mockito.*;

/**
 * Unit-Tests für SubtaskService.
 * Testet die wichtigsten CRUD-Methoden mit Mockito.
 */
class SubtaskServiceTest {
    private SubtaskRepository subtaskRepository;
    private SubtaskService subtaskService;

    @BeforeEach
    void setUp() {
        subtaskRepository = Mockito.mock(SubtaskRepository.class);
        subtaskService = new SubtaskService(subtaskRepository);
    }

    /**
     * Testet, dass getAllSubtasks eine Liste von SubtaskDto zurückgibt,
     * die den Daten aus dem Repository entspricht.
     */
    @Test
    void getAllSubtasks_returnsDtos() {
        Subtask subtask = new Subtask();
        subtask.setId(1L);
        subtask.setTitle("S1");
        when(subtaskRepository.findAll()).thenReturn(List.of(subtask));
        List<SubtaskDto> result = subtaskService.getAllSubtasks();
        assertEquals(1, result.size());
        assertEquals("S1", result.get(0).getTitle());
    }

    /**
     * Testet, dass getAllSubtasks eine leere Liste zurückgibt, wenn keine Subtasks vorhanden sind.
     */
    @Test
    void getAllSubtasks_returnsEmptyList() {
        when(subtaskRepository.findAll()).thenReturn(List.of());
        List<SubtaskDto> result = subtaskService.getAllSubtasks();
        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    /**
     * Testet, dass getSubtaskById ein SubtaskDto zurückgibt, wenn das Subtask existiert.
     */
    @Test
    void getSubtaskById_found() {
        Subtask subtask = new Subtask();
        subtask.setId(2L);
        subtask.setTitle("S2");
        when(subtaskRepository.findById(2L)).thenReturn(Optional.of(subtask));
        SubtaskDto dto = subtaskService.getSubtaskById(2L);
        assertNotNull(dto);
        assertEquals("S2", dto.getTitle());
    }

    /**
     * Testet, dass getSubtaskById null zurückgibt, wenn das Subtask nicht existiert.
     */
    @Test
    void getSubtaskById_notFound_returnsNull() {
        when(subtaskRepository.findById(123L)).thenReturn(Optional.empty());
        assertNull(subtaskService.getSubtaskById(123L));
    }

    /**
     * Testet, dass createSubtask das Subtask speichert und ein passendes SubtaskDto zurückgibt.
     */
    @Test
    void createSubtask_savesAndReturnsDto() {
        SubtaskDto dto = new SubtaskDto();
        dto.setTitle("Neu");
        Subtask saved = new Subtask();
        saved.setId(5L);
        saved.setTitle("Neu");
        when(subtaskRepository.save(any(Subtask.class))).thenReturn(saved);
        SubtaskDto result = subtaskService.createSubtask(dto);
        assertEquals(5L, result.getId());
        assertEquals("Neu", result.getTitle());
    }

    /**
     * Testet, dass deleteSubtask die Methode deleteById des Repositories aufruft.
     */
    @Test
    void deleteSubtask_delegatesToRepo() {
        subtaskService.deleteSubtask(7L);
        verify(subtaskRepository).deleteById(7L);
    }

    /**
     * Testet, dass deleteSubtask eine Exception wirft, wenn das Subtask nicht existiert.
     */
    @Test
    void deleteSubtask_notFound_throwsException() {
        doThrow(new RuntimeException("Subtask nicht gefunden")).when(subtaskRepository).deleteById(999L);
        assertThrows(RuntimeException.class, () -> subtaskService.deleteSubtask(999L));
    }
} 