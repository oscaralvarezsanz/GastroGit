package com.gastrogit.identity.infrastructure.config;

import static org.assertj.core.api.Assertions.assertThat;

import java.util.UUID;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.slf4j.MDC;
import org.springframework.mock.web.MockFilterChain;
import org.springframework.mock.web.MockHttpServletRequest;
import org.springframework.mock.web.MockHttpServletResponse;

class RequestCorrelationFilterTest {

    private final RequestCorrelationFilter filter = new RequestCorrelationFilter();

    @Test
    @DisplayName("echoes valid incoming X-Request-Id, binds MDC during request, and cleans up after")
    void echoesValidRequestIdAndCleansMdc() throws Exception {
        MockHttpServletRequest request = new MockHttpServletRequest("GET", "/api/v1/meta/client-policy");
        request.addHeader(RequestCorrelationFilter.HEADER_NAME, "test-req-123");
        MockHttpServletResponse response = new MockHttpServletResponse();

        StringBuilder observedMdc = new StringBuilder();
        MockFilterChain chain = new MockFilterChain() {
            @Override
            public void doFilter(jakarta.servlet.ServletRequest req, jakarta.servlet.ServletResponse res)
                    throws java.io.IOException, jakarta.servlet.ServletException {
                observedMdc.append(MDC.get(RequestCorrelationFilter.MDC_KEY));
                super.doFilter(req, res);
            }
        };

        filter.doFilter(request, response, chain);

        assertThat(response.getHeader(RequestCorrelationFilter.HEADER_NAME)).isEqualTo("test-req-123");
        assertThat(observedMdc.toString()).isEqualTo("test-req-123");
        assertThat(MDC.get(RequestCorrelationFilter.MDC_KEY)).isNull();
    }

    @Test
    @DisplayName("generates UUID when X-Request-Id is missing or invalid")
    void generatesUuidWhenMissingOrInvalid() throws Exception {
        MockHttpServletRequest missingRequest = new MockHttpServletRequest("GET", "/api/v1/meta/client-policy");
        MockHttpServletResponse missingResponse = new MockHttpServletResponse();
        filter.doFilter(missingRequest, missingResponse, new MockFilterChain());

        String generated = missingResponse.getHeader(RequestCorrelationFilter.HEADER_NAME);
        assertThat(generated).isNotBlank();
        assertThat(UUID.fromString(generated)).isNotNull();

        MockHttpServletRequest invalidRequest = new MockHttpServletRequest("GET", "/api/v1/meta/client-policy");
        invalidRequest.addHeader(RequestCorrelationFilter.HEADER_NAME, "invalid header with spaces!");
        MockHttpServletResponse invalidResponse = new MockHttpServletResponse();
        filter.doFilter(invalidRequest, invalidResponse, new MockFilterChain());

        String regenerated = invalidResponse.getHeader(RequestCorrelationFilter.HEADER_NAME);
        assertThat(regenerated).isNotEqualTo("invalid header with spaces!");
        assertThat(UUID.fromString(regenerated)).isNotNull();
    }
}
