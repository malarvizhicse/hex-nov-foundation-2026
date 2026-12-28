package com.dao.customer;

import com.dao.CustomerDao;
import com.dao.impl.CustomerDaoImpl;
import com.dto.CustomerOrderDto;
import com.dto.CustomerProductDto;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.Assertions;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;

import java.util.List;

public class CustomerDaoTest {

    CustomerDao customerDao;

    @BeforeEach
    public void init() {
        customerDao = new CustomerDaoImpl();
    }

    @Test
    public void getCustomerIdByUsername() {
        // 1: Valid customer username
        int id = customerDao.getCustomerIdByUsername("gayathri");
        Assertions.assertTrue(id > 0);

        // 2: Invalid customer username (returns -1)
        Assertions.assertEquals(-1, customerDao.getCustomerIdByUsername("wronguser"));
    }

    @Test
    public void getAvailableProducts() {
        List<CustomerProductDto> products = customerDao.getAvailableProducts();
        Assertions.assertFalse(products.isEmpty());
    }

    @Test
    public void searchProducts() {
        //  1: Keyword that matches nothing returns empty list
        List<CustomerProductDto> result = customerDao.searchProducts("noproduct123");
        Assertions.assertEquals(0, result.size());
    }
    @Test
    public void searchProducts1() {
        //  1: Keyword that matches nothing returns empty list
        List<CustomerProductDto> result = customerDao.searchProducts("milk");
        Assertions.assertEquals(1, result.size());
    }
    @Test
    public void getCustomerOrders() {
        //  1: Invalid customer ID returns empty list
        List<CustomerOrderDto> orders = customerDao.getCustomerOrders(-1);
        Assertions.assertEquals(0, orders.size());
    }

    @AfterEach
    public void destroy() {
        customerDao = null;
    }
}
