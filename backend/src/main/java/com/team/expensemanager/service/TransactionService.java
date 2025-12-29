package com.team.expensemanager.service;

import com.team.expensemanager.domain.entity.Transaction;
import com.team.expensemanager.exception.ApiException;
import com.team.expensemanager.repository.CategoryRepository;
import com.team.expensemanager.repository.TransactionRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.*;
import org.springframework.stereotype.Service;

import java.time.Instant;

@Service
@RequiredArgsConstructor
public class TransactionService {

  private final TransactionRepository transactionRepository;
  private final CategoryRepository categoryRepository;

  public Page<Transaction> list(Long userId, int page, int size) {
    return transactionRepository.findByUserIdOrderByOccurredAtDesc(
        userId, PageRequest.of(page, size)
    );
  }

  public Transaction create(Long userId, Transaction tx) {
    Long catId = (tx.getCategory() != null) ? tx.getCategory().getId() : null;
    if (catId == null) throw ApiException.badRequest("category.id is required");

    tx.setId(null);
    tx.setUserId(userId);
    tx.setCategory(categoryRepository.getReferenceById(catId));
    tx.setCreatedAt(Instant.now());

    Transaction saved = transactionRepository.save(tx);

    // ✅ reload kèm category để Jackson serialize được (không dính lazy proxy)
    return transactionRepository.findWithCategoryByIdAndUserId(saved.getId(), userId)
        .orElse(saved);
  }

  public Transaction update(Long userId, Long id, Transaction req) {
    Transaction ex = transactionRepository.findByIdAndUserId(id, userId)
        .orElseThrow(() -> ApiException.notFound("TRANSACTION_NOT_FOUND"));

    Long catId = (req.getCategory() != null) ? req.getCategory().getId() : null;
    if (catId == null) throw ApiException.badRequest("category.id is required");

    ex.setCategory(categoryRepository.getReferenceById(catId));
    ex.setType(req.getType());
    ex.setAmount(req.getAmount());
    ex.setNote(req.getNote());
    ex.setOccurredAt(req.getOccurredAt());

    Transaction saved = transactionRepository.save(ex);

    // ✅ reload kèm category
    return transactionRepository.findWithCategoryByIdAndUserId(saved.getId(), userId)
        .orElse(saved);
  }

  public void delete(Long userId, Long id) {
    Transaction ex = transactionRepository.findByIdAndUserId(id, userId)
        .orElseThrow(() -> ApiException.notFound("TRANSACTION_NOT_FOUND"));
    transactionRepository.delete(ex);
  }
}
