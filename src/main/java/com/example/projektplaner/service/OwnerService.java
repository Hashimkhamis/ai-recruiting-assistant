package com.example.projektplaner.service;

import com.example.projektplaner.dto.OwnerDto;
import com.example.projektplaner.entities.Owner;
import com.example.projektplaner.repository.OwnerRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.util.List;
import java.util.Optional;
import java.util.stream.Collectors;

@Service
public class OwnerService {

    private final OwnerRepository ownerRepository;

    @Autowired
    public OwnerService(OwnerRepository ownerRepository) {
        this.ownerRepository = ownerRepository;
    }

    public List<OwnerDto> getAllOwners() {
        return ownerRepository.findAll().stream()
                .map(this::convertToDto)
                .collect(Collectors.toList());
    }

    public OwnerDto getOwnerById(Long id) {
        Optional<Owner> optionalOwner = ownerRepository.findById(id);
        return optionalOwner.map(this::convertToDto).orElse(null);
    }

    public OwnerDto createOwner(OwnerDto dto) {
        Owner owner = convertToEntity(dto);
        Owner savedOwner = ownerRepository.save(owner);
        return convertToDto(savedOwner);
    }

    public void deleteOwner(Long id) {
        ownerRepository.deleteById(id);
    }

    private OwnerDto convertToDto(Owner owner) {
        OwnerDto dto = new OwnerDto();
        dto.setId(owner.getId());
        dto.setVorname(owner.getVorname());
        dto.setNachname(owner.getNachname());
        dto.setEmail(owner.getEmail());
        // add other field mappings if needed
        return dto;
    }

    private Owner convertToEntity(OwnerDto dto) {
        Owner owner = new Owner();
        owner.setId(dto.getId());
        owner.setVorname(dto.getVorname());
        owner.setNachname(dto.getNachname());
        owner.setEmail(dto.getEmail());
        // add other field mappings if needed
        return owner;
    }
}