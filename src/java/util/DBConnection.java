package util;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

public class DBConnection {
    // Cursor
    private static final String URL = "jdbc:mysql://localhost:3306/s70735_pawstay";
    private static final String USER = "s70735"; 
    private static final String PASSWORD = "230606Adik?"; 
    
    //LocalHost
//    private static final String URL = "jdbc:mysql://localhost:3307/pawstay_db";
//    private static final String USER = "root"; 
//    private static final String PASSWORD = ""; 

    public static Connection getConnection() {
        Connection conn = null;
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            conn = DriverManager.getConnection(URL, USER, PASSWORD);
        } catch (ClassNotFoundException | SQLException e) {
            e.printStackTrace();
        }
        return conn;
    }
}