package com.parabloom.backend.service;

import com.parabloom.backend.dto.ProductDtos.PageDto;
import com.parabloom.backend.dto.ProductDtos.StockAuditDto;
import com.parabloom.backend.model.StockAuditLog;
import com.parabloom.backend.repository.StockAuditLogRepository;
import java.time.Instant;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

/** Records every stock movement so admins can investigate discrepancies. */
@Service
public class StockAuditService {

    private final StockAuditLogRepository repository;

    public StockAuditService(StockAuditLogRepository repository) {
        this.repository = repository;
    }

    @Transactional
    public void record(Long productId, Long variantId, int delta, int stockAfter, String reason) {
        if (delta == 0) {
            return;
        }
        StockAuditLog entry = new StockAuditLog();
        entry.setProductId(productId);
        entry.setVariantId(variantId);
        entry.setDelta(delta);
        entry.setStockAfter(Math.max(stockAfter, 0));
        entry.setReason(reason);
        entry.setCreatedAt(Instant.now());
        repository.save(entry);
    }

    @Transactional(readOnly = true)
    public PageDto<StockAuditDto> latest(int page, int size) {
        int safePage = Math.max(page, 0);
        int safeSize = Math.min(Math.max(size, 1), 100);
        Page<StockAuditLog> result = repository.findAllByOrderByCreatedAtDesc(
                PageRequest.of(safePage, safeSize));
        return new PageDto<>(
                result.getContent().stream()
                        .map(entry -> new StockAuditDto(
                                entry.getId(), entry.getProductId(), entry.getVariantId(), entry.getDelta(),
                                entry.getStockAfter(), entry.getReason(), entry.getCreatedAt()))
                        .toList(),
                result.getNumber(),
                result.getSize(),
                result.getTotalElements(),
                result.getTotalPages(),
                result.hasNext(),
                result.isFirst(),
                result.isLast());
    }
}
