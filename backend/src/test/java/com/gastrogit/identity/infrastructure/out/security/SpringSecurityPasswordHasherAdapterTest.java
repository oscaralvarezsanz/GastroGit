package com.gastrogit.identity.infrastructure.out.security;

import static org.assertj.core.api.Assertions.assertThat;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;

class SpringSecurityPasswordHasherAdapterTest {

    private SpringSecurityPasswordHasherAdapter adapter;

    @BeforeEach
    void setUp() {
        adapter = new SpringSecurityPasswordHasherAdapter(new BCryptPasswordEncoder());
    }

    @Test
    @DisplayName("Hashes raw password and matches correctly")
    void hashesAndMatchesPassword() {
        String rawPassword = "CarbonaraSecret123!";
        String hash = adapter.hash(rawPassword);

        assertThat(hash).isNotBlank();
        assertThat(hash).isNotEqualTo(rawPassword);
        assertThat(adapter.matches(rawPassword, hash)).isTrue();
        assertThat(adapter.matches("WrongPassword123!", hash)).isFalse();
    }
}
