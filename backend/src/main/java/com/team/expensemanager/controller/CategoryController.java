package com.team.expensemanager.controller;

import com.team.expensemanager.common.ApiResponse;
import com.team.expensemanager.domain.entity.Category;
import com.team.expensemanager.exception.ApiException;
import com.team.expensemanager.service.CategoryService;
import lombok.RequiredArgsConstructor;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;

import java.util.Map;

@RestController
@RequestMapping("/api/v1/categories")
@RequiredArgsConstructor
public class CategoryController {

  private final CategoryService categoryService;

  private Long currentUserId(Authentication auth) {
    if (auth == null || !auth.isAuthenticated()) throw ApiException.unauthorized("UNAUTHORIZED");

    if (auth.getPrincipal() instanceof org.springframework.security.oauth2.jwt.Jwt jwt) {
      return Long.valueOf(jwt.getSubject());
    }
    if (auth.getPrincipal() instanceof String s) {
      return Long.valueOf(s);
    }
    throw ApiException.unauthorized("CANNOT_READ_USER");
  }

  // GET /api/v1/categories?type=EXPENSE (optional)
  @GetMapping
  public ApiResponse<?> list(Authentication auth, @RequestParam(required = false) String type) {
    Long userId = currentUserId(auth);
    return ApiResponse.ok("OK", categoryService.list(userId, type));
  }

  @PostMapping
  public ApiResponse<?> create(Authentication auth, @RequestBody Category req) {
    Long userId = currentUserId(auth);
    return ApiResponse.ok("CREATED", categoryService.create(userId, req));
  }

  // ✅ UPDATE
  @PutMapping("/{id}")
  public ApiResponse<?> update(Authentication auth, @PathVariable Long id, @RequestBody Category req) {
    Long userId = currentUserId(auth);
    return ApiResponse.ok("UPDATED", categoryService.update(userId, id, req));
  }

  // ✅ DELETE
  @DeleteMapping("/{id}")
  public ApiResponse<?> delete(Authentication auth, @PathVariable Long id) {
    Long userId = currentUserId(auth);
    categoryService.delete(userId, id);
    return ApiResponse.ok("DELETED", Map.of("id", id));
  }
}
