package com.team.expensemanager.controller;

import com.team.expensemanager.common.ApiResponse;
import com.team.expensemanager.service.ReportService;
import lombok.RequiredArgsConstructor;
import org.springframework.format.annotation.DateTimeFormat;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.security.oauth2.jwt.Jwt;
import org.springframework.web.bind.annotation.*;

import java.time.LocalDate;

@RestController
@RequestMapping("/api/v1/reports")
@RequiredArgsConstructor
public class ReportController {

  private final ReportService reportService;

  private Long uid(Jwt jwt) {
    return Long.valueOf(jwt.getSubject());
  }

  @GetMapping("/summary")
  public ApiResponse<?> summary(@AuthenticationPrincipal Jwt jwt,
                                @RequestParam @DateTimeFormat(iso = DateTimeFormat.ISO.DATE) LocalDate from,
                                @RequestParam @DateTimeFormat(iso = DateTimeFormat.ISO.DATE) LocalDate to) {
    return ApiResponse.ok(reportService.summary(uid(jwt), from, to));
  }
}
