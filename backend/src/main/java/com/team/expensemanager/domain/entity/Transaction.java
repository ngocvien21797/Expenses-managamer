package com.team.expensemanager.domain.entity;

import com.fasterxml.jackson.annotation.JsonIgnoreProperties;
import com.fasterxml.jackson.annotation.JsonProperty;
import com.team.expensemanager.domain.enums.TxType;
import jakarta.persistence.*;
import jakarta.validation.constraints.*;
import lombok.Getter;
import lombok.Setter;

import java.math.BigDecimal;
import java.time.Instant;
import java.time.LocalDateTime;

@JsonIgnoreProperties({"hibernateLazyInitializer", "handler"})
@Entity
@Table(name = "transactions")
@Getter @Setter
public class Transaction {

  @Id
  @GeneratedValue(strategy = GenerationType.IDENTITY)
  private Long id;

  @JsonProperty(access = JsonProperty.Access.READ_ONLY)
  @Column(name = "user_id", nullable = false)
  private Long userId;

  @NotNull
  @ManyToOne(fetch = FetchType.LAZY)
  @JoinColumn(name = "category_id", nullable = false)
  private Category category;

  @NotNull
  @Enumerated(EnumType.STRING)
  @Column(nullable = false)
  private TxType type;

  @NotNull
  @Positive
  @Column(nullable = false, precision = 15, scale = 2)
  private BigDecimal amount;

  @Size(max = 255)
  private String note;

  @NotNull
  @Column(name = "occurred_at", nullable = false)
  private LocalDateTime occurredAt;

  @JsonProperty(access = JsonProperty.Access.READ_ONLY)
  @Column(name = "created_at")
  private Instant createdAt;
}
