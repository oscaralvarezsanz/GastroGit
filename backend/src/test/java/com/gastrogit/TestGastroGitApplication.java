package com.gastrogit;

import org.springframework.boot.SpringApplication;

/**
 * Runs the backend locally against a throw-away Testcontainers PostgreSQL. You don't need docker compose for this.
 * Start it from the IDE or with {@code ./mvnw spring-boot:test-run}.
 */
public class TestGastroGitApplication {

    public static void main(String[] args) {
        SpringApplication.from(GastroGitApplication::main)
                .with(TestcontainersConfiguration.class)
                .run(args);
    }
}
