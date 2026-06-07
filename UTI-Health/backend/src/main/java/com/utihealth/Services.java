package com.utihealth;

import lombok.RequiredArgsConstructor;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.cache.annotation.CacheEvict;
import org.springframework.cache.annotation.Cacheable;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Pageable;
import org.springframework.data.redis.core.StringRedisTemplate;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.time.Duration;
import java.time.Instant;
import java.util.*;
import java.util.function.Function;
import java.util.stream.Collectors;

class ApiException extends RuntimeException {
    ApiException(String message) {
        super(message);
    }
}

@Service
@RequiredArgsConstructor
class CurrentUserService {
    private final UserRepository userRepository;

    User currentUser() {
        Authentication authentication = SecurityContextHolder.getContext().getAuthentication();
        if (authentication == null || authentication.getName() == null) {
            throw new ApiException("Authentication required");
        }
        return userRepository.findByEmail(authentication.getName())
                .orElseThrow(() -> new ApiException("User not found"));
    }
}

@Service
@RequiredArgsConstructor
class AuthService {
    private final UserRepository userRepository;
    private final PasswordEncoder passwordEncoder;
    private final JwtService jwtService;
    private final StringRedisTemplate redisTemplate;

    @Value("${app.jwt.refresh-ttl-days}")
    private long refreshTtlDays;

    @Transactional
    TokenResponse register(RegisterRequest request) {
        String email = request.email().trim().toLowerCase(Locale.ROOT);
        if (userRepository.existsByEmail(email)) {
            throw new ApiException("Email is already registered");
        }
        User user = new User();
        user.setEmail(email);
        user.setPasswordHash(passwordEncoder.encode(request.password()));
        user.setRole(Role.USER);
        userRepository.save(user);
        return issueTokens(user);
    }

    TokenResponse login(LoginRequest request) {
        User user = userRepository.findByEmail(request.email().trim().toLowerCase(Locale.ROOT))
                .orElseThrow(() -> new ApiException("Invalid email or password"));
        if (!passwordEncoder.matches(request.password(), user.getPasswordHash())) {
            throw new ApiException("Invalid email or password");
        }
        return issueTokens(user);
    }

    TokenResponse refresh(RefreshRequest request) {
        String key = refreshKey(request.refreshToken());
        String userId = redisTemplate.opsForValue().get(key);
        if (userId == null) {
            throw new ApiException("Refresh token is invalid or expired");
        }
        User user = userRepository.findById(UUID.fromString(userId))
                .orElseThrow(() -> new ApiException("User not found"));
        redisTemplate.delete(key);
        return issueTokens(user);
    }

    void logout(LogoutRequest request) {
        redisTemplate.delete(refreshKey(request.refreshToken()));
    }

    private TokenResponse issueTokens(User user) {
        String refresh = UUID.randomUUID().toString();
        redisTemplate.opsForValue().set(refreshKey(refresh), user.getId().toString(), Duration.ofDays(refreshTtlDays));
        return new TokenResponse(jwtService.generateAccessToken(user), refresh, user.getRole().name());
    }

    private String refreshKey(String token) {
        return "uti:refresh:" + token;
    }
}

@Service
@RequiredArgsConstructor
class ProfileService {
    private final HealthProfileRepository profileRepository;
    private final ConditionRepository conditionRepository;
    private final UserConditionRepository userConditionRepository;

    @Transactional
    ProfileCreatedResponse create(User user, HealthProfileRequest request) {
        profileRepository.findByUserId(user.getId()).ifPresent(existing -> {
            throw new ApiException("Health profile already exists");
        });
        HealthProfile profile = new HealthProfile();
        apply(profile, user, request);
        profileRepository.save(profile);
        saveConditions(user, request.conditionIds());
        return new ProfileCreatedResponse(profile.getId());
    }

    @Transactional(readOnly = true)
    HealthProfileResponse get(User user) {
        HealthProfile profile = profileRepository.findByUserId(user.getId())
                .orElseThrow(() -> new ApiException("Health profile not found"));
        return toResponse(user, profile);
    }

    @Transactional
    HealthProfileResponse update(User user, HealthProfileRequest request) {
        HealthProfile profile = profileRepository.findByUserId(user.getId())
                .orElseThrow(() -> new ApiException("Health profile not found"));
        apply(profile, user, request);
        saveConditions(user, request.conditionIds());
        return toResponse(user, profile);
    }

