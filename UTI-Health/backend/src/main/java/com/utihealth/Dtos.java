package com.utihealth;

import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotEmpty;
import jakarta.validation.constraints.NotNull;

import java.math.BigDecimal;
import java.time.Instant;
import java.util.List;
import java.util.UUID;

record RegisterRequest(@Email @NotBlank String email, @NotBlank String password) {}
record LoginRequest(@Email @NotBlank String email, @NotBlank String password) {}
record RefreshRequest(@NotBlank String refreshToken) {}
record LogoutRequest(@NotBlank String refreshToken) {}
record TokenResponse(String accessToken, String refreshToken, String role) {}

record HealthProfileRequest(
        @NotNull Integer age,
        @NotBlank String gender,
        @NotNull BigDecimal heightCm,
        @NotNull BigDecimal weightKg,
        @NotNull Integer dailyWaterGoalMl,
        List<UUID> conditionIds
) {}

record ProfileCreatedResponse(UUID profileId) {}
record ConditionResponse(UUID id, String name) {}
record HealthProfileResponse(
        UUID profileId,
        Integer age,
        String gender,
        BigDecimal heightCm,
        BigDecimal weightKg,
        Integer dailyWaterGoalMl,
        List<ConditionResponse> conditions
) {}

record RiskAssessmentRequest(
        boolean burningUrination,
        boolean frequentUrination,
        boolean cloudyUrine,
        boolean bloodInUrine,
        boolean fever,
        boolean backPain
) {}
record RiskAssessmentResponse(UUID id, int score, RiskLevel riskLevel, Instant createdAt) {}

record ParameterDefinitionResponse(UUID id, String name, String unit, DataType dataType) {}
record ParameterValueRequest(@NotNull UUID parameterId, @NotBlank String value) {}
record MonitoringRequest(@NotEmpty List<ParameterValueRequest> parameters) {}
record MonitoringResponse(UUID sessionId, int riskScore, RiskLevel riskLevel, List<AlertResponse> alerts) {}
record HistoryParameterResponse(String name, String value) {}
record MonitoringHistoryResponse(
        UUID sessionId,
        Instant createdAt,
        int riskScore,
        RiskLevel riskLevel,
        List<HistoryParameterResponse> parameters
) {}

record AlertResponse(
        UUID alertId,
        UUID ruleId,
        AlertSeverity severity,
        String message,
        AlertStatus status,
        Instant createdAt,
        String recommendation
) {}

record TrendPoint(Instant createdAt, int riskScore, RiskLevel riskLevel, Integer waterIntakeMl, Integer painLevel, BigDecimal temperature) {}
record WaterProgress(Integer currentMl, Integer goalMl, BigDecimal percent) {}
record DashboardResponse(
        int currentRiskScore,
        RiskLevel currentRiskLevel,
        WaterProgress waterGoalProgress,
        List<AlertResponse> activeAlerts,
        List<TrendPoint> sevenDayTrends,
        List<TrendPoint> thirtyDayTrends,
        List<ArticleResponse> recentEducationalArticles
) {}

record ArticleRequest(@NotBlank String title, @NotBlank String category, @NotBlank String content, Boolean published) {}
record ArticleResponse(UUID id, String title, String category, String content, Boolean published, Instant createdAt, Instant updatedAt) {}

record RuleRequest(
        @NotNull UUID parameterId,
        @NotNull AlertOperator operator,
        @NotBlank String thresholdValue,
        @NotNull AlertSeverity severity,
        @NotBlank String message,
        @NotBlank String recommendation
) {}
record RuleResponse(UUID id, UUID parameterId, AlertOperator operator, String thresholdValue, AlertSeverity severity, String message, Boolean isActive, Instant deletedAt) {}
