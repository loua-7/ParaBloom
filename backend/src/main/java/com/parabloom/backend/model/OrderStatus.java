package com.parabloom.backend.model;

public enum OrderStatus {
    RECEIVED(0),
    PREPARING(1),
    IN_DELIVERY(2),
    DELIVERED(3),
    CANCELLED(-1);

    private final int step;

    OrderStatus(int step) {
        this.step = step;
    }

    public int step() {
        return step;
    }

    public boolean finished() {
        return this == DELIVERED;
    }

    public boolean cancellable() {
        return this == RECEIVED;
    }
}
