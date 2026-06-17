package com.food.model;

import java.sql.Timestamp;

public class Delivery {
    private int id;
    private int orderId;
    private Integer deliveryAgentId;
    private Timestamp pickupTime;
    private Timestamp deliveredTime;
    private String status;
    private String deliveryNotes;
    private Timestamp createdAt;

    private String orderNumber;
    private String customerName;
    private String customerAddress;
    private String customerPhone;
    private String restaurantName;
    private String restaurantAddress;
    private String agentName;
    private String agentPhone;

    public int getId() { return id; }
    public void setId(int id) { this.id = id; }
    public int getOrderId() { return orderId; }
    public void setOrderId(int orderId) { this.orderId = orderId; }
    public Integer getDeliveryAgentId() { return deliveryAgentId; }
    public void setDeliveryAgentId(Integer deliveryAgentId) { this.deliveryAgentId = deliveryAgentId; }
    public Timestamp getPickupTime() { return pickupTime; }
    public void setPickupTime(Timestamp pickupTime) { this.pickupTime = pickupTime; }
    public Timestamp getDeliveredTime() { return deliveredTime; }
    public void setDeliveredTime(Timestamp deliveredTime) { this.deliveredTime = deliveredTime; }
    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }
    public String getDeliveryNotes() { return deliveryNotes; }
    public void setDeliveryNotes(String deliveryNotes) { this.deliveryNotes = deliveryNotes; }
    public Timestamp getCreatedAt() { return createdAt; }
    public void setCreatedAt(Timestamp createdAt) { this.createdAt = createdAt; }
    public String getOrderNumber() { return orderNumber; }
    public void setOrderNumber(String orderNumber) { this.orderNumber = orderNumber; }
    public String getCustomerName() { return customerName; }
    public void setCustomerName(String customerName) { this.customerName = customerName; }
    public String getCustomerAddress() { return customerAddress; }
    public void setCustomerAddress(String customerAddress) { this.customerAddress = customerAddress; }
    public String getCustomerPhone() { return customerPhone; }
    public void setCustomerPhone(String customerPhone) { this.customerPhone = customerPhone; }
    public String getRestaurantName() { return restaurantName; }
    public void setRestaurantName(String restaurantName) { this.restaurantName = restaurantName; }
    public String getRestaurantAddress() { return restaurantAddress; }
    public void setRestaurantAddress(String restaurantAddress) { this.restaurantAddress = restaurantAddress; }
    public String getAgentName() { return agentName; }
    public void setAgentName(String agentName) { this.agentName = agentName; }
    public String getAgentPhone() { return agentPhone; }
    public void setAgentPhone(String agentPhone) { this.agentPhone = agentPhone; }
}
