package com.dao.auth;

import com.dao.AuthDao;
import com.dao.impl.AuthDaoImpl;
import com.enums.Role;
import com.exception.InvalidCredentialsException;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.Assertions;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;

public class AuthDaoTest {

    AuthDao authDao;

    @BeforeEach
    public void init() {
        authDao = new AuthDaoImpl();
    }

    @Test
    public void login() throws InvalidCredentialsException {
        //1: Valid login
        Assertions.assertEquals(Role.CUSTOMER, authDao.login("gayathri", "gayathri@123"));

        //2: Invalid login
        Assertions.assertEquals("Invalid credentials",
                Assertions.assertThrows(InvalidCredentialsException.class,
                                () -> authDao.login("wrong user", "wrong pass"))
                        .getMessage());
    }

    @AfterEach
    public void destroy() {
        authDao = null;
    }

}
