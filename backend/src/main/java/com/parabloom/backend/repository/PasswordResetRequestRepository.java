package com.parabloom.backend.repository;

import com.parabloom.backend.model.PasswordResetRequest;
import com.parabloom.backend.model.ResetRequestStatus;
import java.util.Optional;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;

public interface PasswordResetRequestRepository extends JpaRepository<PasswordResetRequest, Long> {

    Optional<PasswordResetRequest> findFirstByEmailIgnoreCaseAndStatus(String email, ResetRequestStatus status);

    Page<PasswordResetRequest> findByStatus(ResetRequestStatus status, Pageable pageable);

    long countByStatus(ResetRequestStatus status);
}
