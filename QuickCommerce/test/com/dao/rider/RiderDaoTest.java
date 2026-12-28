package com.dao.rider;

import com.dao.RiderDao;
import com.dao.impl.RiderDaoImpl;
import com.dto.RiderOrderDto;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.Assertions;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;

import java.util.List;

public class RiderDaoTest {

    RiderDao riderDao;

    @BeforeEach
    public void init() {
        riderDao = new RiderDaoImpl();
    }

    @Test
    public void getRiderIdByUsername() {
        // 1: Valid rider username returns a positive ID
        int id = riderDao.getRiderIdByUsername("mohan");
        Assertions.assertTrue(id > 0);

        // 2: Invalid rider username returns -1
        Assertions.assertEquals(-1, riderDao.getRiderIdByUsername("wrongrider"));
    }

    @Test
    public void isRiderAvailable() {
        // UC 1: Invalid rider ID returns false (catch block in RiderDaoImpl)
        Assertions.assertFalse(riderDao.isRiderAvailable(-1));
    }

    @Test
    public void getAvailableAndAssignedOrders() {
        //  1: Returns a non-null list (even if there are currently 0 open orders)
        List<RiderOrderDto> orders = riderDao.getAvailableAndAssignedOrders(-1);
        Assertions.assertNotNull(orders);
    }

    @AfterEach
    public void destroy() {
        riderDao = null;
    }
}