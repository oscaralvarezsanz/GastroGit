package com.gastrogit.identity.infrastructure.in.web;

import static org.assertj.core.api.Assertions.assertThat;

import com.gastrogit.api.generated.model.WebRefreshRequest;
import java.time.Duration;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.ValueSource;
import org.springframework.http.ResponseCookie;

class RefreshTokenCookieHelperTest {

    private RefreshTokenCookieHelper helper;

    @BeforeEach
    void setUp() {
        helper = new RefreshTokenCookieHelper();
    }

    @Test
    @DisplayName("Creates cookie with 30-day Max-Age, HttpOnly, SameSite=Strict, and path /api/v1/auth")
    void createsValidCookie() {
        ResponseCookie cookie = helper.createCookie("test_token_123", false);

        assertThat(cookie.getName()).isEqualTo("gastrogit_refresh_token");
        assertThat(cookie.getValue()).isEqualTo("test_token_123");
        assertThat(cookie.getPath()).isEqualTo("/api/v1/auth");
        assertThat(cookie.getMaxAge()).isEqualTo(Duration.ofDays(30));
        assertThat(cookie.isHttpOnly()).isTrue();
        assertThat(cookie.isSecure()).isFalse();
        assertThat(cookie.getSameSite()).isEqualTo("Strict");
    }

    @Test
    @DisplayName("Creates cookie with secure flag enabled when secure=true")
    void createsSecureCookie() {
        ResponseCookie cookie = helper.createCookie("test_token_123", true);
        assertThat(cookie.isSecure()).isTrue();
    }

    @ParameterizedTest
    @ValueSource(booleans = {true, false})
    @DisplayName("Creates clear cookie with Max-Age 0 and empty value")
    void createsClearCookie(boolean secure) {
        ResponseCookie clearCookie = helper.createClearCookie(secure);

        assertThat(clearCookie.getName()).isEqualTo("gastrogit_refresh_token");
        assertThat(clearCookie.getValue()).isEmpty();
        assertThat(clearCookie.getMaxAge()).isEqualTo(Duration.ZERO);
        assertThat(clearCookie.isHttpOnly()).isTrue();
        assertThat(clearCookie.getSameSite()).isEqualTo("Strict");
        assertThat(clearCookie.isSecure()).isEqualTo(secure);
    }

    @Test
    @DisplayName("resolveRefreshToken prioritizes request body over cookie")
    void prioritizesRequestBody() {
        WebRefreshRequest body = new WebRefreshRequest().refreshToken("  body_token  ");
        String resolved = helper.resolveRefreshToken("cookie_token", body);

        assertThat(resolved).isEqualTo("body_token");
    }

    @Test
    @DisplayName("resolveRefreshToken falls back to cookie when body is null or empty")
    void fallsBackToCookie() {
        String resolved1 = helper.resolveRefreshToken("  cookie_token  ", null);
        assertThat(resolved1).isEqualTo("cookie_token");

        WebRefreshRequest emptyBody = new WebRefreshRequest().refreshToken("   ");
        String resolved2 = helper.resolveRefreshToken("cookie_token_2", emptyBody);
        assertThat(resolved2).isEqualTo("cookie_token_2");
    }

    @Test
    @DisplayName("resolveRefreshToken returns null when both body and cookie are missing or blank")
    void returnsNullWhenMissing() {
        assertThat(helper.resolveRefreshToken(null, null)).isNull();
        assertThat(helper.resolveRefreshToken("   ", null)).isNull();
        assertThat(helper.resolveRefreshToken(null, new WebRefreshRequest())).isNull();
        assertThat(helper.resolveRefreshToken("   ", new WebRefreshRequest().refreshToken("   ")))
                .isNull();
    }

    @Test
    @DisplayName("createCookie honors explicit SameSite value such as None")
    void createsCookieWithExplicitSameSite() {
        ResponseCookie cookie = helper.createCookie("test_token_123", true, "None");

        assertThat(cookie.isSecure()).isTrue();
        assertThat(cookie.getSameSite()).isEqualTo("None");
    }

    @Test
    @DisplayName("createClearCookie honors explicit SameSite value such as None")
    void createsClearCookieWithExplicitSameSite() {
        ResponseCookie clearCookie = helper.createClearCookie(true, "None");

        assertThat(clearCookie.isSecure()).isTrue();
        assertThat(clearCookie.getMaxAge()).isEqualTo(Duration.ZERO);
        assertThat(clearCookie.getSameSite()).isEqualTo("None");
    }

    @Test
    @DisplayName("falls back to SameSite=Strict when sameSite is null or blank")
    void fallsBackToStrictWhenSameSiteBlank() {
        assertThat(helper.createCookie("test_token_123", false, null).getSameSite())
                .isEqualTo("Strict");
        assertThat(helper.createCookie("test_token_123", false, "   ").getSameSite())
                .isEqualTo("Strict");
        assertThat(helper.createClearCookie(false, null).getSameSite()).isEqualTo("Strict");
    }
}
