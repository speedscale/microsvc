package com.banking.apigateway.config;

import org.springframework.http.server.reactive.ServerHttpRequest;
import org.springframework.stereotype.Component;

import java.util.List;
import java.util.function.Predicate;

@Component
public class RouterValidator {

    public static final List<String> openApiEndpoints = List.of(
            "/api/users/register",
            "/api/users/login",
            "/api/users/check-username",
            "/api/users/check-email"
    );

    public Predicate<ServerHttpRequest> requiresAuthentication =
            request -> !openApiEndpoints.contains(withoutTrailingSlash(request.getURI().getPath()));

    private static String withoutTrailingSlash(String path) {
        return path.endsWith("/") ? path.substring(0, path.length() - 1) : path;
    }
}