    @Transactional(readOnly = true)
    List<ConditionResponse> conditions() {
        return conditionRepository.findAll().stream()
                .map(c -> new ConditionResponse(c.getId(), c.getName()))
                .toList();
    }

    private void apply(HealthProfile profile, User user, HealthProfileRequest request) {
        profile.setUser(user);
        profile.setAge(request.age());
        profile.setGender(request.gender());
        profile.setHeightCm(request.heightCm());
        profile.setWeightKg(request.weightKg());
        profile.setDailyWaterGoalMl(request.dailyWaterGoalMl());
    }

    private void saveConditions(User user, List<UUID> conditionIds) {
        userConditionRepository.deleteByUserId(user.getId());
        if (conditionIds == null || conditionIds.isEmpty()) {
            return;
        }
        List<Condition> conditions = conditionRepository.findAllById(conditionIds);
        if (conditions.size() != new HashSet<>(conditionIds).size()) {
            throw new ApiException("One or more condition IDs are invalid");
        }
        conditions.forEach(condition -> {
            UserCondition userCondition = new UserCondition();
            userCondition.setUser(user);
            userCondition.setCondition(condition);
            userConditionRepository.save(userCondition);
        });
    }

    private HealthProfileResponse toResponse(User user, HealthProfile profile) {
        List<ConditionResponse> conditions = userConditionRepository.findByUserId(user.getId()).stream()
                .map(uc -> new ConditionResponse(uc.getCondition().getId(), uc.getCondition().getName()))
                .toList();
        return new HealthProfileResponse(profile.getId(), profile.getAge(), profile.getGender(),
                profile.getHeightCm(), profile.getWeightKg(), profile.getDailyWaterGoalMl(), conditions);
    }
}

@Service
@RequiredArgsConstructor
class RiskAssessmentService {
    private final RiskAssessmentRepository repository;

    @Transactional
    @CacheEvict(value = {"riskSummary", "dashboard"}, key = "#user.id")
    RiskAssessmentResponse create(User user, RiskAssessmentRequest request) {
        int score = 0;
        if (request.burningUrination()) score += 25;
        if (request.frequentUrination()) score += 20;
        if (request.cloudyUrine()) score += 20;
        if (request.bloodInUrine()) score += 30;
        if (request.fever()) score += 25;
        if (request.backPain()) score += 15;

        RiskAssessment assessment = new RiskAssessment();
        assessment.setUser(user);
        assessment.setScore(score);
        assessment.setRiskLevel(classify(score));
        repository.save(assessment);
        return toResponse(assessment);
    }

    @Cacheable(value = "riskSummary", key = "#user.id")
    RiskAssessmentResponse latest(User user) {
        return repository.findFirstByUserIdOrderByCreatedAtDesc(user.getId())
                .map(this::toResponse)
                .orElseThrow(() -> new ApiException("Risk assessment not found"));
    }

    static RiskLevel classify(int score) {
        if (score <= 25) return RiskLevel.LOW;
        if (score <= 50) return RiskLevel.MODERATE;
        if (score <= 75) return RiskLevel.HIGH;
        return RiskLevel.CRITICAL;
    }

    private RiskAssessmentResponse toResponse(RiskAssessment assessment) {
        return new RiskAssessmentResponse(assessment.getId(), assessment.getScore(), assessment.getRiskLevel(), assessment.getCreatedAt());
    }
}

@Service
@RequiredArgsConstructor
class ParameterService {
    private final ParameterDefinitionRepository repository;

    @Transactional(readOnly = true)
    List<ParameterDefinitionResponse> activeParameters() {
        return repository.findByIsActiveTrueOrderByNameAsc().stream()
                .map(p -> new ParameterDefinitionResponse(p.getId(), p.getName(), p.getUnit(), p.getDataType()))
                .toList();
    }
}

@Service
@RequiredArgsConstructor
class AlertEngineService {
    private final AlertRuleRepository ruleRepository;
    private final AlertRepository alertRepository;
    private final RecommendationTemplateRepository recommendationRepository;

