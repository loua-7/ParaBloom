package com.parabloom.backend.repository;

import com.parabloom.backend.model.StockAuditLog;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;

public interface StockAuditLogRepository extends JpaRepository<StockAuditLog, Long> {

    Page<StockAuditLog> findAllByOrderByCreatedAtDesc(Pageable pageable);
}
