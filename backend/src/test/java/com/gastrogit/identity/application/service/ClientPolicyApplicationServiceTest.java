package com.gastrogit.identity.application.service;

import static org.assertj.core.api.Assertions.assertThat;

import com.gastrogit.identity.domain.model.ClientPolicy;
import org.junit.jupiter.api.Test;

class ClientPolicyApplicationServiceTest {

    @Test
    void shouldExposeMediaEnabledFlagFromConfiguration() {
        ClientPolicyApplicationService enabledService =
                new ClientPolicyApplicationService("1.0.0", "0.5.0", "1.2.0", true);
        ClientPolicyApplicationService disabledService =
                new ClientPolicyApplicationService("1.0.0", "0.5.0", "1.2.0", false);

        ClientPolicy enabledPolicy = enabledService.getClientPolicy();
        ClientPolicy disabledPolicy = disabledService.getClientPolicy();

        assertThat(enabledPolicy.getApiVersion()).isEqualTo("1.0.0");
        assertThat(enabledPolicy.getMinSupportedAppVersion()).isEqualTo("0.5.0");
        assertThat(enabledPolicy.getLatestAppVersion()).isEqualTo("1.2.0");
        assertThat(enabledPolicy.isMediaEnabled()).isTrue();
        assertThat(disabledPolicy.isMediaEnabled()).isFalse();
    }

    @Test
    void shouldDefaultMediaEnabledToFalseInThreeArgConstructor() {
        ClientPolicy policy = new ClientPolicy("1.0.0", "0.5.0", "1.2.0");

        assertThat(policy.isMediaEnabled()).isFalse();
    }
}