    List<AlertResponse> evaluate(User user, MonitoringSession session, List<ParameterValue> values) {
        Map<UUID, ParameterValue> valuesByParameter = values.stream()
                .collect(Collectors.toMap(v -> v.getParameter().getId(), Function.identity(), (a, b) -> b));
        List<AlertResponse> responses = new ArrayList<>();

        for (AlertRule rule : ruleRepository.findByIsActiveTrueAndDeletedAtIsNull()) {
            ParameterValue value = valuesByParameter.get(rule.getParameter().getId());
            if (value == null || !matches(rule, value)) {
                continue;
            }
            Alert alert = new Alert();
            alert.setUser(user);
            alert.setRule(rule);
            alert.setSeverity(rule.getSeverity());
            alert.setMessage(rule.getMessage());
            alert.setStatus(AlertStatus.ACTIVE);
            alertRepository.save(alert);

            String recommendation = recommendationRepository.findByRuleId(rule.getId())
                    .map(RecommendationTemplate::getMessage)
                    .orElse(null);
            responses.add(toResponse(alert, recommendation));
        }
        return responses;
    }

    AlertResponse toResponse(Alert alert, String recommendation) {
        return new AlertResponse(alert.getId(), alert.getRule().getId(), alert.getSeverity(), alert.getMessage(),
                alert.getStatus(), alert.getCreatedAt(), recommendation);
    }

    private boolean matches(AlertRule rule, ParameterValue value) {
        return switch (rule.getParameter().getDataType()) {
            case NUMBER -> compareNumber(new BigDecimal(value.getValueString()), rule.getOperator(), new BigDecimal(rule.getThresholdValue()));
            case ENUM -> rule.getOperator() == AlertOperator.EQ && value.getValueString().equalsIgnoreCase(rule.getThresholdValue());
            case BOOLEAN -> rule.getOperator() == AlertOperator.EQ && Boolean.parseBoolean(value.getValueString()) == Boolean.parseBoolean(rule.getThresholdValue());
        };
    }

    private boolean compareNumber(BigDecimal left, AlertOperator operator, BigDecimal right) {
        int cmp = left.compareTo(right);
        return switch (operator) {
            case GT -> cmp > 0;
            case LT -> cmp < 0;
            case GTE -> cmp >= 0;
            case LTE -> cmp <= 0;
            case EQ -> cmp == 0;
        };
    }
}

@Service
@RequiredArgsConstructor
class MonitoringService {
    private final MonitoringSessionRepository sessionRepository;
    private final ParameterDefinitionRepository parameterRepository;
    private final ParameterValueRepository valueRepository;
    private final AlertEngineService alertEngineService;

    @Transactional
    @CacheEvict(value = "dashboard", key = "#user.id")
    MonitoringResponse submit(User user, MonitoringRequest request) {
        Map<UUID, ParameterDefinition> definitions = parameterRepository.findAllById(
                request.parameters().stream().map(ParameterValueRequest::parameterId).toList()
        ).stream().collect(Collectors.toMap(ParameterDefinition::getId, Function.identity()));

        if (definitions.size() != request.parameters().stream().map(ParameterValueRequest::parameterId).collect(Collectors.toSet()).size()) {
            throw new ApiException("One or more parameter IDs are invalid");
        }

        int score = calculateScore(request.parameters(), definitions);
        MonitoringSession session = new MonitoringSession();
        session.setUser(user);
        session.setRiskScore(score);
        session.setRiskLevel(RiskAssessmentService.classify(score));
        sessionRepository.save(session);

        List<ParameterValue> savedValues = new ArrayList<>();
        for (ParameterValueRequest input : request.parameters()) {
            ParameterValue value = new ParameterValue();
            value.setSession(session);
            value.setParameter(definitions.get(input.parameterId()));
            value.setValueString(input.value());
            savedValues.add(valueRepository.save(value));
        }

        List<AlertResponse> alerts = alertEngineService.evaluate(user, session, savedValues);
        return new MonitoringResponse(session.getId(), session.getRiskScore(), session.getRiskLevel(), alerts);
    }

    @Transactional(readOnly = true)
    List<MonitoringHistoryResponse> history(User user, int page, int size) {
        Pageable pageable = PageRequest.of(Math.max(page, 0), Math.min(Math.max(size, 1), 100));
        List<MonitoringSession> sessions = sessionRepository.findByUserIdOrderByCreatedAtDesc(user.getId(), pageable).getContent();
        List<UUID> sessionIds = sessions.stream().map(MonitoringSession::getId).toList();
        Map<UUID, List<ParameterValue>> valuesBySession = valueRepository.findBySessionIdIn(sessionIds).stream()
                .collect(Collectors.groupingBy(v -> v.getSession().getId()));

        return sessions.stream()
                .map(session -> toHistory(session, valuesBySession.getOrDefault(session.getId(), List.of())))
                .toList();
    }

