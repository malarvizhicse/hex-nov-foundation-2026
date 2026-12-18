package com.controller;

import com.dao.ProductReviewDao;
import com.dao.impl.ProductReviewDaoImpl;
import com.dto.ProductReviewDto;
import java.util.List;
import java.util.Scanner;

public class ProductReviewController {
    Scanner sc = new Scanner(System.in);
    ProductReviewDao reviewDao = new ProductReviewDaoImpl();

    public void process() {
        IO.println("----Product Review-----");
        IO.println("Enter Product Id:");
        int productId = sc.nextInt();
        List<ProductReviewDto> list = reviewDao.getReviewsByProductId(productId);

        if (list.isEmpty()) {
            IO.println("no reviews");
        } else {
            list.forEach(System.out::println);
        }
    }
}