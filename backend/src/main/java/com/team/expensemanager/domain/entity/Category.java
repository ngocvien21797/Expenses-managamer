package com.team.expensemanager.domain.entity;

import com.fasterxml.jackson.annotation.JsonIgnoreProperties;
import com.fasterxml.jackson.annotation.JsonProperty;
import com.team.expensemanager.domain.enums.TxType;
import jakarta.persistence.*;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;
import lombok.Getter;
import lombok.Setter;

import java.time.Instant;

@JsonIgnoreProperties({"hibernateLazyInitializer", "handler"})
@Entity
@Table(name = "categories")
@Getter
@Setter
public class Category {

  @Id
  @GeneratedValue(strategy = GenerationType.IDENTITY)
  private Long id;

  @JsonProperty(access = JsonProperty.Access.READ_ONLY)
  @Column(name = "user_id", nullable = false)
  private Long userId;

  @NotBlank
  @Size(max = 80)
  @Column(nullable = false, length = 80)
  private String name;

  @NotNull
  @Enumerated(EnumType.STRING)
  @Column(nullable = false, length = 20)
  private TxType type;

  @Size(max = 16)
  @Column(length = 16)
  private String icon;

  @Size(max = 32)
  @Column(length = 32)
  private String color;

  // dùng primitive boolean để khỏi null
  @Column(name = "is_default", nullable = false, columnDefinition = "boolean default false")
  private boolean isDefault = false;

  @JsonProperty(access = JsonProperty.Access.READ_ONLY)
  @Column(name = "created_at", nullable = false, updatable = false)
  private Instant createdAt;

  @PrePersist
  void prePersist() {
    if (createdAt == null) createdAt = Instant.now();
  }

  // ✅ Compatibility: giữ cho CategoryService đang gọi getIsDefault()/setIsDefault() không bị lỗi
  // ✅ Đồng thời ép JSON key là "isDefault"
  @JsonProperty("isDefault")
  public boolean getIsDefault() {
    return isDefault;
  }

  @JsonProperty("isDefault")
  public void setIsDefault(boolean isDefault) {
    this.isDefault = isDefault;
  }
}