    @Transactional(readOnly = true)
    MonitoringHistoryResponse get(User user, UUID sessionId) {
        MonitoringSession session = sessionRepository.findById(sessionId)
                .filter(s -> s.getUser().getId().equals(user.getId()))
                .orElseThrow(() -> new ApiException("Monitoring session not found"));
        return toHistory(session, valueRepository.findBySessionId(sessionId));
    }

    private int calculateScore(List<ParameterValueRequest> inputs, Map<UUID, ParameterDefinition> definitions) {
        Map<String, String> values = inputs.stream()
                .collect(Collectors.toMap(i -> definitions.get(i.parameterId()).getName(), ParameterValueRequest::value, (a, b) -> b));
        int score = 0;
        if (number(values.get("Pain Level")).compareTo(BigDecimal.valueOf(7)) > 0) score += 30;
        if (number(values.get("Temperature")).compareTo(BigDecimal.valueOf(38)) > 0) score += 30;
        if ("Cloudy".equalsIgnoreCase(values.getOrDefault("Urine Color", ""))) score += 20;
        if (number(values.get("Urination Frequency")).compareTo(BigDecimal.valueOf(10)) > 0) score += 10;
        if ("false".equalsIgnoreCase(values.getOrDefault("Medication Taken", "true"))) score += 10;
        return Math.min(score, 100);
    }

    private BigDecimal number(String value) {
        if (value == null || value.isBlank()) {
            return BigDecimal.ZERO;
        }
        try {
            return new BigDecimal(value);
        } catch (NumberFormatException ex) {
            throw new ApiException("Invalid numeric parameter value: " + value);
        }
    }

    private MonitoringHistoryResponse toHistory(MonitoringSession session, List<ParameterValue> values) {
        List<HistoryParameterResponse> parameters = values.stream()
                .map(v -> new HistoryParameterResponse(v.getParameter().getName(), v.getValueString()))
                .toList();
        return new MonitoringHistoryResponse(session.getId(), session.getCreatedAt(), session.getRiskScore(), session.getRiskLevel(), parameters);
    }
}

@Service
@RequiredArgsConstructor
class AlertService {
    private final AlertRepository alertRepository;
    private final RecommendationTemplateRepository recommendationRepository;
    private final AlertEngineService alertEngineService;

    @Transactional(readOnly = true)
    List<AlertResponse> list(User user) {
        return withRecommendations(alertRepository.findByUserIdOrderByCreatedAtDesc(user.getId()));
    }

    @Transactional(readOnly = true)
    List<AlertResponse> active(User user) {
        return withRecommendations(alertRepository.findByUserIdAndStatusOrderByCreatedAtDesc(user.getId(), AlertStatus.ACTIVE));
    }

    @Transactional
    AlertResponse acknowledge(User user, UUID id) {
        Alert alert = alertRepository.findById(id)
                .filter(a -> a.getUser().getId().equals(user.getId()))
                .orElseThrow(() -> new ApiException("Alert not found"));
        if (alert.getStatus() == AlertStatus.ACTIVE) {
            alert.setStatus(AlertStatus.ACKNOWLEDGED);
        }
        String recommendation = recommendationRepository.findByRuleId(alert.getRule().getId())
                .map(RecommendationTemplate::getMessage)
                .orElse(null);
        return alertEngineService.toResponse(alert, recommendation);
    }

    private List<AlertResponse> withRecommendations(List<Alert> alerts) {
        Map<UUID, String> recommendations = recommendationRepository.findByRuleIdIn(
                alerts.stream().map(a -> a.getRule().getId()).collect(Collectors.toSet())
        ).stream().collect(Collectors.toMap(rt -> rt.getRule().getId(), RecommendationTemplate::getMessage));
        return alerts.stream()
                .map(alert -> alertEngineService.toResponse(alert, recommendations.get(alert.getRule().getId())))
                .toList();
    }
}

