package com.gastrogit.identity.infrastructure.in.error;

import com.gastrogit.identity.domain.exception.AuthenticationFailedException;
import com.gastrogit.identity.domain.exception.DuplicateHandleException;
import com.gastrogit.identity.domain.exception.InvalidUserException;
import com.gastrogit.identity.domain.exception.TokenCompromisedException;
import com.gastrogit.identity.domain.exception.UserNotFoundException;
import jakarta.validation.Valid;
import jakarta.validation.constraints.NotBlank;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/test/identity")
public class IdentityTestController {

    public record TestPayload(@NotBlank String handle) {}

    @GetMapping("/throw")
    public void throwError(@RequestParam String type) {
        switch (type) {
            case "invalid-user" -> throw new InvalidUserException("Invalid user handle format");
            case "auth-failed" -> throw new AuthenticationFailedException("Invalid handle or password");
            case "token-compromised" -> throw new TokenCompromisedException("Refresh token reuse detected");
            case "user-not-found" -> throw new UserNotFoundException("User 'oscar' not found");
            case "duplicate-handle" -> throw new DuplicateHandleException("Handle 'oscar' already exists");
            default -> throw new IllegalArgumentException("Unknown type: " + type);
        }
    }

    @PostMapping("/validate")
    public void validate(@Valid @RequestBody TestPayload payload) {}
}
