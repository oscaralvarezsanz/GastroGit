package com.gastrogit.discovery.infrastructure.config;

import com.gastrogit.identity.application.port.in.GetUserProfilePort;
import com.gastrogit.identity.application.port.in.RegisterUserPort;
import com.gastrogit.identity.application.port.in.RegisterUserPort.RegisterCommand;
import com.gastrogit.identity.domain.exception.UserNotFoundException;
import com.gastrogit.identity.domain.model.User;
import com.gastrogit.kitchen.domain.model.CookingMetadata;
import com.gastrogit.kitchen.domain.model.CookingStep;
import com.gastrogit.kitchen.domain.model.Difficulty;
import com.gastrogit.kitchen.domain.model.IngredientSlug;
import com.gastrogit.kitchen.domain.model.Quantity;
import com.gastrogit.kitchen.domain.model.RecipeIngredient;
import com.gastrogit.kitchen.domain.model.RecipeSnapshot;
import com.gastrogit.kitchen.domain.model.StepId;
import com.gastrogit.kitchen.domain.model.Temperature;
import com.gastrogit.kitchen.domain.model.Unit;
import com.gastrogit.versioning.application.port.in.CreateBranchPort;
import com.gastrogit.versioning.application.port.in.CreateCommitPort;
import com.gastrogit.versioning.application.port.in.CreateCommitPort.CreateCommitCommand;
import com.gastrogit.versioning.application.port.in.CreateRecipePort;
import com.gastrogit.versioning.application.port.in.CreateRecipePort.CreateRecipeCommand;
import com.gastrogit.versioning.application.port.in.CreateRecipePort.RecipeDetailView;
import com.gastrogit.versioning.application.port.in.GetRecipePort;
import com.gastrogit.versioning.domain.exception.RecipeNotFoundException;
import com.gastrogit.versioning.domain.model.RecipeVisibility;
import java.util.List;
import java.util.UUID;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.boot.ApplicationArguments;
import org.springframework.boot.ApplicationRunner;
import org.springframework.stereotype.Component;

@Component
public class CarbonaraShowcaseSeeder implements ApplicationRunner {

    private static final Logger log = LoggerFactory.getLogger(CarbonaraShowcaseSeeder.class);

    private final boolean enabled;
    private final RegisterUserPort registerUserPort;
    private final GetUserProfilePort getUserProfilePort;
    private final CreateRecipePort createRecipePort;
    private final GetRecipePort getRecipePort;
    private final CreateCommitPort createCommitPort;
    private final CreateBranchPort createBranchPort;

    public CarbonaraShowcaseSeeder(
            @Value("${gastrogit.seed.enabled:false}") boolean enabled,
            RegisterUserPort registerUserPort,
            GetUserProfilePort getUserProfilePort,
            CreateRecipePort createRecipePort,
            GetRecipePort getRecipePort,
            CreateCommitPort createCommitPort,
            CreateBranchPort createBranchPort) {
        this.enabled = enabled;
        this.registerUserPort = registerUserPort;
        this.getUserProfilePort = getUserProfilePort;
        this.createRecipePort = createRecipePort;
        this.getRecipePort = getRecipePort;
        this.createCommitPort = createCommitPort;
        this.createBranchPort = createBranchPort;
    }

    @Override
    public void run(ApplicationArguments args) {
        if (!enabled) {
            log.info("GastroGit seeding is disabled (gastrogit.seed.enabled=false).");
            return;
        }
        log.info("GastroGit seeding is enabled. Starting Carbonara showcase seeder...");
        seed();
    }

    public synchronized void seed() {
        UUID oscarId = getOrCreateChefOscar();

        seedCarbonaraClasicaIfAbsent(oscarId);
        seedCacioEPepeIfAbsent(oscarId);

        log.info("GastroGit Carbonara showcase seeding completed successfully.");
    }

    private UUID getOrCreateChefOscar() {
        try {
            User oscar = getUserProfilePort.getByHandle("oscar");
            log.info("Demo chef 'oscar' already exists (userId={}).", oscar.getId());
            return oscar.getId();
        } catch (UserNotFoundException ex) {
            log.info("Demo chef 'oscar' not found. Registering...");
            registerUserPort.register(new RegisterCommand("oscar", "Oscar Álvarez", "CarbonaraSecret123!"));
            User oscar = getUserProfilePort.getByHandle("oscar");
            log.info("Demo chef 'oscar' registered successfully (userId={}).", oscar.getId());
            return oscar.getId();
        }
    }

