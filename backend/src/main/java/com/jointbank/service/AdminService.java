package com.jointbank.service;

import com.jointbank.dto.CreateOrganizationRequest;
import com.jointbank.dto.OrganizationResponse;
import com.jointbank.dto.UpdateOrganizationRequest;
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
        return toResponse(getOrganizationOrThrow(id));
    }

    public OrganizationResponse updateOrganization(UUID id, UpdateOrganizationRequest request) {
        Organization org = getOrganizationOrThrow(id);
        org.setName(request.getName());
        org.setDescription(request.getDescription());
        org.setRegistrationNumber(request.getRegistrationNumber());
        return toResponse(organizationRepository.save(org));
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

    private Organization getOrganizationOrThrow(UUID id) {
        return organizationRepository.findById(id)
            .orElseThrow(() -> new ResourceNotFoundException("Organization not found: " + id));
    }
}
