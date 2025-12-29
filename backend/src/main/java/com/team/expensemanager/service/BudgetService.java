package com.team.expensemanager.service;

import com.team.expensemanager.domain.entity.Budget;
import com.team.expensemanager.domain.entity.Category;
import com.team.expensemanager.domain.enums.BudgetPeriod;
import com.team.expensemanager.exception.ApiException;
import com.team.expensemanager.repository.BudgetRepository;
import com.team.expensemanager.repository.CategoryRepository;
import com.team.expensemanager.repository.TransactionRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.time.Instant;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.*;

@Service
@RequiredArgsConstructor
public class BudgetService {

  private final BudgetRepository budgetRepository;
  private final CategoryRepository categoryRepository;
  private final TransactionRepository transactionRepository;

  private LocalDate normalizeMonthStart(LocalDate d) {
    return LocalDate.of(d.getYear(), d.getMonth(), 1);
  }

  private LocalDateTime monthFrom(LocalDate monthStart) {
    return monthStart.atStartOfDay();
  }

  private LocalDateTime monthTo(LocalDate monthStart) {
    var end = monthStart.plusMonths(1).minusDays(1);
    return end.atTime(23, 59, 59);
  }

  @Transactional
  public Budget createOrUpdate(Long userId, Budget req) {
    if (req.getAmount() == null || req.getAmount().compareTo(BigDecimal.ZERO) <= 0) {
      throw ApiException.badRequest("amount must be > 0");
    }
    if (req.getPeriod() == null) req.setPeriod(BudgetPeriod.MONTH);
    if (req.getMonthStart() == null) throw ApiException.badRequest("monthStart is required");

    LocalDate monthStart = normalizeMonthStart(req.getMonthStart());
    req.setMonthStart(monthStart);

    Long catId = (req.getCategory() != null) ? req.getCategory().getId() : null;

    Optional<Budget> existed = (catId == null)
        ? budgetRepository.findByUserIdAndPeriodAndMonthStartAndCategoryIsNull(userId, req.getPeriod(), monthStart)
        : budgetRepository.findByUserIdAndPeriodAndMonthStartAndCategory_Id(userId, req.getPeriod(), monthStart, catId);

    Budget b = existed.orElseGet(Budget::new);

    b.setUserId(userId);
    b.setPeriod(req.getPeriod());
    b.setMonthStart(monthStart);
    b.setAmount(req.getAmount());
    b.setIsActive(req.getIsActive() != null ? req.getIsActive() : true);
    if (b.getCreatedAt() == null) b.setCreatedAt(Instant.now());

    // ✅ IMPORTANT: đừng getReferenceById (ra proxy dễ dính no-session lúc trả JSON)
    if (catId != null) {
      Category cat = categoryRepository.findByIdAndUserId(catId, userId)
        .orElseThrow(() -> ApiException.forbidden("CATEGORY_NOT_OWNED"));
         b.setCategory(cat);
    } else {
      b.setCategory(null); // budget tổng
    }

    // save ok
    return budgetRepository.save(b);
  }

  /**
   * Trả List<Map> để frontend dễ xài + né proxy serialize.
   */
  @Transactional(readOnly = true)
  public List<Map<String, Object>> listWithProgress(Long userId, LocalDate monthStart) {
    LocalDate ms = normalizeMonthStart(monthStart);

    // NOTE: nếu repo của m chưa fetch category thì vẫn OK vì tao không trả entity category nữa
    var budgets = budgetRepository.findByUserIdAndMonthStartOrderByIdDesc(userId, ms);

    LocalDateTime from = monthFrom(ms);
    LocalDateTime to = monthTo(ms);

    List<Map<String, Object>> out = new ArrayList<>();

    for (Budget b : budgets) {
      Long categoryId = (b.getCategory() != null) ? b.getCategory().getId() : null;

      BigDecimal spent = transactionRepository.sumExpenseForBudget(userId, from, to, categoryId);
      if (spent == null) spent = BigDecimal.ZERO;

      BigDecimal amount = (b.getAmount() != null) ? b.getAmount() : BigDecimal.ZERO;
      BigDecimal remaining = amount.subtract(spent);

      double percent = (amount.compareTo(BigDecimal.ZERO) == 0)
          ? 0.0
          : spent.multiply(BigDecimal.valueOf(100))
              .divide(amount, 2, RoundingMode.HALF_UP)
              .doubleValue();

      boolean exceeded = spent.compareTo(amount) > 0;

      Map<String, Object> m = new LinkedHashMap<>();
      m.put("id", b.getId());
      m.put("period", b.getPeriod() != null ? b.getPeriod().name() : null);
      m.put("monthStart", b.getMonthStart() != null ? b.getMonthStart().toString() : null);
      m.put("amount", amount);
      m.put("isActive", b.getIsActive());

      // ✅ FIX TRIỆT ĐỂ: category -> map, KHÔNG trả entity/proxy
      if (b.getCategory() == null) {
        m.put("category", null);
        m.put("isTotal", true);
      } else {
        Category c = b.getCategory();
        Map<String, Object> cm = new LinkedHashMap<>();
        cm.put("id", c.getId());
        cm.put("name", c.getName());
        cm.put("icon", c.getIcon());
        cm.put("color", c.getColor());
        cm.put("type", c.getType() != null ? c.getType().name() : null);
        m.put("category", cm);
        m.put("isTotal", false);
      }

      m.put("spent", spent);
      m.put("remaining", remaining);
      m.put("percent", percent);
      m.put("exceeded", exceeded);

      out.add(m);
    }

    return out;
  }

  @Transactional
  public void delete(Long userId, Long id) {
    Budget b = budgetRepository.findByIdAndUserId(id, userId)
        .orElseThrow(() -> ApiException.notFound("BUDGET_NOT_FOUND"));
    budgetRepository.delete(b);
  }
}