    private void seedCarbonaraClasicaIfAbsent(UUID oscarId) {
        try {
            getRecipePort.getByOwnerAndSlug("oscar", "carbonara-clasica", null);
            log.info("Recipe 'oscar/carbonara-clasica' already exists. Skipping creation.");
            return;
        } catch (RecipeNotFoundException ex) {
            log.info("Recipe 'oscar/carbonara-clasica' not found. Populating showcase family...");
        }

        // c1: Traditional Roman Carbonara
        RecipeIngredient spaghettiC1 = RecipeIngredient.builder()
                .slug(IngredientSlug.of("spaghetti"))
                .name("Spaghetti")
                .quantity(Quantity.of("320", Unit.GRAM))
                .anchor(true)
                .build();

        RecipeIngredient guancialeC1 = RecipeIngredient.builder()
                .slug(IngredientSlug.of("guanciale"))
                .name("Guanciale")
                .quantity(Quantity.of("100", Unit.GRAM))
                .preparation("cut into thick strips")
                .build();

        RecipeIngredient pecorinoC1 = RecipeIngredient.builder()
                .slug(IngredientSlug.of("pecorino-romano"))
                .name("Pecorino Romano")
                .quantity(Quantity.of("50", Unit.GRAM))
                .preparation("finely grated")
                .build();

        RecipeIngredient wholeEggC1 = RecipeIngredient.builder()
                .slug(IngredientSlug.of("whole-egg"))
                .name("Whole Egg")
                .quantity(Quantity.of("1", Unit.UNIT))
                .build();

        RecipeIngredient eggYolkC1 = RecipeIngredient.builder()
                .slug(IngredientSlug.of("egg-yolk"))
                .name("Egg Yolk")
                .quantity(Quantity.of("3", Unit.UNIT))
                .build();

        RecipeIngredient blackPepperC1 = RecipeIngredient.builder()
                .slug(IngredientSlug.of("black-pepper"))
                .name("Black Pepper")
                .quantity(Quantity.toTaste())
                .preparation("freshly cracked")
                .build();

        CookingStep step1C1 = CookingStep.builder()
                .id(StepId.of("crisp-guanciale"))
                .stepNumber(1)
                .instruction("Sauté guanciale strips in a skillet over medium-low heat until browned and fat renders")
                .durationSeconds(480)
                .temperature(Temperature.celsius(160))
                .build();

        CookingStep step2C1 = CookingStep.builder()
                .id(StepId.of("whisk-sabayon"))
                .stepNumber(2)
                .instruction("Whisk whole egg, yolks, grated Pecorino Romano and black pepper in a bowl into a paste")
                .durationSeconds(120)
                .build();

        CookingStep step3C1 = CookingStep.builder()
                .id(StepId.of("boil-and-emulsify"))
                .stepNumber(3)
                .instruction(
                        "Boil spaghetti al dente, transfer to skillet, then off-heat toss with egg mixture and pasta water")
                .durationSeconds(180)
                .temperature(Temperature.celsius(100))
                .build();

        CookingMetadata metadataC1 = CookingMetadata.builder()
                .servings(4)
                .prepTimeMinutes(10)
                .cookTimeMinutes(15)
                .difficulty(Difficulty.MEDIUM)
                .notes("Traditional Roman Carbonara without cream or garlic")
                .build();

        RecipeSnapshot snapshotC1 = RecipeSnapshot.builder()
                .ingredients(List.of(spaghettiC1, guancialeC1, pecorinoC1, wholeEggC1, eggYolkC1, blackPepperC1))
                .steps(List.of(step1C1, step2C1, step3C1))
                .metadata(metadataC1)
                .build();

        RecipeDetailView view = createRecipePort.createRecipe(new CreateRecipeCommand(
                oscarId,
                "Carbonara Clásica",
                "Auténtica pasta carbonara romana tradicional con guanciale y pecorino",
                RecipeVisibility.PUBLIC,
                "Initial recipe: traditional Roman Carbonara",
                snapshotC1));

        UUID c1Id = view.headCommit().getId();

        // c2 on main: Increase Guanciale to 150g and use 4 yolks only for richer emulsion
        RecipeIngredient guancialeC2 =
                guancialeC1.toBuilder().quantity(Quantity.of("150", Unit.GRAM)).build();

        RecipeIngredient eggYolksC2 =
                eggYolkC1.toBuilder().quantity(Quantity.of("4", Unit.UNIT)).build();

        RecipeSnapshot snapshotC2 = RecipeSnapshot.builder()
                .ingredients(List.of(spaghettiC1, guancialeC2, pecorinoC1, eggYolksC2, blackPepperC1))
                .steps(List.of(step1C1, step2C1, step3C1))
                .metadata(metadataC1.toBuilder()
                        .notes("Richer emulsion with 4 yolks and 150g guanciale")
                        .build())
                .build();

        var commitResultC2 = createCommitPort.createCommit(new CreateCommitCommand(
                "oscar",
                "carbonara-clasica",
                oscarId,
                "main",
                c1Id,
                "Increase Guanciale to 150g and use 4 yolks only for richer emulsion",
                snapshotC2));

        UUID c2Id = commitResultC2.commit().getId();

        // Branch exp/more-pepper from c1 with commit c3: Toast 5g coarsely cracked black pepper in rendered guanciale
        // fat
        createBranchPort.createBranch("oscar", "carbonara-clasica", oscarId, "exp/more-pepper", c1Id);

        RecipeIngredient pepperC3 = blackPepperC1.toBuilder()
                .quantity(Quantity.of("5", Unit.GRAM))
                .preparation("coarsely cracked and toasted in fat")
                .build();

        CookingStep step1C3 = step1C1.toBuilder()
                .instruction(
                        "Sauté guanciale until browned; toast 5g coarsely cracked black pepper directly in rendered fat")
                .build();

        RecipeSnapshot snapshotC3 = RecipeSnapshot.builder()
                .ingredients(List.of(spaghettiC1, guancialeC1, pecorinoC1, wholeEggC1, eggYolkC1, pepperC3))
                .steps(List.of(step1C3, step2C1, step3C1))
                .metadata(metadataC1.toBuilder()
                        .notes("Experimental: toast 5g pepper in rendered guanciale fat")
                        .build())
                .build();

        createCommitPort.createCommit(new CreateCommitCommand(
                "oscar",
                "carbonara-clasica",
                oscarId,
                "exp/more-pepper",
                c1Id,
                "Toast 5g coarsely cracked black pepper in rendered guanciale fat",
                snapshotC3));

        // Branch exp/grana-padano-40 from c2 with commit c4: Blend 40% Grana Padano with 60% Pecorino Romano for milder
        // saltiness
        createBranchPort.createBranch("oscar", "carbonara-clasica", oscarId, "exp/grana-padano-40", c2Id);

        RecipeIngredient pecorinoC4 =
                pecorinoC1.toBuilder().quantity(Quantity.of("30", Unit.GRAM)).build();

        RecipeIngredient granaPadanoC4 = RecipeIngredient.builder()
                .slug(IngredientSlug.of("grana-padano"))
                .name("Grana Padano")
                .quantity(Quantity.of("20", Unit.GRAM))
                .preparation("finely grated")
                .build();

        RecipeSnapshot snapshotC4 = RecipeSnapshot.builder()
                .ingredients(List.of(spaghettiC1, guancialeC2, pecorinoC4, granaPadanoC4, eggYolksC2, blackPepperC1))
                .steps(List.of(step1C1, step2C1, step3C1))
                .metadata(metadataC1.toBuilder()
                        .notes("Blend 40% Grana Padano with 60% Pecorino Romano for milder saltiness")
                        .build())
                .build();

        createCommitPort.createCommit(new CreateCommitCommand(
                "oscar",
                "carbonara-clasica",
                oscarId,
                "exp/grana-padano-40",
                c2Id,
                "Blend 40% Grana Padano with 60% Pecorino Romano for milder saltiness",
                snapshotC4));

        log.info("Showcase recipe 'oscar/carbonara-clasica' and experiment branches created.");
    }

