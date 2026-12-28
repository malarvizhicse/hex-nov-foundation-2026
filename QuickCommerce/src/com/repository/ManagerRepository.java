package com.repository;

import com.dto.ProductDto;
import com.dto.StockDto;
import com.model.Product;
import com.utility.DBConnection;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class ManagerRepository {

    // 1. Insert product using stored procedure
    public void addProduct(Product product, int initialStock, int darkStoreId) throws SQLException {
        try (Connection con = DBConnection.dbConnect()) {
            String sql = "{CALL add_product(?,?,?,?,?,?)}";
            CallableStatement cstmt = con.prepareCall(sql);
            cstmt.setString(1, product.getName());
            cstmt.setString(2, product.getCategory());
            cstmt.setDouble(3, product.getUnitPrice());
            cstmt.setInt(4, product.getReorderLevel());
            cstmt.setInt(5, initialStock);
            cstmt.setInt(6, darkStoreId);
            cstmt.execute();
        }
    }

    // 2. View all products
    public List<ProductDto> getAllProducts() {
        List<ProductDto> list = new ArrayList<>();
        try (Connection con = DBConnection.dbConnect()) {
            String sql = "SELECT id, name, category, unit_price, reorder_level FROM product";
            PreparedStatement pstmt = con.prepareStatement(sql);
            ResultSet rst = pstmt.executeQuery();
            while (rst.next()) {
                ProductDto dto = new ProductDto(
                        rst.getInt("id"),
                        rst.getString("name"),
                        rst.getString("category"),
                        rst.getDouble("unit_price"),
                        rst.getInt("reorder_level")
                );
                list.add(dto);
            }
        } catch (SQLException e) {
            IO.println("Operation denied: " + e.getMessage());
        }
        return list;
    }

    // 3. Search product by ID
    public ProductDto getProductById(int id) {
        try (Connection con = DBConnection.dbConnect()) {
            String sql = "SELECT id, name, category, unit_price, reorder_level FROM product WHERE id = ?";
            PreparedStatement pstmt = con.prepareStatement(sql);
            pstmt.setInt(1, id);
            ResultSet rst = pstmt.executeQuery();
            if (rst.next()) {
                return new ProductDto(
                        rst.getInt("id"),
                        rst.getString("name"),
                        rst.getString("category"),
                        rst.getDouble("unit_price"),
                        rst.getInt("reorder_level")
                );
            }
        } catch (SQLException e) {
            IO.println("Operation denied: " + e.getMessage());
        }
        return null;
    }

    // 4. Update product
    public int updateProduct(Product product) throws SQLException {
        try (Connection con = DBConnection.dbConnect()) {
            String sql = "UPDATE product SET name = ?, category = ?, unit_price = ?, reorder_level = ? WHERE id = ?";
            PreparedStatement pstmt = con.prepareStatement(sql);
            pstmt.setString(1, product.getName());
            pstmt.setString(2, product.getCategory());
            pstmt.setDouble(3, product.getUnitPrice());
            pstmt.setInt(4, product.getReorderLevel());
            pstmt.setInt(5, product.getId());
            return pstmt.executeUpdate();
        }
    }

    // 5. Delete product (transactional child-to-parent delete)
    public int deleteProduct(int id) throws SQLException {
        Connection con = DBConnection.dbConnect();
        try {
            con.setAutoCommit(false);

            String deleteOrderItemsSql = """
                    DELETE FROM order_item 
                    WHERE stock_batch_id IN (SELECT id FROM stock_batch WHERE product_id = ?)
                    """;
            PreparedStatement pstmt1 = con.prepareStatement(deleteOrderItemsSql);
            pstmt1.setInt(1, id);
            pstmt1.executeUpdate();

            String deleteBatchSql = "DELETE FROM stock_batch WHERE product_id = ?";
            PreparedStatement pstmt2 = con.prepareStatement(deleteBatchSql);
            pstmt2.setInt(1, id);
            pstmt2.executeUpdate();

            String deleteProductSql = "DELETE FROM product WHERE id = ?";
            PreparedStatement pstmt3 = con.prepareStatement(deleteProductSql);
            pstmt3.setInt(1, id);
            int rows = pstmt3.executeUpdate();

            con.commit();
            return rows;
        } catch (SQLException e) {
            con.rollback();
            throw e;
        } finally {
            con.close();
        }
    }

    // 6. View remaining stock per product
    public List<StockDto> getRemainingStock() {
        List<StockDto> list = new ArrayList<>();
        try (Connection con = DBConnection.dbConnect()) {
            String sql = """
                    SELECT p.id AS product_id,
                           p.name AS product_name,
                           p.category,
                           p.reorder_level,
                           COALESCE(SUM(sb.quantity_available), 0) AS total_stock
                    FROM product p
                    LEFT JOIN stock_batch sb ON p.id = sb.product_id
                    GROUP BY p.id, p.name, p.category, p.reorder_level
                    """;
            PreparedStatement pstmt = con.prepareStatement(sql);
            ResultSet rst = pstmt.executeQuery();
            while (rst.next()) {
                StockDto dto = new StockDto(
                        rst.getInt("product_id"),
                        rst.getString("product_name"),
                        rst.getString("category"),
                        rst.getInt("reorder_level"),
                        rst.getInt("total_stock")
                );
                list.add(dto);
            }
        } catch (SQLException e) {
            IO.println("Operation denied: " + e.getMessage());
        }
        return list;
    }
}