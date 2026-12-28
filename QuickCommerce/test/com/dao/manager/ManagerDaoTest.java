package com.dao.manager;

import com.dao.ManagerDao;
import com.dao.impl.ManagerDaoImpl;
import com.dto.ProductDto;
import com.dto.StockDto;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.Assertions;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;

import java.util.Arrays;
import java.util.List;

public class ManagerDaoTest {

    ManagerDao managerDao;

    @BeforeEach
    public void init() {
        managerDao = new ManagerDaoImpl();
    }

    @Test
    public void getAllProducts() {
        List<ProductDto> products = managerDao.getAllProducts();
        Assertions.assertFalse(products.isEmpty());
    }

    @Test
    public void getProductById() {
        //  1: Valid product ID returns a product
        ProductDto product = managerDao.getProductById(2);
        Assertions.assertNotNull(product);

        //  2: Invalid product ID returns null
        Assertions.assertNull(managerDao.getProductById(-1));
    }

    @Test
    public void getRemainingStock() {
        List<StockDto> stockList = managerDao.getRemainingStock();
        Assertions.assertFalse(stockList.isEmpty());
    }

    @Test
    public void getAllProductsExact() {
        ManagerDaoImpl realManagerDao = new ManagerDaoImpl();

        ProductDto dto1 = new ProductDto(2, "Bread", "Bakery item", 55.0, 30);
        ProductDto dto2 = new ProductDto(3, "Eggs", "Dairy", 55.0, 10);
        ProductDto dto3 = new ProductDto(6, "icecream", "snacks", 70.0, 12);
        ProductDto dto4= new ProductDto(8,"curd","diary", 25.0, 10);
        ProductDto dto5= new ProductDto(9, "diarymilk", "Dairy", 20.0, 10);
        ProductDto dto6= new ProductDto(10, "grapes", "fruits", 400.0,30);

        List<ProductDto> expectedList = Arrays.asList(dto1, dto2, dto3,dto4,dto5,dto6);

        Assertions.assertEquals(expectedList, realManagerDao.getAllProducts());
    }

    @AfterEach
    public void destroy() {
        managerDao = null;
    }
}