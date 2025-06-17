package com.example.projektplaner.service;

import com.example.projektplaner.dto.SubtaskDto;
import com.example.projektplaner.entities.Subtask;
import com.example.projektplaner.repository.SubtaskRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.util.List;
import java.util.Optional;
import java.util.stream.Collectors;

@Service
public class SubtaskService {

    private final SubtaskRepository subtaskRepository;

    @Autowired
    public SubtaskService(SubtaskRepository subtaskRepository) {
        this.subtaskRepository = subtaskRepository;
    }

    public List<SubtaskDto> getAllSubtasks() {
        return subtaskRepository.findAll().stream()
                .map(this::convertToDto)
                .collect(Collectors.toList());
    }

    public SubtaskDto getSubtaskById(Long id) {
        Optional<Subtask> optionalSubtask = subtaskRepository.findById(id);
        return optionalSubtask.map(this::convertToDto).orElse(null);
    }

    public SubtaskDto createSubtask(SubtaskDto dto) {
        Subtask subtask = convertToEntity(dto);
        Subtask savedSubtask = subtaskRepository.save(subtask);
        return convertToDto(savedSubtask);
    }

    public void deleteSubtask(Long id) {
        subtaskRepository.deleteById(id);
    }

    private SubtaskDto convertToDto(Subtask subtask) {
        SubtaskDto dto = new SubtaskDto();
        dto.setId(subtask.getId());
        dto.setTitle(subtask.getTitle());
        dto.setDescription(subtask.getDescription());
        // add other mappings if needed
        return dto;
    }

    private Subtask convertToEntity(SubtaskDto dto) {
        Subtask subtask = new Subtask();
        subtask.setId(dto.getId());
        subtask.setTitle(dto.getTitle());
        subtask.setDescription(dto.getDescription());
        // add other mappings if needed
        return subtask;
    }
}