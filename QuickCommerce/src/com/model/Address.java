package com.model;

public class Address {
    private long id;
    private String street;
    private String city;
    private String state;
    private String pincode;

    public Address() {
    }

    public long getId() { return id; }
    public void setId(long id) { this.id = id; }

    public String getStreet() { return street; }
    public void setStreet(String street) { this.street = street; }

    public String getCity() { return city; }
    public void setCity(String city) { this.city = city; }

    public String getState() { return state; }
    public void setState(String state) { this.state = state; }

    public String getPincode() { return pincode; }
    public void setPincode(String pincode) { this.pincode = pincode; }
}