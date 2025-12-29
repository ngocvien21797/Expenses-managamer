package com.team.expensemanager.service;

import com.team.expensemanager.domain.entity.Category;
import com.team.expensemanager.domain.enums.TxType;
import com.team.expensemanager.exception.ApiException;
import com.team.expensemanager.repository.CategoryRepository;
import com.team.expensemanager.repository.TransactionRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Instant;
import java.util.List;

@Service
@RequiredArgsConstructor
public class CategoryService {

  private final CategoryRepository categoryRepository;
  private final TransactionRepository transactionRepository;

  public List<Category> list(Long userId, String type) {
    if (type == null || type.isBlank()) {
      return categoryRepository.findByUserIdOrderByNameAsc(userId);
    }
    TxType t = TxType.valueOf(type);
    return categoryRepository.findByUserIdAndTypeOrderByNameAsc(userId, t);
  }

  public Category create(Long userId, Category req) {
    req.setId(null);
    req.setUserId(userId);
    req.setCreatedAt(Instant.now());
    return categoryRepository.save(req);
  }

  @Transactional
  public Category update(Long userId, Long id, Category req) {
    Category ex = categoryRepository.findByIdAndUserId(id, userId)
        .orElseThrow(() -> ApiException.notFound("CATEGORY_NOT_FOUND"));

    if (Boolean.TRUE.equals(ex.getIsDefault())) {
      throw ApiException.forbidden("DEFAULT_CATEGORY_CANNOT_EDIT");
    }

    if (req.getName() != null) ex.setName(req.getName());
    if (req.getType() != null) ex.setType(req.getType());
    if (req.getIcon() != null) ex.setIcon(req.getIcon());
    if (req.getColor() != null) ex.setColor(req.getColor());

    return categoryRepository.save(ex);
  }

  @Transactional
  public void delete(Long userId, Long id) {
    Category ex = categoryRepository.findByIdAndUserId(id, userId)
        .orElseThrow(() -> ApiException.notFound("CATEGORY_NOT_FOUND"));

    if (Boolean.TRUE.equals(ex.getIsDefault())) {
      throw ApiException.forbidden("DEFAULT_CATEGORY_CANNOT_DELETE");
    }

    if (transactionRepository.existsByUserIdAndCategory_Id(userId, id)) {
  throw ApiException.badRequest("CATEGORY_IN_USE");
  }


    categoryRepository.delete(ex);
  }
}
