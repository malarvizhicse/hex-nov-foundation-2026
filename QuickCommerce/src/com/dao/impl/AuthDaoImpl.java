package com.dao.impl;

import com.dao.AuthDao;
import com.enums.Role;
import com.exception.InvalidCredentialsException;
import com.model.Customer;
import com.repository.AuthRepository;

import java.sql.SQLException;

public class AuthDaoImpl implements AuthDao {
    AuthRepository authRepository = new AuthRepository();

    @Override
    public Role login(String username, String password) throws InvalidCredentialsException {
        return authRepository.login(username, password);
    }

    @Override
    public void customerSignUp(Customer customer) {
        try {
            authRepository.customerSignUp(customer);
            IO.println("Customer SignUp successful! Please login.");
        } catch (SQLException e) {
            IO.println("Signup failed: " + e.getMessage());
        }
    }

    @Override
    public void managerSignUp(String username, String password, String contact, String email, String name, int darkStoreId) {
        try {
            authRepository.managerSignUp(username, password, contact, email, name, darkStoreId);
            IO.println("Store Manager SignUp successful! Please login.");
        } catch (SQLException e) {
            IO.println("Signup failed: " + e.getMessage());
        }
    }

    @Override
    public void riderSignUp(String username, String password, String contact, String email, String name, String vehicleNumber, int darkStoreId) {
        try {
            authRepository.riderSignUp(username, password, contact, email, name, vehicleNumber, darkStoreId);
            IO.println("Rider SignUp successful! Please login.");
        } catch (SQLException e) {
            IO.println("Signup failed: " + e.getMessage());
        }
    }
}