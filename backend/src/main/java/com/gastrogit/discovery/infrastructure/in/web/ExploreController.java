package com.gastrogit.discovery.infrastructure.in.web;

import com.gastrogit.api.generated.ExploreApi;
import com.gastrogit.api.generated.model.WebRecipePageResponse;
import com.gastrogit.discovery.application.port.in.ExploreRecipesPort;
import com.gastrogit.discovery.application.port.in.ExploreRecipesPort.ExplorePage;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.RestController;

@RestController
public class ExploreController implements ExploreApi {

    private final ExploreRecipesPort exploreRecipesPort;
    private final ExploreWebMapper exploreWebMapper;

    public ExploreController(ExploreRecipesPort exploreRecipesPort, ExploreWebMapper exploreWebMapper) {
        this.exploreRecipesPort = exploreRecipesPort;
        this.exploreWebMapper = exploreWebMapper;
    }

    @Override
    public ResponseEntity<WebRecipePageResponse> exploreRecipes(String q, String cursor, Integer limit) {
        int resolvedLimit = (limit != null) ? limit : 20;
        ExplorePage page = exploreRecipesPort.explore(q, cursor, resolvedLimit);
        return ResponseEntity.ok(exploreWebMapper.toResponse(page));
    }
}
