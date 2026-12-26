package com.gastrogit.identity.application.service;

import com.gastrogit.identity.application.port.in.GetClientPolicyPort;
import com.gastrogit.identity.domain.model.ClientPolicy;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;

@Service
public class ClientPolicyApplicationService implements GetClientPolicyPort {

    private final ClientPolicy clientPolicy;

    public ClientPolicyApplicationService(
            @Value("${gastrogit.client-policy.api-version:1.0.0}") String apiVersion,
            @Value("${gastrogit.client-policy.min-supported-app-version:0.0.1}") String minSupportedAppVersion,
            @Value("${gastrogit.client-policy.latest-app-version:1.0.0}") String latestAppVersion,
            @Value("${gastrogit.media.enabled:false}") boolean mediaEnabled) {
        this.clientPolicy = new ClientPolicy(apiVersion, minSupportedAppVersion, latestAppVersion, mediaEnabled);
    }

    @Override
    public ClientPolicy getClientPolicy() {
        return clientPolicy;
    }
}
