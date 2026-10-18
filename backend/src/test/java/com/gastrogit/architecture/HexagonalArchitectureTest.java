package com.gastrogit.architecture;

import static com.tngtech.archunit.lang.syntax.ArchRuleDefinition.classes;
import static com.tngtech.archunit.lang.syntax.ArchRuleDefinition.noClasses;
import static com.tngtech.archunit.library.Architectures.layeredArchitecture;
import static com.tngtech.archunit.library.dependencies.SlicesRuleDefinition.slices;

import com.tngtech.archunit.core.importer.ImportOption;
import com.tngtech.archunit.junit.AnalyzeClasses;
import com.tngtech.archunit.junit.ArchTest;
import com.tngtech.archunit.lang.ArchRule;

/**
 * Hexagonal + modular-monolith rules (ADR-001). They run on every build and fail CI when broken.
 *
 * <p>Package convention: {@code com.gastrogit.<module>.{domain|application|infrastructure}..}
 */
@AnalyzeClasses(packages = "com.gastrogit", importOptions = ImportOption.DoNotIncludeTests.class)
class HexagonalArchitectureTest {

    private static final String DOMAIN = "com.gastrogit.(*).domain..";
    private static final String APPLICATION = "com.gastrogit.(*).application..";
    private static final String INFRASTRUCTURE = "com.gastrogit.(*).infrastructure..";

    // ---------------------------------------------------------------- layers

    @ArchTest
    static final ArchRule layers_are_respected = layeredArchitecture()
            .consideringOnlyDependenciesInLayers()
            .withOptionalLayers(true)
            .layer("Domain")
            .definedBy("..domain..")
            .layer("Application")
            .definedBy("..application..")
            .layer("Infrastructure")
            .definedBy("..infrastructure..")
            .whereLayer("Infrastructure")
            .mayNotBeAccessedByAnyLayer()
            .whereLayer("Application")
            .mayOnlyBeAccessedByLayers("Infrastructure")
            .whereLayer("Domain")
            .mayOnlyBeAccessedByLayers("Application", "Infrastructure");

    @ArchTest
    static final ArchRule domain_is_pure_java = classes()
            .that()
            .resideInAPackage(DOMAIN)
            .should()
            .onlyDependOnClassesThat()
            .resideInAnyPackage("java..", "lombok..", "com.gastrogit..domain..")
            .as("Domain must be pure Java (only java.*, Lombok and other domain packages)");

    @ArchTest
    static final ArchRule application_is_framework_light = noClasses()
            .that()
            .resideInAPackage(APPLICATION)
            .should()
            .dependOnClassesThat()
            .resideInAnyPackage(
                    "jakarta.persistence..",
                    "org.hibernate..",
                    "org.springframework.web..",
                    "org.springframework.data..",
                    "com.fasterxml.jackson..",
                    "tools.jackson..",
                    INFRASTRUCTURE)
            .as("Application must not know about persistence, web or serialisation details");

    // ---------------------------------------------------------------- ports & services

    @ArchTest
    static final ArchRule incoming_ports_are_interfaces_named_port = classes()
            .that()
            .resideInAPackage("com.gastrogit.(*).application.port.in..")
            .and()
            .areTopLevelClasses()
            .should()
            .beInterfaces()
            .andShould()
            .haveSimpleNameEndingWith("Port");

    @ArchTest
    static final ArchRule outgoing_ports_are_interfaces = classes()
            .that()
            .resideInAPackage("com.gastrogit.(*).application.port.out..")
            .and()
            .areTopLevelClasses()
            .should()
            .beInterfaces();

    @ArchTest
    static final ArchRule outgoing_ports_are_named_repository_or_port = classes()
            .that()
            .resideInAPackage("com.gastrogit.(*).application.port.out..")
            .and()
            .areTopLevelClasses()
            .should()
            .haveSimpleNameEndingWith("Repository")
            .orShould()
            .haveSimpleNameEndingWith("Port");

    @ArchTest
    static final ArchRule services_are_only_reached_through_ports = noClasses()
            .that()
            .resideOutsideOfPackage("com.gastrogit.(*).application.service..")
            .should()
            .dependOnClassesThat()
            .resideInAPackage("com.gastrogit.(*).application.service..")
            .as("Use-case services are reached only through incoming ports");

    // ---------------------------------------------------------------- modules

    @ArchTest
    static final ArchRule modules_are_free_of_cycles =
            slices().matching("com.gastrogit.(*)..").should().beFreeOfCycles();

    @ArchTest
    static final ArchRule module_adapters_are_independent =
            slices().matching(INFRASTRUCTURE).should().notDependOnEachOther();
}
