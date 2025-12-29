package com.team.expensemanager.controller;

import com.team.expensemanager.common.ApiResponse;
import com.team.expensemanager.domain.entity.User;
import com.team.expensemanager.repository.UserRepository;
import jakarta.validation.Valid;
import jakarta.validation.constraints.*;
import lombok.RequiredArgsConstructor;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.security.oauth2.jose.jws.MacAlgorithm;
import org.springframework.security.oauth2.jwt.*;
import org.springframework.web.bind.annotation.*;

import java.time.Instant;
import java.time.temporal.ChronoUnit;
import java.util.LinkedHashMap;
import java.util.Map;

@RestController
@RequestMapping("/api/v1/auth")
@RequiredArgsConstructor
public class AuthController {

  private final UserRepository userRepository;
  private final PasswordEncoder passwordEncoder;
  private final JwtEncoder jwtEncoder;

  @Value("${app.jwt.exp-minutes:60}")
  private long expMinutes;

  public record RegisterReq(
      @Email @NotBlank String email,
      @NotBlank @Size(min = 6, max = 72) String password,
      @NotBlank @Size(max = 80) String name
  ) {}

  public record LoginReq(
      @Email @NotBlank String email,
      @NotBlank String password
  ) {}

  @PostMapping("/register")
  public ApiResponse<?> register(@RequestBody @Valid RegisterReq req) {
    String email = req.email().trim().toLowerCase();
    if (userRepository.existsByEmail(email)) {
      return ApiResponse.error("EMAIL_EXISTS", Map.of("email", email));
    }

    User u = new User();
    u.setEmail(email);
    u.setName(req.name().trim());
    u.setPasswordHash(passwordEncoder.encode(req.password()));
    u.setCreatedAt(Instant.now());
    u = userRepository.save(u);

    String token = issueToken(u);

    Map<String, Object> data = new LinkedHashMap<>();
    data.put("token", token);
    data.put("user", Map.of("id", u.getId(), "email", u.getEmail(), "name", u.getName()));
    return ApiResponse.ok("REGISTER_OK", data);
  }

  @PostMapping("/login")
  public ApiResponse<?> login(@RequestBody @Valid LoginReq req) {
    String email = req.email().trim().toLowerCase();
    User u = userRepository.findByEmail(email).orElse(null);

    if (u == null || !passwordEncoder.matches(req.password(), u.getPasswordHash())) {
      return ApiResponse.error("INVALID_CREDENTIALS", Map.of());
    }

    String token = issueToken(u);

    Map<String, Object> data = new LinkedHashMap<>();
    data.put("token", token);
    data.put("user", Map.of("id", u.getId(), "email", u.getEmail(), "name", u.getName()));
    return ApiResponse.ok("LOGIN_OK", data);
  }

  private String issueToken(User u) {
    Instant now = Instant.now();

    JwtClaimsSet claims = JwtClaimsSet.builder()
        .issuer("expense-manager")
        .issuedAt(now)
        .expiresAt(now.plus(expMinutes, ChronoUnit.MINUTES))
        .subject(String.valueOf(u.getId()))   // subject = userId
        .claim("email", u.getEmail())
        .build();

    JwsHeader header = JwsHeader.with(MacAlgorithm.HS256).build();
    return jwtEncoder.encode(JwtEncoderParameters.from(header, claims)).getTokenValue();
  }
}
