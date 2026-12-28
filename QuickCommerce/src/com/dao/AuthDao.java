package com.dao;

import com.enums.Role;
import com.exception.InvalidCredentialsException;
import com.model.Customer;

public interface AuthDao {
    Role login(String username, String password) throws InvalidCredentialsException;
    void customerSignUp(Customer customer);
    void managerSignUp(String username, String password, String contact, String email, String name, int darkStoreId);
    void riderSignUp(String username, String password, String contact, String email, String name, String vehicleNumber, int darkStoreId);
}