package com.team.expensemanager.repository;

import com.team.expensemanager.domain.entity.Transaction;
import com.team.expensemanager.domain.enums.TxType;
import org.springframework.data.domain.*;
import org.springframework.data.jpa.repository.*;
import org.springframework.data.repository.query.Param;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.List;
import java.util.Optional;

public interface TransactionRepository extends JpaRepository<Transaction, Long> {
  boolean existsByUserIdAndCategory_Id(Long userId, Long categoryId);


  // list có load category để trả JSON ổn
  @EntityGraph(attributePaths = {"category"})
  Page<Transaction> findByUserIdOrderByOccurredAtDesc(Long userId, Pageable pageable);

  Optional<Transaction> findByIdAndUserId(Long id, Long userId);

  // ✅ thêm cái này: load 1 transaction kèm category để trả response sau create/update
  @EntityGraph(attributePaths = {"category"})
  Optional<Transaction> findWithCategoryByIdAndUserId(Long id, Long userId);

  @Query("""
    select coalesce(sum(t.amount), 0)
    from Transaction t
    where t.userId = :userId
      and t.type = :type
      and t.occurredAt between :from and :to
  """)
  BigDecimal sumAmount(@Param("userId") Long userId,
                       @Param("type") TxType type,
                       @Param("from") LocalDateTime from,
                       @Param("to") LocalDateTime to);

  @Query("""
    select c.id, c.name, c.icon, c.color, coalesce(sum(t.amount), 0)
    from Transaction t
    join t.category c
    where t.userId = :userId
      and t.type = com.team.expensemanager.domain.enums.TxType.EXPENSE
      and t.occurredAt between :from and :to
    group by c.id, c.name, c.icon, c.color
    order by coalesce(sum(t.amount), 0) desc
  """)
  List<Object[]> sumExpenseByCategory(@Param("userId") Long userId,
                                      @Param("from") LocalDateTime from,
                                      @Param("to") LocalDateTime to);

  @Query("""
    select coalesce(sum(t.amount), 0)
    from Transaction t
    where t.userId = :userId
      and t.type = com.team.expensemanager.domain.enums.TxType.EXPENSE
      and t.occurredAt between :from and :to
      and (:categoryId is null or t.category.id = :categoryId)
  """)
  BigDecimal sumExpenseForBudget(@Param("userId") Long userId,
                                 @Param("from") LocalDateTime from,
                                 @Param("to") LocalDateTime to,
                                 @Param("categoryId") Long categoryId);
}