@Service
@RequiredArgsConstructor
class ArticleService {
    private final EducationalContentRepository repository;

    @Transactional(readOnly = true)
    List<ArticleResponse> listPublished(int page, int size) {
        return repository.findByPublishedTrueOrderByCreatedAtDesc(PageRequest.of(Math.max(page, 0), Math.min(Math.max(size, 1), 100)))
                .stream()
                .map(this::toResponse)
                .toList();
    }

    @Transactional(readOnly = true)
    ArticleResponse getPublished(UUID id) {
        return repository.findByIdAndPublishedTrue(id)
                .map(this::toResponse)
                .orElseThrow(() -> new ApiException("Article not found"));
    }

    List<ArticleResponse> recentPublished(int size) {
        return listPublished(0, size);
    }

    @Transactional
    @CacheEvict(value = "educationArticlesV2", allEntries = true)
    ArticleResponse create(ArticleRequest request) {
        EducationalContent article = new EducationalContent();
        apply(article, request);
        repository.save(article);
        return toResponse(article);
    }

    @Transactional
    @CacheEvict(value = "educationArticlesV2", allEntries = true)
    ArticleResponse update(UUID id, ArticleRequest request) {
        EducationalContent article = repository.findById(id)
                .orElseThrow(() -> new ApiException("Article not found"));
        apply(article, request);
        return toResponse(article);
    }

    @Transactional
    @CacheEvict(value = "educationArticlesV2", allEntries = true)
    void delete(UUID id) {
        if (!repository.existsById(id)) {
            throw new ApiException("Article not found");
        }
        repository.deleteById(id);
    }

    private void apply(EducationalContent article, ArticleRequest request) {
        article.setTitle(request.title());
        article.setCategory(request.category());
        article.setContent(request.content());
        article.setPublished(Boolean.TRUE.equals(request.published()));
    }

    private ArticleResponse toResponse(EducationalContent article) {
        return new ArticleResponse(article.getId(), article.getTitle(), article.getCategory(), article.getContent(),
                article.getPublished(), article.getCreatedAt(), article.getUpdatedAt());
    }
}

@Service
@RequiredArgsConstructor
class DashboardService {
    private final MonitoringSessionRepository sessionRepository;
    private final ParameterValueRepository valueRepository;
    private final HealthProfileRepository profileRepository;
    private final RiskAssessmentRepository riskAssessmentRepository;
    private final AlertService alertService;
    private final ArticleService articleService;

    @Cacheable(value = "dashboard", key = "#user.id")
    @Transactional(readOnly = true)
    DashboardResponse get(User user) {
        MonitoringSession latestSession = sessionRepository.findFirstByUserIdOrderByCreatedAtDesc(user.getId()).orElse(null);
        Optional<RiskAssessment> latestAssessment = riskAssessmentRepository.findFirstByUserIdOrderByCreatedAtDesc(user.getId());

        int riskScore;
        RiskLevel riskLevel;
        if (latestSession != null && latestAssessment.isPresent()) {
            if (latestAssessment.get().getCreatedAt().isAfter(latestSession.getCreatedAt())) {
                riskScore = latestAssessment.get().getScore();
                riskLevel = latestAssessment.get().getRiskLevel();
            } else {
                riskScore = latestSession.getRiskScore();
                riskLevel = latestSession.getRiskLevel();
            }
        } else if (latestSession != null) {
            riskScore = latestSession.getRiskScore();
            riskLevel = latestSession.getRiskLevel();
        } else if (latestAssessment.isPresent()) {
            riskScore = latestAssessment.get().getScore();
            riskLevel = latestAssessment.get().getRiskLevel();
        } else {
            riskScore = 0;
            riskLevel = RiskAssessmentService.classify(0);
        }

        List<MonitoringSession> thirty = sessionRepository.findByUserIdOrderByCreatedAtDesc(user.getId(), PageRequest.of(0, 30)).getContent();
        Map<UUID, List<ParameterValue>> values = valueRepository.findBySessionIdIn(thirty.stream().map(MonitoringSession::getId).toList())
                .stream().collect(Collectors.groupingBy(v -> v.getSession().getId()));
        List<TrendPoint> thirtyDay = thirty.stream().map(s -> trend(s, values.getOrDefault(s.getId(), List.of()))).toList();
        List<TrendPoint> sevenDay = thirtyDay.stream().limit(7).toList();

        WaterProgress waterProgress = waterProgress(user, latestSession, values);
        return new DashboardResponse(riskScore, riskLevel, waterProgress, alertService.active(user), sevenDay, thirtyDay, articleService.recentPublished(5));
    }

