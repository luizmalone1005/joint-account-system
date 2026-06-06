package com.jointbank.controller;

import com.jointbank.dto.SignatoryDTO;
import com.jointbank.dto.UpdateUserRequest;
import com.jointbank.dto.UserResponse;
import com.jointbank.entity.User;
import com.jointbank.enums.UserRole;
import com.jointbank.exception.BusinessRuleException;
import com.jointbank.exception.ResourceNotFoundException;
import com.jointbank.repository.UserRepository;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.UUID;
import java.util.stream.Collectors;

@RestController
@RequestMapping("/api/users")
@RequiredArgsConstructor
public class UserController {

    private final UserRepository userRepository;

    /** GET /api/users/me — Current authenticated user profile */
    @GetMapping("/me")
    public ResponseEntity<UserResponse> getCurrentUser(@AuthenticationPrincipal User currentUser) {
        return ResponseEntity.ok(toUserResponse(currentUser));
    }

    /** GET /api/users — All users (for banker admin) */
    @GetMapping
    @PreAuthorize("hasRole('BANKER')")
    public ResponseEntity<List<UserResponse>> getUsers() {
        return ResponseEntity.ok(userRepository.findAll()
            .stream().map(this::toUserResponse).collect(Collectors.toList()));
    }

    /** GET /api/users/{id} */
    @GetMapping("/{id}")
    @PreAuthorize("hasRole('BANKER')")
    public ResponseEntity<UserResponse> getUser(@PathVariable UUID id) {
        return ResponseEntity.ok(toUserResponse(getUserOrThrow(id)));
    }

    /** PUT /api/users/{id} */
    @PutMapping("/{id}")
    @PreAuthorize("hasRole('BANKER')")
    public ResponseEntity<UserResponse> updateUser(
        @PathVariable UUID id,
        @Valid @RequestBody UpdateUserRequest request
    ) {
        User user = getUserOrThrow(id);
        userRepository.findByEmail(request.getEmail()).ifPresent(existing -> {
            if (!existing.getId().equals(id)) {
                throw new BusinessRuleException("Email already registered: " + request.getEmail());
            }
        });

        user.setFullName(request.getFullName());
        user.setEmail(request.getEmail());
        user.setPhoneNumber(request.getPhoneNumber());
        return ResponseEntity.ok(toUserResponse(userRepository.save(user)));
    }

    /** PATCH /api/users/{id}/enabled?enabled=false */
    @PatchMapping("/{id}/enabled")
    @PreAuthorize("hasRole('BANKER')")
    public ResponseEntity<UserResponse> updateEnabled(
        @PathVariable UUID id,
        @RequestParam boolean enabled
    ) {
        User user = getUserOrThrow(id);
        user.setEnabled(enabled);
        return ResponseEntity.ok(toUserResponse(userRepository.save(user)));
    }

    /** GET /api/users/signatories — All signatories (for account creation) */
    @GetMapping("/signatories")
    @PreAuthorize("hasRole('BANKER')")
    public ResponseEntity<List<SignatoryDTO>> getSignatories() {
        List<SignatoryDTO> dtos = userRepository.findByRole(UserRole.SIGNATORY)
            .stream().map(this::toDTO).collect(Collectors.toList());
        return ResponseEntity.ok(dtos);
    }

    private SignatoryDTO toDTO(User user) {
        SignatoryDTO dto = new SignatoryDTO();
        dto.setId(user.getId());
        dto.setFullName(user.getFullName());
        dto.setEmail(user.getEmail());
        dto.setPhoneNumber(user.getPhoneNumber());
        return dto;
    }

    private UserResponse toUserResponse(User user) {
        UserResponse dto = new UserResponse();
        dto.setId(user.getId());
        dto.setFullName(user.getFullName());
        dto.setEmail(user.getEmail());
        dto.setPhoneNumber(user.getPhoneNumber());
        dto.setRole(user.getRole());
        dto.setEnabled(user.isEnabled());
        dto.setCreatedAt(user.getCreatedAt());
        return dto;
    }

    private User getUserOrThrow(UUID id) {
        return userRepository.findById(id)
            .orElseThrow(() -> new ResourceNotFoundException("User not found: " + id));
    }
}
