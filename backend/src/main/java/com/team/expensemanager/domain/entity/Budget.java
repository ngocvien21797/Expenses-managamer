package com.team.expensemanager.domain.entity;

import com.fasterxml.jackson.annotation.JsonIgnoreProperties;
import com.fasterxml.jackson.annotation.JsonProperty;
import com.team.expensemanager.domain.enums.BudgetPeriod;
import jakarta.persistence.*;
import jakarta.validation.constraints.NotNull;
import lombok.Getter;
import lombok.Setter;

import java.math.BigDecimal;
import java.time.Instant;
import java.time.LocalDate;

@JsonIgnoreProperties({"hibernateLazyInitializer", "handler"})
@Entity
@Table(name = "budgets")
@Getter @Setter
public class Budget {

  @Id
  @GeneratedValue(strategy = GenerationType.IDENTITY)
  private Long id;

  @JsonProperty(access = JsonProperty.Access.READ_ONLY)
  @Column(name = "user_id", nullable = false)
  private Long userId;

  @ManyToOne(fetch = FetchType.LAZY)
  @JoinColumn(name = "category_id")
  private Category category; // null = ngân sách tổng

  @NotNull
  @Enumerated(EnumType.STRING)
  @Column(nullable = false, length = 16)
  private BudgetPeriod period; // MONTH/WEEK

  @NotNull
  @Column(name = "month_start", nullable = false)
  private LocalDate monthStart; // YYYY-MM-01

  @NotNull
  @Column(nullable = false, precision = 18, scale = 2)
  private BigDecimal amount;

  @Column(name = "is_active", nullable = false)
  private Boolean isActive = true;

  @JsonProperty(access = JsonProperty.Access.READ_ONLY)
  @Column(name = "created_at")
  private Instant createdAt;
}
