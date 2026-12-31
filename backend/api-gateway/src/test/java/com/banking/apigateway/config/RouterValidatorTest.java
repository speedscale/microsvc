package com.banking.apigateway.config;

import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.ValueSource;
import org.springframework.http.HttpMethod;
import org.springframework.mock.http.server.reactive.MockServerHttpRequest;

import java.net.URI;

import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertTrue;

class RouterValidatorTest {

    private final RouterValidator routerValidator = new RouterValidator();

    @ParameterizedTest
    @ValueSource(strings = {
            "/api/users/register",
            "/api/users/login",
            "/api/users/check-username",
            "/api/users/check-email",
            "/api/users/check-username?username=demo",
            "/api/users/check-email?email=demo%40example.com"
    })
    void openRoutesDoNotRequireAuthentication(String uri) {
        assertFalse(requiresAuthentication(uri));
    }

    @ParameterizedTest
    @ValueSource(strings = {
            "/api/users/register/",
            "/api/users/login/",
            "/api/users/check-username/?username=demo",
            "/api/users/check-email/?email=demo%40example.com",
            "/api/users/log%69n",
            "/api/users/check%2Dusername?username=demo"
    })
    void equivalentFormsOfOpenRoutesDoNotRequireAuthentication(String uri) {
        assertFalse(requiresAuthentication(uri));
    }

    @ParameterizedTest
    @ValueSource(strings = {
            "/api/accounts",
            "/api/transactions/create",
            "/api/users/profile",
            "/api/users/profile/",
            "/api/users/profile?next=/api/users/login",
            "/api/users/login-history",
            "/api/users/login/history",
            "/api/users/login%2Fhistory",
            "/api/users/login//",
            "/api/accounts/api/users/login",
            "/api/accounts/api/users/login/",
            "/api/accounts/api%2Fusers%2Flogin"
    })
    void otherRoutesRequireAuthentication(String uri) {
        assertTrue(requiresAuthentication(uri));
    }

    private boolean requiresAuthentication(String uri) {
        return routerValidator.requiresAuthentication.test(
                MockServerHttpRequest.method(HttpMethod.GET, URI.create(uri)).build());
    }
}
