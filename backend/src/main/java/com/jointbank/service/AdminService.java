package com.jointbank.service;

import com.jointbank.dto.CreateOrganizationRequest;
import com.jointbank.dto.OrganizationResponse;
import com.jointbank.entity.Organization;
import com.jointbank.exception.ResourceNotFoundException;
import com.jointbank.repository.OrganizationRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

import java.util.List;
import java.util.UUID;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
public class AdminService {

    private final OrganizationRepository organizationRepository;

    public List<OrganizationResponse> getAllOrganizations() {
        return organizationRepository.findAll().stream()
            .map(this::toResponse)
            .collect(Collectors.toList());
    }

    public OrganizationResponse createOrganization(CreateOrganizationRequest request) {
        Organization org = Organization.builder()
            .name(request.getName())
            .description(request.getDescription())
            .registrationNumber(request.getRegistrationNumber())
            .build();
        return toResponse(organizationRepository.save(org));
    }

    public OrganizationResponse getOrganizationById(UUID id) {
        return toResponse(organizationRepository.findById(id)
            .orElseThrow(() -> new ResourceNotFoundException("Organization not found: " + id)));
    }

    private OrganizationResponse toResponse(Organization org) {
        OrganizationResponse dto = new OrganizationResponse();
        dto.setId(org.getId());
        dto.setName(org.getName());
        dto.setDescription(org.getDescription());
        dto.setRegistrationNumber(org.getRegistrationNumber());
        dto.setAccountCount(org.getAccounts() != null ? org.getAccounts().size() : 0);
        dto.setCreatedAt(org.getCreatedAt());
        return dto;
    }
}
