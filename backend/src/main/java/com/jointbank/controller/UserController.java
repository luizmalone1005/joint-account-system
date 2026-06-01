package com.jointbank.controller;

import com.jointbank.dto.SignatoryDTO;
import com.jointbank.entity.User;
import com.jointbank.enums.UserRole;
import com.jointbank.repository.UserRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.stream.Collectors;

@RestController
@RequestMapping("/api/users")
@RequiredArgsConstructor
public class UserController {

    private final UserRepository userRepository;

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
}
