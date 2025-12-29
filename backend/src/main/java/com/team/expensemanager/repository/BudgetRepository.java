package com.team.expensemanager.repository;

import com.team.expensemanager.domain.entity.Budget;
import com.team.expensemanager.domain.enums.BudgetPeriod;
import org.springframework.data.jpa.repository.EntityGraph;
import org.springframework.data.jpa.repository.JpaRepository;

import java.time.LocalDate;
import java.util.List;
import java.util.Optional;

public interface BudgetRepository extends JpaRepository<Budget, Long> {

  // dùng cho createOrUpdate() khi category = null (ngân sách tổng)
  @EntityGraph(attributePaths = {"category"})
  Optional<Budget> findByUserIdAndPeriodAndMonthStartAndCategoryIsNull(
      Long userId, BudgetPeriod period, LocalDate monthStart
  );

  // dùng cho createOrUpdate() khi category != null (ngân sách theo danh mục)
  @EntityGraph(attributePaths = {"category"})
  Optional<Budget> findByUserIdAndPeriodAndMonthStartAndCategory_Id(
      Long userId, BudgetPeriod period, LocalDate monthStart, Long categoryId
  );

  // list budgets theo tháng
  @EntityGraph(attributePaths = {"category"})
  List<Budget> findByUserIdAndMonthStartOrderByIdDesc(Long userId, LocalDate monthStart);

  // delete / check ownership
  @EntityGraph(attributePaths = {"category"})
  Optional<Budget> findByIdAndUserId(Long id, Long userId);

  // ✅ cái này để fix "Could not initialize proxy Category#... - no session" khi trả JSON sau save
  @EntityGraph(attributePaths = {"category"})
  Optional<Budget> findWithCategoryByIdAndUserId(Long id, Long userId);
}
