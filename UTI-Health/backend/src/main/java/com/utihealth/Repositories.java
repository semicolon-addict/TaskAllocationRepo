package com.utihealth;

import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.Collection;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

interface UserRepository extends JpaRepository<User, UUID> {
    Optional<User> findByEmail(String email);
    boolean existsByEmail(String email);
}

interface HealthProfileRepository extends JpaRepository<HealthProfile, UUID> {
    Optional<HealthProfile> findByUserId(UUID userId);
}

interface ConditionRepository extends JpaRepository<Condition, UUID> {
    List<Condition> findByNameIn(Collection<String> names);
}

interface UserConditionRepository extends JpaRepository<UserCondition, UUID> {
    List<UserCondition> findByUserId(UUID userId);
    void deleteByUserId(UUID userId);
}

interface RiskAssessmentRepository extends JpaRepository<RiskAssessment, UUID> {
    Optional<RiskAssessment> findFirstByUserIdOrderByCreatedAtDesc(UUID userId);
}

interface ParameterDefinitionRepository extends JpaRepository<ParameterDefinition, UUID> {
    List<ParameterDefinition> findByIsActiveTrueOrderByNameAsc();
    Optional<ParameterDefinition> findByName(String name);
}

interface MonitoringSessionRepository extends JpaRepository<MonitoringSession, UUID> {
    Optional<MonitoringSession> findFirstByUserIdOrderByCreatedAtDesc(UUID userId);
    Page<MonitoringSession> findByUserIdOrderByCreatedAtDesc(UUID userId, Pageable pageable);
}

interface ParameterValueRepository extends JpaRepository<ParameterValue, UUID> {
    List<ParameterValue> findBySessionId(UUID sessionId);
    List<ParameterValue> findBySessionIdIn(Collection<UUID> sessionIds);
}

interface AlertRuleRepository extends JpaRepository<AlertRule, UUID> {
    List<AlertRule> findByIsActiveTrueAndDeletedAtIsNull();
}

interface AlertRepository extends JpaRepository<Alert, UUID> {
    List<Alert> findByUserIdOrderByCreatedAtDesc(UUID userId);
    List<Alert> findByUserIdAndStatusOrderByCreatedAtDesc(UUID userId, AlertStatus status);
}

interface RecommendationTemplateRepository extends JpaRepository<RecommendationTemplate, UUID> {
    Optional<RecommendationTemplate> findByRuleId(UUID ruleId);
    List<RecommendationTemplate> findByRuleIdIn(Collection<UUID> ruleIds);
}

interface EducationalContentRepository extends JpaRepository<EducationalContent, UUID> {
    Page<EducationalContent> findByPublishedTrueOrderByCreatedAtDesc(Pageable pageable);
    Optional<EducationalContent> findByIdAndPublishedTrue(UUID id);
}
