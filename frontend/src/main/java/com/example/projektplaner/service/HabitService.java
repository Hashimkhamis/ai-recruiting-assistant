package com.example.projektplaner.service;

import com.example.projektplaner.dto.HabitDto;
import com.example.projektplaner.entities.Habit;
import com.example.projektplaner.repository.HabitRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.util.List;
import java.util.Optional;
import java.util.stream.Collectors;

@Service
public class HabitService {

    private final HabitRepository habitRepository;

    @Autowired
    public HabitService(HabitRepository habitRepository) {
        this.habitRepository = habitRepository;
    }

    public List<HabitDto> getAllHabits() {
        return habitRepository.findAll().stream()
                .map(this::convertToDto)
                .collect(Collectors.toList());
    }

    public HabitDto getHabitById(Long id) {
        Optional<Habit> optionalHabit = habitRepository.findById(id);
        return optionalHabit.map(this::convertToDto).orElse(null);
    }

    public HabitDto createHabit(HabitDto dto) {
        Habit habit = convertToEntity(dto);
        Habit savedHabit = habitRepository.save(habit);
        return convertToDto(savedHabit);
    }

    public void deleteHabit(Long id) {
        habitRepository.deleteById(id);
    }

    private HabitDto convertToDto(Habit habit) {
        HabitDto dto = new HabitDto();
        dto.setId(habit.getId());
        dto.setTitle(habit.getTitle());
        dto.setDescription(habit.getDescription());
        // add additional mappings as needed
        return dto;
    }

    private Habit convertToEntity(HabitDto dto) {
        Habit habit = new Habit();
        habit.setId(dto.getId());
        habit.setTitle(dto.getTitle());
        habit.setDescription(dto.getDescription());
        // add additional mappings as needed
        return habit;
    }
}