package com.utihealth;

import jakarta.persistence.*;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;
import org.hibernate.annotations.CreationTimestamp;
import org.hibernate.annotations.UpdateTimestamp;

import java.math.BigDecimal;
import java.time.Instant;
import java.util.UUID;

enum Role { USER, ADMIN }
enum DataType { NUMBER, ENUM, BOOLEAN }
enum RiskLevel { LOW, MODERATE, HIGH, CRITICAL }
enum AlertSeverity { LOW, MEDIUM, HIGH, CRITICAL }
enum AlertStatus { ACTIVE, ACKNOWLEDGED, RESOLVED }
enum AlertOperator { GT, LT, GTE, LTE, EQ }

@Getter
@Setter
@NoArgsConstructor
@Entity
@Table(name = "users")
class User {
    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    private UUID id;

    @Column(nullable = false, unique = true, columnDefinition = "TEXT")
    private String email;

    @Column(name = "password_hash", nullable = false, columnDefinition = "TEXT")
    private String passwordHash;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false, columnDefinition = "TEXT")
    private Role role = Role.USER;

    @CreationTimestamp
    private Instant createdAt;

    @UpdateTimestamp
    private Instant updatedAt;
}

@Getter
@Setter
@NoArgsConstructor
@Entity
@Table(name = "health_profiles")
class HealthProfile {
    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    private UUID id;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "user_id")
    private User user;

    private Integer age;

    @Column(columnDefinition = "TEXT")
    private String gender;

    private BigDecimal heightCm;
    private BigDecimal weightKg;
    private Integer dailyWaterGoalMl;

    @CreationTimestamp
    private Instant createdAt;

    @UpdateTimestamp
    private Instant updatedAt;
}

@Getter
@Setter
@NoArgsConstructor
@Entity
@Table(name = "conditions")
class Condition {
    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    private UUID id;

    @Column(nullable = false, columnDefinition = "TEXT")
    private String name;
}

@Getter
@Setter
@NoArgsConstructor
@Entity
@Table(name = "user_conditions")
class UserCondition {
    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    private UUID id;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "user_id")
    private User user;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "condition_id")
    private Condition condition;
}

@Getter
@Setter
@NoArgsConstructor
@Entity
@Table(name = "risk_assessments")
class RiskAssessment {
    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    private UUID id;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "user_id")
    private User user;

    private Integer score;

    @Enumerated(EnumType.STRING)
    @Column(columnDefinition = "TEXT")
    private RiskLevel riskLevel;

    @CreationTimestamp
    private Instant createdAt;
}

@Getter
@Setter
@NoArgsConstructor
@Entity
@Table(name = "parameter_definitions")
class ParameterDefinition {
    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    private UUID id;

    @Column(nullable = false, columnDefinition = "TEXT")
    private String name;

    @Column(columnDefinition = "TEXT")
    private String unit;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false, columnDefinition = "TEXT")
    private DataType dataType;

    private Boolean isActive = true;

    @CreationTimestamp
    private Instant createdAt;
}

@Getter
@Setter
@NoArgsConstructor
@Entity
@Table(name = "monitoring_sessions")
class MonitoringSession {
    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    private UUID id;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "user_id")
    private User user;

    private Integer riskScore;

    @Enumerated(EnumType.STRING)
    @Column(columnDefinition = "TEXT")
    private RiskLevel riskLevel;

    @CreationTimestamp
    private Instant createdAt;
}

@Getter
@Setter
@NoArgsConstructor
@Entity
@Table(name = "parameter_values")
class ParameterValue {
    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    private UUID id;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "session_id")
    private MonitoringSession session;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "parameter_id")
    private ParameterDefinition parameter;

    @Column(nullable = false, columnDefinition = "TEXT")
    private String valueString;

    @CreationTimestamp
    private Instant createdAt;
}

@Getter
@Setter
@NoArgsConstructor
@Entity
@Table(name = "alert_rules")
class AlertRule {
    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    private UUID id;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "parameter_id")
    private ParameterDefinition parameter;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false, columnDefinition = "TEXT")
    private AlertOperator operator;

    @Column(nullable = false, columnDefinition = "TEXT")
    private String thresholdValue;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false, columnDefinition = "TEXT")
    private AlertSeverity severity;

    @Column(nullable = false, columnDefinition = "TEXT")
    private String message;

    private Boolean isActive = true;
    private Instant deletedAt;
}

@Getter
@Setter
@NoArgsConstructor
@Entity
@Table(name = "alerts")
class Alert {
    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    private UUID id;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "user_id")
    private User user;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "rule_id")
    private AlertRule rule;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false, columnDefinition = "TEXT")
    private AlertSeverity severity;

    @Column(nullable = false, columnDefinition = "TEXT")
    private String message;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false, columnDefinition = "TEXT")
    private AlertStatus status = AlertStatus.ACTIVE;

    @CreationTimestamp
    private Instant createdAt;
}

@Getter
@Setter
@NoArgsConstructor
@Entity
@Table(name = "recommendation_templates")
class RecommendationTemplate {
    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    private UUID id;

    @OneToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "rule_id")
    private AlertRule rule;

    @Column(nullable = false, columnDefinition = "TEXT")
    private String message;
}

@Getter
@Setter
@NoArgsConstructor
@Entity
@Table(name = "educational_content")
class EducationalContent {
    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    private UUID id;

    @Column(nullable = false, columnDefinition = "TEXT")
    private String title;

    @Column(nullable = false, columnDefinition = "TEXT")
    private String category;

    @Column(nullable = false, columnDefinition = "TEXT")
    private String content;

    private Boolean published = false;

    @CreationTimestamp
    private Instant createdAt;

    @UpdateTimestamp
    private Instant updatedAt;
}
