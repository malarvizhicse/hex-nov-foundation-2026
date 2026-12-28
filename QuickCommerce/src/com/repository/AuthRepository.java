package com.repository;

import com.enums.Role;
import com.exception.InvalidCredentialsException;
import com.model.Customer;
import com.utility.DBConnection;

import java.sql.CallableStatement;
import java.sql.Connection;
import java.sql.SQLException;
import java.sql.Types;

public class AuthRepository {

    public Role login(String username, String password) {
        try (Connection con = DBConnection.dbConnect()) {
            String sql = "{CALL login(?,?,?)}";
            CallableStatement callableStatement = con.prepareCall(sql);
            callableStatement.setString(1, username);
            callableStatement.setString(2, password);
            callableStatement.registerOutParameter(3, Types.VARCHAR);
            callableStatement.execute();

            String role = callableStatement.getString(3);
            return Role.valueOf(role);
        } catch (SQLException e) {
            throw new InvalidCredentialsException("Invalid credentials");
        }
    }

    public void customerSignUp(Customer customer) throws SQLException {
        try (Connection con = DBConnection.dbConnect()) {
            String sql = "{CALL customer_signup(?,?,?,?,?,?,?,?,?)}";
            CallableStatement cstmt = con.prepareCall(sql);
            cstmt.setString(1, customer.getUser().getUsername());
            cstmt.setString(2, customer.getUser().getPassword());
            cstmt.setString(3, customer.getContact().getPrimaryContact());
            cstmt.setString(4, customer.getContact().getMainEmail());
            cstmt.setString(5, customer.getName());
            cstmt.setString(6, customer.getAddress().getStreet());
            cstmt.setString(7, customer.getAddress().getCity());
            cstmt.setString(8, customer.getAddress().getPincode());
            cstmt.setString(9, customer.getAddress().getState());
            cstmt.execute();
        }
    }

    public void managerSignUp(String username, String password, String contact, String email, String name, int darkStoreId) throws SQLException {
        try (Connection con = DBConnection.dbConnect()) {
            String sql = "{CALL store_manager_signup(?,?,?,?,?,?)}";
            CallableStatement cstmt = con.prepareCall(sql);
            cstmt.setString(1, username);
            cstmt.setString(2, password);
            cstmt.setString(3, contact);
            cstmt.setString(4, email);
            cstmt.setString(5, name);
            cstmt.setInt(6, darkStoreId);
            cstmt.execute();
        }
    }

    public void riderSignUp(String username, String password, String contact, String email, String name, String vehicleNumber, int darkStoreId) throws SQLException {
        try (Connection con = DBConnection.dbConnect()) {
            String sql = "{CALL rider_signup(?,?,?,?,?,?,?)}";
            CallableStatement cstmt = con.prepareCall(sql);
            cstmt.setString(1, username);
            cstmt.setString(2, password);
            cstmt.setString(3, contact);
            cstmt.setString(4, email);
            cstmt.setString(5, name);
            cstmt.setString(6, vehicleNumber);
            cstmt.setInt(7, darkStoreId);
            cstmt.execute();
        }
    }
}