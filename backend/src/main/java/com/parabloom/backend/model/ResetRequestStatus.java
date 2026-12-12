package com.parabloom.backend.model;

/** Life cycle of a forgot-password request handled by an administrator. */
public enum ResetRequestStatus {
    PENDING,
    DONE,
    DISMISSED
}