    private void seedCacioEPepeIfAbsent(UUID oscarId) {
        try {
            getRecipePort.getByOwnerAndSlug("oscar", "cacio-e-pepe", null);
            log.info("Recipe 'oscar/cacio-e-pepe' already exists. Skipping creation.");
            return;
        } catch (RecipeNotFoundException ex) {
            log.info("Recipe 'oscar/cacio-e-pepe' not found. Populating showcase recipe...");
        }

        RecipeIngredient tonnarelli = RecipeIngredient.builder()
                .slug(IngredientSlug.of("tonnarelli"))
                .name("Tonnarelli")
                .quantity(Quantity.of("320", Unit.GRAM))
                .anchor(true)
                .build();

        RecipeIngredient pecorinoCp1 = RecipeIngredient.builder()
                .slug(IngredientSlug.of("pecorino-romano"))
                .name("Pecorino Romano")
                .quantity(Quantity.of("200", Unit.GRAM))
                .preparation("finely grated")
                .build();

        RecipeIngredient pepperCp1 = RecipeIngredient.builder()
                .slug(IngredientSlug.of("black-pepper"))
                .name("Black Pepper")
                .quantity(Quantity.toTaste())
                .preparation("freshly cracked")
                .build();

        CookingStep step1Cp1 = CookingStep.builder()
                .id(StepId.of("toast-pepper"))
                .stepNumber(1)
                .instruction("Toast freshly cracked black pepper in a dry pan until fragrant")
                .durationSeconds(120)
                .build();

        CookingStep step2Cp1 = CookingStep.builder()
                .id(StepId.of("boil-pasta"))
                .stepNumber(2)
                .instruction("Cook tonnarelli in gently salted boiling water until very al dente")
                .durationSeconds(420)
                .temperature(Temperature.celsius(100))
                .build();

        CookingStep step3Cp1 = CookingStep.builder()
                .id(StepId.of("emulsify-cheese"))
                .stepNumber(3)
                .instruction("Whisk pecorino with starchy pasta water into smooth cream, vigorously toss with pasta")
                .durationSeconds(180)
                .build();

        CookingMetadata metadataCp1 = CookingMetadata.builder()
                .servings(4)
                .prepTimeMinutes(5)
                .cookTimeMinutes(10)
                .difficulty(Difficulty.MEDIUM)
                .notes("Authentic Roman Cacio e Pepe")
                .build();

        RecipeSnapshot snapshotCp1 = RecipeSnapshot.builder()
                .ingredients(List.of(tonnarelli, pecorinoCp1, pepperCp1))
                .steps(List.of(step1Cp1, step2Cp1, step3Cp1))
                .metadata(metadataCp1)
                .build();

        RecipeDetailView cpView = createRecipePort.createRecipe(new CreateRecipeCommand(
                oscarId,
                "Cacio e Pepe",
                "Traditional Roman pasta with Pecorino Romano and freshly toasted black pepper",
                RecipeVisibility.PUBLIC,
                "Initial recipe: traditional Cacio e Pepe",
                snapshotCp1));

        UUID cp1Id = cpView.headCommit().getId();

        // 2nd commit on main
        RecipeIngredient pecorinoCp2 =
                pecorinoCp1.toBuilder().quantity(Quantity.of("220", Unit.GRAM)).build();

        RecipeSnapshot snapshotCp2 = RecipeSnapshot.builder()
                .ingredients(List.of(tonnarelli, pecorinoCp2, pepperCp1))
                .steps(List.of(step1Cp1, step2Cp1, step3Cp1))
                .metadata(metadataCp1.toBuilder()
                        .notes("Adjust Pecorino to 220g for a richer sauce")
                        .build())
                .build();

        createCommitPort.createCommit(new CreateCommitCommand(
                "oscar",
                "cacio-e-pepe",
                oscarId,
                "main",
                cp1Id,
                "Adjust Pecorino to 220g and use coarser grind pepper for stronger aroma",
                snapshotCp2));

        log.info("Showcase recipe 'oscar/cacio-e-pepe' created with 2 commits on main.");
    }
}
