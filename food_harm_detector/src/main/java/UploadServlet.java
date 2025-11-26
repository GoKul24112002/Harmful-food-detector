import java.io.*;
import java.sql.*;
import java.util.*;
import jakarta.servlet.*;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.http.*;
import org.apache.poi.ss.usermodel.*;
import org.apache.poi.xssf.usermodel.XSSFWorkbook;

@MultipartConfig
public class UploadServlet extends HttpServlet {
    private static final String DB_URL = "jdbc:mysql://localhost:3306/db?useSSL=false";
    private static final String DB_USER = "root";
    private static final String DB_PASS = "system";

    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        response.setContentType("text/html");

        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
        } catch (ClassNotFoundException e) {
            response.getWriter().println("MySQL JDBC Driver not found. Add the JAR to the classpath.");
            return;
        }

        Part filePart = request.getPart("file");
        String fileName = extractFileName(filePart);

        if (fileName == null || fileName.isEmpty()) {
            response.getWriter().println("No file uploaded. Please choose a valid file.");
            return;
        }

        String fileExtension = getFileExtension(fileName);
        String tableName = sanitizeTableName(fileName);

        if (fileExtension.equals("csv")) {
            processCSV(filePart, tableName, response);
        } else if (fileExtension.equals("xls") || fileExtension.equals("xlsx")) {
            processExcel(filePart, tableName, response);
        } else {
            response.getWriter().println("Invalid file format. Only CSV or Excel files are allowed.");
        }

        response.sendRedirect("graph.jsp?tableName=" + tableName);
    }

    private void processCSV(Part filePart, String tableName, HttpServletResponse response) throws IOException {
        try (InputStream inputStream = filePart.getInputStream();
             BufferedReader reader = new BufferedReader(new InputStreamReader(inputStream))) {

            String line;
            boolean isHeader = true;
            String insertQuery = "";
            PreparedStatement pstmt = null;

            try (Connection conn = DriverManager.getConnection(DB_URL, DB_USER, DB_PASS)) {
                if ((line = reader.readLine()) != null) {
                    String[] headers = line.split(",");
                    createTable(tableName, headers, conn);
                    insertQuery = generateInsertQuery(tableName, headers.length);
                    pstmt = conn.prepareStatement(insertQuery);
                }

                while ((line = reader.readLine()) != null) {
                    String[] values = line.split(",");
                    for (int i = 0; i < values.length; i++) {
                        pstmt.setString(i + 1, values[i].trim());
                    }
                    pstmt.executeUpdate();
                }

                calculateAndInsertAverages(tableName, conn, response);
            }
        } catch (Exception e) {
            response.getWriter().println("Error processing CSV file: " + e.getMessage());
        }
    }

    private void processExcel(Part filePart, String tableName, HttpServletResponse response) throws IOException {
        try (InputStream inputStream = filePart.getInputStream();
             Workbook workbook = new XSSFWorkbook(inputStream)) {

            Sheet sheet = workbook.getSheetAt(0);

            try (Connection conn = DriverManager.getConnection(DB_URL, DB_USER, DB_PASS)) {
                Row headerRow = sheet.getRow(0);
                int cellCount = headerRow.getLastCellNum();
                String[] headers = new String[cellCount];

                for (int i = 0; i < cellCount; i++) {
                    headers[i] = headerRow.getCell(i).toString().trim().replaceAll("[^a-zA-Z0-9_]", "_").toLowerCase();
                }

                createTable(tableName, headers, conn);
                String insertQuery = generateInsertQuery(tableName, cellCount);
                PreparedStatement pstmt = conn.prepareStatement(insertQuery);

                for (int rowIndex = 1; rowIndex <= sheet.getLastRowNum(); rowIndex++) {
                    Row row = sheet.getRow(rowIndex);
                    if (row == null) continue;

                    for (int i = 0; i < cellCount; i++) {
                        Cell cell = row.getCell(i);
                        pstmt.setString(i + 1, (cell != null) ? cell.toString().trim() : "");
                    }
                    pstmt.executeUpdate();
                }

                calculateAndInsertAverages(tableName, conn, response);
            }
        } catch (Exception e) {
            response.getWriter().println("Error processing Excel file: " + e.getMessage());
        }
    }

    private void createTable(String tableName, String[] columns, Connection conn) throws SQLException {
        StringBuilder createQuery = new StringBuilder("CREATE TABLE IF NOT EXISTS " + tableName + " (");
        for (String column : columns) {
            createQuery.append(column.replaceAll("[^a-zA-Z0-9_]", "_").toLowerCase()).append(" VARCHAR(255), ");
        }
        createQuery.setLength(createQuery.length() - 2); // Remove last comma
        createQuery.append(")");

        try (Statement stmt = conn.createStatement()) {
            stmt.executeUpdate("DROP TABLE IF EXISTS " + tableName);
            stmt.executeUpdate(createQuery.toString());
        }
    }

    private String generateInsertQuery(String tableName, int columnCount) {
        StringBuilder query = new StringBuilder("INSERT INTO ");
        query.append(tableName);
        query.append(" VALUES (");
        for (int i = 0; i < columnCount; i++) {
            query.append("?");
            if (i < columnCount - 1) {
                query.append(",");
            }
        }
        query.append(")");
        return query.toString();
    }

    private void calculateAndInsertAverages(String tableName, Connection conn, HttpServletResponse response) throws SQLException, IOException {
        String query = "SELECT * FROM " + tableName;
        try (Statement stmt = conn.createStatement();
             ResultSet rs = stmt.executeQuery(query)) {

            double sumMin = 0, sumMax = 0;
            int rowCount = 0;

            while (rs.next()) {
                try {
                    sumMin += Double.parseDouble(rs.getString(1));
                    sumMax += Double.parseDouble(rs.getString(2));
                    rowCount++;
                } catch (NumberFormatException e) {
                    continue; // Skip invalid rows
                }
            }

            double avgMin = (rowCount > 0) ? sumMin / rowCount : 0;
            double avgMax = (rowCount > 0) ? sumMax / rowCount : 0;

            String insertMicroplastic = "INSERT INTO microplastic (ingredient_name, avgmin, avgmax) VALUES (?, ?, ?)";
            try (PreparedStatement pstmt = conn.prepareStatement(insertMicroplastic)) {
                pstmt.setString(1, tableName);
                pstmt.setDouble(2, avgMin);
                pstmt.setDouble(3, avgMax);
                pstmt.executeUpdate();
            }
        }
    }

    private String extractFileName(Part part) {
        for (String content : part.getHeader("content-disposition").split(";")) {
            if (content.trim().startsWith("filename")) {
                return content.substring(content.indexOf("=") + 2, content.length() - 1);
            }
        }
        return null;
    }

    private String getFileExtension(String fileName) {
        if (fileName == null || fileName.lastIndexOf(".") == -1) {
            return "";
        }
        return fileName.substring(fileName.lastIndexOf(".") + 1).toLowerCase();
    }

    private String sanitizeTableName(String fileName) {
        return fileName.replaceAll("[^a-zA-Z0-9_]", "_").toLowerCase().replaceAll("__+", "_");
    }
}
