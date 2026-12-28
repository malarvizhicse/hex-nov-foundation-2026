package com.repository;
import com.dto.CustomerOrderDto;
import com.dto.CustomerProductDto;
import com.utility.DBConnection;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class CustomerRepository {

    // Fetch customer.id using logged-in username
    public int getCustomerIdByUsername(String username) throws SQLException {
        String sql = """
                SELECT c.id
                FROM customer c
                JOIN user u ON c.user_id = u.id
                WHERE u.username = ?
                """;
        try (Connection con = DBConnection.dbConnect();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, username);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) {
                return rs.getInt("id");
            }
            throw new SQLException("Customer not found for username: " + username);
        }
    }

    // Option 1,2,3: View all available products with active stock batch
    public List<CustomerProductDto> getAvailableProducts() throws SQLException {
        List<CustomerProductDto> list = new ArrayList<>();
        String sql = """
                SELECT p.id AS product_id, p.name, p.category, p.unit_price,
                       sb.id AS stock_batch_id, sb.quantity_available
                FROM product p
                JOIN stock_batch sb ON p.id = sb.product_id
                WHERE sb.quantity_available > 0
                ORDER BY p.id, sb.expiry_date ASC
                """;
        try (Connection con = DBConnection.dbConnect();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                list.add(new CustomerProductDto(
                        rs.getInt("product_id"),
                        rs.getString("name"),
                        rs.getString("category"),
                        rs.getDouble("unit_price"),
                        rs.getInt("stock_batch_id"),
                        rs.getInt("quantity_available")
                ));
            }
        }
        return list;
    }

    // Option 5 (Step 1 - Checkout): Create initial order row and return generated order_id
    public int createOrder(int customerId) throws SQLException {
        String sql = """
                INSERT INTO orders (order_status, subtotal_amount, coupon_code, discount_amount, final_amount, placed_at, customer_id)
                VALUES ('PLACED', 0.00, NULL, 0.00, 0.00, NOW(), ?)
                """;
        try (Connection con = DBConnection.dbConnect();
             PreparedStatement ps = con.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            ps.setInt(1, customerId);
            ps.executeUpdate();
            ResultSet rs = ps.getGeneratedKeys();
            if (rs.next()) {
                return rs.getInt(1);
            }
            throw new SQLException("Failed to create order.");
        }
    }

    // Option 5 (Step 2 - Checkout): Add each item using existing transactional stored procedure
    public void addOrderItemTxn(int orderId, int stockBatchId, int quantity, double unitPrice) throws SQLException {
        String sql = "{CALL add_order_item_txn(?, ?, ?, ?)}";
        try (Connection con = DBConnection.dbConnect();
             CallableStatement cstmt = con.prepareCall(sql)) {
            cstmt.setInt(1, orderId);
            cstmt.setInt(2, stockBatchId);
            cstmt.setInt(3, quantity);
            cstmt.setDouble(4, unitPrice);
            cstmt.execute();
        }
    }

    // Option 5 (Step 3): Finalize order totals & optional coupon
    public void finalizeOrder(int orderId, double subtotal, String couponCode, double discount, double finalAmount) throws SQLException {
        String sql = """
                UPDATE orders
                SET subtotal_amount = ?, coupon_code = ?, discount_amount = ?, final_amount = ?
                WHERE id = ?
                """;
        try (Connection con = DBConnection.dbConnect();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setDouble(1, subtotal);
            if (couponCode == null || couponCode.isBlank()) {
                ps.setNull(2, Types.VARCHAR);
            } else {
                ps.setString(2, couponCode);
            }
            ps.setDouble(3, discount);
            ps.setDouble(4, finalAmount);
            ps.setInt(5, orderId);
            ps.executeUpdate();
        }
    }

    // Option 6: View My Orders using existing stored procedure
    public List<CustomerOrderDto> getCustomerOrders(int customerId) throws SQLException {
        List<CustomerOrderDto> orders = new ArrayList<>();
        String sql = "{CALL get_customer_orders(?)}";
        try (Connection con = DBConnection.dbConnect();
             CallableStatement cstmt = con.prepareCall(sql)) {
            cstmt.setInt(1, customerId);
            ResultSet rs = cstmt.executeQuery();
            while (rs.next()) {
                orders.add(new CustomerOrderDto(
                        rs.getInt("order_id"),
                        rs.getInt("customer_id"),
                        rs.getString("customer_name"),
                        rs.getDouble("final_amount"),
                        rs.getString("order_status")
                ));
            }
        }
        return orders;
    }

    // Option 8: Write Order Review (validated automatically by trg_order_review_check)
    public void addOrderReview(int customerId, int orderId, double rating, String reviewText) throws SQLException {
        String sql = "INSERT INTO order_review (rating, review_text, customer_id, order_id) VALUES (?, ?, ?, ?)";
        try (Connection con = DBConnection.dbConnect();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setDouble(1, rating);
            ps.setString(2, reviewText);
            ps.setInt(3, customerId);
            ps.setInt(4, orderId);
            ps.executeUpdate();
        }
    }

    // Option 7: Cancel an order (only if PLACED and unassigned) and restore stock
    public boolean cancelOrder(int orderId, int customerId) throws SQLException {
        String checkAndCancelSql = """
                UPDATE orders
                SET order_status = 'CANCELLED'
                WHERE id = ? AND customer_id = ? AND order_status = 'PLACED' AND rider_id IS NULL
                """;
        String getItemsSql = """
                SELECT stock_batch_id, quantity
                FROM order_item
                WHERE order_id = ?
                """;
        String restoreStockSql = """
                UPDATE stock_batch
                SET quantity_available = quantity_available + ?
                WHERE id = ?
                """;

        try (Connection con = DBConnection.dbConnect()) {
            con.setAutoCommit(false);//turn off auto-commit
            // cancel order first
            try (PreparedStatement psCancel = con.prepareStatement(checkAndCancelSql)) {
                psCancel.setInt(1, orderId);
                psCancel.setInt(2, customerId);
                int updated = psCancel.executeUpdate();

                if (updated == 0) {
                    con.rollback();
                    return false;
                }

                // Restore stock for every item in the cancelled order
                try (PreparedStatement psItems = con.prepareStatement(getItemsSql);
                     PreparedStatement psRestore = con.prepareStatement(restoreStockSql)) {
                    psItems.setInt(1, orderId);
                    ResultSet rs = psItems.executeQuery();
                    while (rs.next()) {
                        psRestore.setInt(1, rs.getInt("quantity"));
                        psRestore.setInt(2, rs.getInt("stock_batch_id"));
                        psRestore.addBatch();
                    }
                    psRestore.executeBatch();
                }

                con.commit();
                return true;
            } catch (SQLException e) {
                con.rollback();
                throw e;
            } finally {
                con.setAutoCommit(true);
            }
        }
    }
}