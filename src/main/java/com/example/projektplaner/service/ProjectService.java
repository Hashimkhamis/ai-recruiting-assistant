package com.example.projektplaner.service;

import org.springframework.stereotype.Service;
import com.example.projektplaner.dto.ProjectDto;
import java.util.List;
import com.example.projektplaner.repository.ProjectRepository;
import org.springframework.beans.factory.annotation.Autowired;

@Service
public class ProjectService {
    @Autowired
    private ProjectRepository projectRepository;

    public List<ProjectDto> getAllProjects() { return null; }
    public ProjectDto getProjectById(int id) { return null; }
    public ProjectDto createProject(ProjectDto dto) { return null; }
    public ProjectDto addUser(int id, ProjectDto dto) { return null; }
    public void removeUser(int id, int uid) {}
    public void deleteProject(int id) {
        projectRepository.deleteById(id);
    }
} 