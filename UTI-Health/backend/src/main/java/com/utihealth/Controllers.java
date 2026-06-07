package com.utihealth;

import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.MethodArgumentNotValidException;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.server.ResponseStatusException;

import java.util.List;
import java.util.Map;
import java.util.UUID;

@RestController
@RequestMapping("/api/auth")
@RequiredArgsConstructor
class AuthController {
    private final AuthService authService;

    @PostMapping("/register")
    TokenResponse register(@Valid @RequestBody RegisterRequest request) {
        return authService.register(request);
    }

    @PostMapping("/login")
    TokenResponse login(@Valid @RequestBody LoginRequest request) {
        return authService.login(request);
    }

    @PostMapping("/refresh")
    TokenResponse refresh(@Valid @RequestBody RefreshRequest request) {
        return authService.refresh(request);
    }

    @PostMapping("/logout")
    void logout(@Valid @RequestBody LogoutRequest request) {
        authService.logout(request);
    }
}

@RestController
@RequestMapping("/api/profile")
@RequiredArgsConstructor
class ProfileController {
    private final CurrentUserService currentUserService;
    private final ProfileService profileService;

    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    ProfileCreatedResponse create(@Valid @RequestBody HealthProfileRequest request) {
        return profileService.create(currentUserService.currentUser(), request);
    }

    @GetMapping
    HealthProfileResponse get() {
        return profileService.get(currentUserService.currentUser());
    }

    @PutMapping
    HealthProfileResponse update(@Valid @RequestBody HealthProfileRequest request) {
        return profileService.update(currentUserService.currentUser(), request);
    }

    @GetMapping("/conditions")
    List<ConditionResponse> conditions() {
        return profileService.conditions();
    }
}

@RestController
@RequestMapping("/api/risk-assessment")
@RequiredArgsConstructor
class RiskAssessmentController {
    private final CurrentUserService currentUserService;
    private final RiskAssessmentService riskAssessmentService;

    @PostMapping
    RiskAssessmentResponse create(@RequestBody RiskAssessmentRequest request) {
        return riskAssessmentService.create(currentUserService.currentUser(), request);
    }

    @GetMapping("/latest")
    RiskAssessmentResponse latest() {
        return riskAssessmentService.latest(currentUserService.currentUser());
    }
}

@RestController
@RequestMapping("/api/parameters")
@RequiredArgsConstructor
class ParameterController {
    private final ParameterService parameterService;

    @GetMapping
    List<ParameterDefinitionResponse> active() {
        return parameterService.activeParameters();
    }
}

@RestController
@RequestMapping("/api/monitoring")
@RequiredArgsConstructor
class MonitoringController {
    private final CurrentUserService currentUserService;
    private final MonitoringService monitoringService;

    @PostMapping
    MonitoringResponse submit(@Valid @RequestBody MonitoringRequest request) {
        return monitoringService.submit(currentUserService.currentUser(), request);
    }

    @GetMapping("/history")
    List<MonitoringHistoryResponse> history(@RequestParam(defaultValue = "0") int page,
                                            @RequestParam(defaultValue = "20") int size) {
        return monitoringService.history(currentUserService.currentUser(), page, size);
    }

    @GetMapping("/{id}")
    MonitoringHistoryResponse get(@PathVariable UUID id) {
        return monitoringService.get(currentUserService.currentUser(), id);
    }
}

@RestController
@RequestMapping("/api/dashboard")
@RequiredArgsConstructor
class DashboardController {
    private final CurrentUserService currentUserService;
    private final DashboardService dashboardService;

    @GetMapping
    DashboardResponse get() {
        return dashboardService.get(currentUserService.currentUser());
    }
}

@RestController
@RequestMapping("/api/alerts")
@RequiredArgsConstructor
class AlertsController {
    private final CurrentUserService currentUserService;
    private final AlertService alertService;

    @GetMapping
    List<AlertResponse> list() {
        return alertService.list(currentUserService.currentUser());
    }

    @PatchMapping("/{id}/acknowledge")
    AlertResponse acknowledge(@PathVariable UUID id) {
        return alertService.acknowledge(currentUserService.currentUser(), id);
    }
}

@RestController
@RequestMapping("/api/articles")
@RequiredArgsConstructor
class ArticleController {
    private final ArticleService articleService;

    @GetMapping
    List<ArticleResponse> list(@RequestParam(defaultValue = "0") int page,
                               @RequestParam(defaultValue = "20") int size) {
        return articleService.listPublished(page, size);
    }

    @GetMapping("/{id}")
    ArticleResponse get(@PathVariable UUID id) {
        return articleService.getPublished(id);
    }
}

@RestController
@RequestMapping("/api/admin")
@PreAuthorize("hasRole('ADMIN')")
@RequiredArgsConstructor
class AdminController {
    private final ArticleService articleService;
    private final AdminRuleService adminRuleService;

    @PostMapping("/articles")
    ArticleResponse createArticle(@Valid @RequestBody ArticleRequest request) {
        return articleService.create(request);
    }

    @PutMapping("/articles/{id}")
    ArticleResponse updateArticle(@PathVariable UUID id, @Valid @RequestBody ArticleRequest request) {
        return articleService.update(id, request);
    }

    @DeleteMapping("/articles/{id}")
    void deleteArticle(@PathVariable UUID id) {
        articleService.delete(id);
    }

    @PostMapping("/rules")
    RuleResponse createRule(@Valid @RequestBody RuleRequest request) {
        return adminRuleService.create(request);
    }

    @PutMapping("/rules/{id}")
    RuleResponse updateRule(@PathVariable UUID id, @Valid @RequestBody RuleRequest request) {
        return adminRuleService.update(id, request);
    }

    @DeleteMapping("/rules/{id}")
    void deleteRule(@PathVariable UUID id) {
        adminRuleService.softDelete(id);
    }
}

@RestControllerAdvice
class ApiExceptionHandler {
    @ExceptionHandler(ApiException.class)
    @ResponseStatus(HttpStatus.BAD_REQUEST)
    Map<String, String> handleApi(ApiException ex) {
        return Map.of("error", ex.getMessage());
    }

    @ExceptionHandler(MethodArgumentNotValidException.class)
    @ResponseStatus(HttpStatus.BAD_REQUEST)
    Map<String, String> handleValidation(MethodArgumentNotValidException ex) {
        return Map.of("error", "Request validation failed");
    }

    @ExceptionHandler(ResponseStatusException.class)
    Map<String, String> handleStatus(ResponseStatusException ex) {
        return Map.of("error", ex.getReason() == null ? "Request failed" : ex.getReason());
    }
}
