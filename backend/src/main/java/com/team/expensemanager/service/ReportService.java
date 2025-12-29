package com.team.expensemanager.service;

import com.team.expensemanager.domain.enums.TxType;
import com.team.expensemanager.repository.TransactionRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.*;

@Service
@RequiredArgsConstructor
public class ReportService {

  private final TransactionRepository transactionRepository;

  public Map<String, Object> summary(Long userId, LocalDate from, LocalDate to) {
    LocalDateTime fromDt = from.atStartOfDay();
    LocalDateTime toDt = to.plusDays(1).atStartOfDay().minusSeconds(1);

    BigDecimal income = transactionRepository.sumAmount(userId, TxType.INCOME, fromDt, toDt);
    BigDecimal expense = transactionRepository.sumAmount(userId, TxType.EXPENSE, fromDt, toDt);
    BigDecimal balance = income.subtract(expense);

    List<Object[]> raw = transactionRepository.sumExpenseByCategory(userId, fromDt, toDt);
    List<Map<String, Object>> byCategory = new ArrayList<>();
    for (Object[] r : raw) {
      Map<String, Object> m = new LinkedHashMap<>();
      m.put("categoryId", r[0]);
      m.put("categoryName", r[1]);
      m.put("icon", r[2]);
      m.put("color", r[3]);
      m.put("amount", r[4]);
      byCategory.add(m);
    }

    Map<String, Object> res = new LinkedHashMap<>();
    res.put("from", from);
    res.put("to", to);
    res.put("totalIncome", income);
    res.put("totalExpense", expense);
    res.put("balance", balance);
    res.put("expenseByCategory", byCategory);
    return res;
  }
}
