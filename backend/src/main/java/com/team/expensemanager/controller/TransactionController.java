package com.team.expensemanager.controller;

import com.team.expensemanager.common.ApiResponse;
import com.team.expensemanager.domain.entity.Transaction;
import com.team.expensemanager.service.TransactionService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.security.oauth2.jwt.Jwt;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/v1/transactions")
@RequiredArgsConstructor
public class TransactionController {

  private final TransactionService transactionService;

  private Long uid(Jwt jwt) {
    return Long.valueOf(jwt.getSubject());
  }

  @GetMapping
  public ApiResponse<?> list(@AuthenticationPrincipal Jwt jwt,
                             @RequestParam(defaultValue = "0") int page,
                             @RequestParam(defaultValue = "20") int size) {
    return ApiResponse.ok(transactionService.list(uid(jwt), page, size));
  }

  @PostMapping
  public ApiResponse<?> create(@AuthenticationPrincipal Jwt jwt,
                               @RequestBody @Valid Transaction tx) {
    return ApiResponse.ok("CREATED", transactionService.create(uid(jwt), tx));
  }

  @PutMapping("/{id}")
  public ApiResponse<?> update(@AuthenticationPrincipal Jwt jwt,
                               @PathVariable Long id,
                               @RequestBody @Valid Transaction tx) {
    return ApiResponse.ok("UPDATED", transactionService.update(uid(jwt), id, tx));
  }

  @DeleteMapping("/{id}")
  public ApiResponse<?> delete(@AuthenticationPrincipal Jwt jwt, @PathVariable Long id) {
    transactionService.delete(uid(jwt), id);
    return ApiResponse.ok("DELETED", java.util.Map.of("id", id));
  }
}
