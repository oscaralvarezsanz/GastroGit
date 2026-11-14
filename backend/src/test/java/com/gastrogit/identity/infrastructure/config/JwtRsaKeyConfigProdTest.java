package com.gastrogit.identity.infrastructure.config;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

import com.nimbusds.jose.jwk.RSAKey;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;

class JwtRsaKeyConfigProdTest {

    private final JwtRsaKeyConfig config = new JwtRsaKeyConfig();

    @Test
    @DisplayName("throws IllegalStateException when allowEphemeralKeyGeneration is false and keys are blank")
    void failsFastInProdWhenRsaKeysMissing() {
        JwtProperties properties = new JwtProperties("gastrogit-prod-1", "", "", false, true);

        assertThatThrownBy(() -> config.rsaKey(properties))
                .isInstanceOf(IllegalStateException.class)
                .hasMessageContaining("GASTROGIT_JWT_PUBLIC_KEY")
                .hasMessageContaining("GASTROGIT_JWT_PRIVATE_KEY");
    }

    @Test
    @DisplayName("generates ephemeral RSA key when allowEphemeralKeyGeneration is true")
    void generatesEphemeralKeyWhenAllowed() {
        JwtProperties properties = new JwtProperties("gastrogit-dev-1", "", "", true, false);

        RSAKey rsaKey = config.rsaKey(properties);
        assertThat(rsaKey).isNotNull();
        assertThat(rsaKey.getKeyID()).isEqualTo("gastrogit-dev-1");
    }
}
