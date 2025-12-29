package com.team.expensemanager.controller;

import com.team.expensemanager.common.ApiResponse;
import com.team.expensemanager.domain.entity.Budget;
import com.team.expensemanager.exception.ApiException;
import com.team.expensemanager.service.BudgetService;
import lombok.RequiredArgsConstructor;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;

import java.time.LocalDate;
import java.util.Map;

@RestController
@RequestMapping("/api/v1/budgets")
@RequiredArgsConstructor
public class BudgetController {

  private final BudgetService budgetService;

  private Long currentUserId(Authentication auth) {
    if (auth == null || !auth.isAuthenticated()) throw ApiException.unauthorized("UNAUTHORIZED");

    Object p = auth.getPrincipal();

    // case 1: principal là Jwt (resource server)
    if (p instanceof org.springframework.security.oauth2.jwt.Jwt jwt) {
      return Long.valueOf(jwt.getSubject());
    }

    // case 2: principal là String = userId
    if (p instanceof String s) {
      // nhiều config set principal = "1"
      try { return Long.valueOf(s); } catch (Exception ignored) {}
    }

    // case 3: principal là Long luôn
    if (p instanceof Long l) return l;

    // fallback: auth.getName() đôi khi là userId
    try {
      return Long.valueOf(auth.getName());
    } catch (Exception ignored) {}

    throw ApiException.unauthorized("CANNOT_READ_USER");
  }

  @PostMapping
  public ApiResponse<?> createOrUpdate(Authentication auth, @RequestBody Budget req) {
    Long userId = currentUserId(auth);
    return ApiResponse.ok("CREATED", budgetService.createOrUpdate(userId, req));
  }

  // GET /api/v1/budgets?month=2025-12-01
  @GetMapping
  public ApiResponse<?> list(Authentication auth, @RequestParam String month) {
    Long userId = currentUserId(auth);

    // m gửi YYYY-MM-01 hoặc YYYY-MM-DD đều ok, service sẽ normalize về ngày 01
    LocalDate monthStart = LocalDate.parse(month);

    return ApiResponse.ok("OK", budgetService.listWithProgress(userId, monthStart));
  }

  @DeleteMapping("/{id}")
  public ApiResponse<?> delete(Authentication auth, @PathVariable Long id) {
    Long userId = currentUserId(auth);
    budgetService.delete(userId, id);
    return ApiResponse.ok("DELETED", Map.of("id", id));
  }
}
