package com.team.expensemanager.exception;

import com.team.expensemanager.common.ApiResponse;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.MethodArgumentNotValidException;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;

@RestControllerAdvice
public class GlobalExceptionHandler {

  @ExceptionHandler(ApiException.class)
  public ResponseEntity<?> handleApi(ApiException e) {
    return ResponseEntity.status(e.getStatus())
        .body(ApiResponse.error(e.getMessage(), Map.of()));
  }

  @ExceptionHandler(MethodArgumentNotValidException.class)
  public ResponseEntity<?> handleValid(MethodArgumentNotValidException e) {
    List<Map<String, String>> errors = e.getBindingResult()
        .getFieldErrors()
        .stream()
        .map(fe -> Map.of("field", fe.getField(), "message", fe.getDefaultMessage()))
        .collect(Collectors.toList());

    return ResponseEntity.badRequest()
        .body(ApiResponse.error("VALIDATION_ERROR", Map.of("errors", errors)));
  }

  @ExceptionHandler(Exception.class)
  public ResponseEntity<?> handle(Exception e) {
    return ResponseEntity.status(500)
        .body(ApiResponse.error("INTERNAL_ERROR", Map.of("message", e.getMessage())));
  }
}