    private WaterProgress waterProgress(User user, MonitoringSession latestSession, Map<UUID, List<ParameterValue>> values) {
        Integer goal = profileRepository.findByUserId(user.getId()).map(HealthProfile::getDailyWaterGoalMl).orElse(0);
        Integer current = 0;
        if (latestSession != null) {
            current = values.getOrDefault(latestSession.getId(), valueRepository.findBySessionId(latestSession.getId())).stream()
                    .filter(v -> "Water Intake".equals(v.getParameter().getName()))
                    .findFirst()
                    .map(v -> parseInt(v.getValueString()))
                    .orElse(0);
        }
        BigDecimal percent = goal == null || goal == 0
                ? BigDecimal.ZERO
                : BigDecimal.valueOf(current).multiply(BigDecimal.valueOf(100)).divide(BigDecimal.valueOf(goal), 1, RoundingMode.HALF_UP);
        return new WaterProgress(current, goal, percent);
    }

    private TrendPoint trend(MonitoringSession session, List<ParameterValue> values) {
        Map<String, String> byName = values.stream()
                .collect(Collectors.toMap(v -> v.getParameter().getName(), ParameterValue::getValueString, (a, b) -> b));
        return new TrendPoint(
                session.getCreatedAt(),
                session.getRiskScore(),
                session.getRiskLevel(),
                parseInt(byName.get("Water Intake")),
                parseInt(byName.get("Pain Level")),
                parseBigDecimal(byName.get("Temperature"))
        );
    }

    private Integer parseInt(String value) {
        try {
            return value == null ? 0 : new BigDecimal(value).intValue();
        } catch (NumberFormatException ex) {
            return 0;
        }
    }

    private BigDecimal parseBigDecimal(String value) {
        try {
            return value == null ? BigDecimal.ZERO : new BigDecimal(value);
        } catch (NumberFormatException ex) {
            return BigDecimal.ZERO;
        }
    }
}

@Service
@RequiredArgsConstructor
class AdminRuleService {
    private final AlertRuleRepository ruleRepository;
    private final ParameterDefinitionRepository parameterRepository;
    private final RecommendationTemplateRepository recommendationRepository;

    @Transactional
    RuleResponse create(RuleRequest request) {
        AlertRule rule = new AlertRule();
        apply(rule, request);
        ruleRepository.save(rule);
        RecommendationTemplate template = new RecommendationTemplate();
        template.setRule(rule);
        template.setMessage(request.recommendation());
        recommendationRepository.save(template);
        return toResponse(rule);
    }

    @Transactional
    RuleResponse update(UUID id, RuleRequest request) {
        AlertRule rule = ruleRepository.findById(id).orElseThrow(() -> new ApiException("Rule not found"));
        apply(rule, request);
        RecommendationTemplate template = recommendationRepository.findByRuleId(id).orElseGet(RecommendationTemplate::new);
        template.setRule(rule);
        template.setMessage(request.recommendation());
        recommendationRepository.save(template);
        return toResponse(rule);
    }

    @Transactional
    void softDelete(UUID id) {
        AlertRule rule = ruleRepository.findById(id).orElseThrow(() -> new ApiException("Rule not found"));
        rule.setIsActive(false);
        rule.setDeletedAt(Instant.now());
    }

    private void apply(AlertRule rule, RuleRequest request) {
        ParameterDefinition parameter = parameterRepository.findById(request.parameterId())
                .orElseThrow(() -> new ApiException("Parameter not found"));
        rule.setParameter(parameter);
        rule.setOperator(request.operator());
        rule.setThresholdValue(request.thresholdValue());
        rule.setSeverity(request.severity());
        rule.setMessage(request.message());
        rule.setIsActive(true);
        rule.setDeletedAt(null);
    }

    private RuleResponse toResponse(AlertRule rule) {
        return new RuleResponse(rule.getId(), rule.getParameter().getId(), rule.getOperator(), rule.getThresholdValue(),
                rule.getSeverity(), rule.getMessage(), rule.getIsActive(), rule.getDeletedAt());
    }
}
