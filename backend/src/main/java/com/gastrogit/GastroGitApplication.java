package com.gastrogit;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;

/**
 * GastroGit backend entry point.
 *
 * <p>Modular monolith: every bounded context lives in {@code com.gastrogit.<module>} and is split into
 * {@code domain}, {@code application} and {@code infrastructure} packages. The rules are enforced by
 * the ArchUnit tests in {@code com.gastrogit.architecture}.
 */
@SpringBootApplication
public class GastroGitApplication {

    public static void main(String[] args) {
        SpringApplication.run(GastroGitApplication.class, args);
    }
}
