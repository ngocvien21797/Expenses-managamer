package com.team.expensemanager.repository;

import com.team.expensemanager.domain.entity.Category;
import com.team.expensemanager.domain.enums.TxType;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;
import java.util.Optional;

public interface CategoryRepository extends JpaRepository<Category, Long> {

  List<Category> findByUserIdOrderByNameAsc(Long userId);

  // optional: filter theo type (Thu/Chi)
  List<Category> findByUserIdAndTypeOrderByNameAsc(Long userId, TxType type);

  Optional<Category> findByIdAndUserId(Long id, Long userId);
}
