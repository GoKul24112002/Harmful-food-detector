<%@ page import="java.sql.*" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<html>
<head>
    <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
    <title>Ingredient Analysis</title>
</head>
<body>
<%
    String tableName = request.getParameter("tableName");
    String DB_URL = "jdbc:mysql://localhost:3306/db?useSSL=false";
    String DB_USER = "root";
    String DB_PASS = "system";

    double avgMin = 0;
    double avgMax = 0;

    StringBuilder labels = new StringBuilder("[");
    StringBuilder col1Data = new StringBuilder("[");
    StringBuilder col2Data = new StringBuilder("[");

    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        Connection conn = DriverManager.getConnection(DB_URL, DB_USER, DB_PASS);
        Statement stmt = conn.createStatement();
        ResultSet rs = stmt.executeQuery("SELECT * FROM " + tableName);

        int rowCount = 0;
        while (rs.next()) {
            labels.append("'Row ").append(rowCount + 1).append("',");
            col1Data.append(rs.getString(1)).append(",");
            col2Data.append(rs.getString(2)).append(",");
            rowCount++;
        }

        labels.setLength(labels.length() - 1);
        col1Data.setLength(col1Data.length() - 1);
        col2Data.setLength(col2Data.length() - 1);
        labels.append("]");
        col1Data.append("]");
        col2Data.append("]");

        rs = stmt.executeQuery("SELECT avgmin, avgmax FROM microplastic WHERE ingredient_name='" + tableName + "'");
        if (rs.next()) {
            avgMin = rs.getDouble("avgmin");
            avgMax = rs.getDouble("avgmax");
        }
        conn.close();
    } catch (Exception e) {
        out.println("Error: " + e.getMessage());
    }
%>
<a href="food_checker.jsp">checkfood</a>
<h2>Ingredient Analysis for <%= tableName %></h2>
<p>Average Min Value: <%= avgMin %></p>
<p>Average Max Value: <%= avgMax %></p>

<canvas id="myChart" width="600" height="400"></canvas>

<script>
    var ctx = document.getElementById('myChart').getContext('2d');
    var myChart = new Chart(ctx, {
        type: 'line',
        data: {
            labels: <%= labels.toString() %>,
            datasets: [
                {
                    label: 'Column 1',
                    data: <%= col1Data.toString() %>,
                    borderColor: 'rgba(255, 99, 132, 1)',
                    backgroundColor: 'rgba(255, 99, 132, 0.2)',
                    fill: true
                },
                {
                    label: 'Column 2',
                    data: <%= col2Data.toString() %>,
                    borderColor: 'rgba(54, 162, 235, 1)',
                    backgroundColor: 'rgba(54, 162, 235, 0.2)',
                    fill: true
                }
            ]
        }
    });
</script>
</body>
</html>
