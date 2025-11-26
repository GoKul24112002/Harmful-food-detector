<%@ page import="java.sql.*" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<html>
<head>
    <title>Ingredient Analysis for chocholate_bar_csv</title>
    <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
    <style>
        body {
            font-family: Arial, sans-serif;
        }
        .container {
            width: 80%;
            margin: 20px auto;
        }
        canvas {
            max-width: 100%;
        }
        h2 {
            text-align: center;
        }
    </style>
</head>
<body>

<div class="container">
    <h2>Ingredient Analysis for chocholate_bar_csv</h2>

    <%
        Connection conn = null;
        Statement stmt = null;
        ResultSet rs = null;
        ResultSetMetaData rsmd = null;
        String tableName = "chocholate_bar_csv";

        double sumMin = 0, sumMax = 0;
        int rowCount = 0;

        try {
            // Load MySQL driver
            Class.forName("com.mysql.cj.jdbc.Driver");
            conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/db", "root", "system");
            stmt = conn.createStatement();
            rs = stmt.executeQuery("SELECT * FROM " + tableName);
            rsmd = rs.getMetaData();
            int columnCount = rsmd.getColumnCount();

            // Prepare JavaScript arrays for data
    %>

    <script>
        var labels = [];
        var col1Data = [];
        var col2Data = [];
    </script>

    <%
        // Process result set
        while (rs.next()) {
            try {
                String label = rs.getString(1); // First column as label (ingredient name)
                double minVal = Double.parseDouble(rs.getString(2).trim()); // Column 2 (min)
                double maxVal = Double.parseDouble(rs.getString(3).trim()); // Column 3 (max)

                // Accumulate sum for averages
                sumMin += minVal;
                sumMax += maxVal;
                rowCount++;

    %>
    <script>
        labels.push("<%= label %>");
        col1Data.push(<%= minVal %>);
        col2Data.push(<%= maxVal %>);
    </script>
    <%
            } catch (Exception e) {
                out.println("<p>Error parsing value: " + e.getMessage() + "</p>");
                continue;
            }
        }

        // Calculate averages
        double avgMin = rowCount > 0 ? sumMin / rowCount : 0;
        double avgMax = rowCount > 0 ? sumMax / rowCount : 0;

        // Insert average into microplastic table
        String insertAvgQuery = "INSERT INTO microplastic (ingredient_name, avgmin, avgmax) VALUES (?, ?, ?)";
        PreparedStatement pstmt = conn.prepareStatement(insertAvgQuery);
        pstmt.setString(1, tableName); // Set table name as ingredient_name
        pstmt.setDouble(2, avgMin);
        pstmt.setDouble(3, avgMax);
        pstmt.executeUpdate();

    %>

    <canvas id="myChart" width="400" height="200"></canvas>

    <h3 style="text-align: center;">Average Values Inserted into 'microplastic' Table:</h3>
    <table border="1" align="center" cellpadding="10" cellspacing="0">
        <tr>
            <th>Ingredient Name</th>
            <th>Average Min</th>
            <th>Average Max</th>
        </tr>
        <tr>
            <td><%= tableName %></td>
            <td><%= String.format("%.2f", avgMin) %></td>
            <td><%= String.format("%.2f", avgMax) %></td>
        </tr>
    </table>

    <script>
        var ctx = document.getElementById('myChart').getContext('2d');
        var myChart = new Chart(ctx, {
            type: 'bar',
            data: {
                labels: labels,
                datasets: [
                    {
                        label: 'Min Value',
                        data: col1Data,
                        backgroundColor: 'rgba(54, 162, 235, 0.6)',
                        borderColor: 'rgba(54, 162, 235, 1)',
                        borderWidth: 1
                    },
                    {
                        label: 'Max Value',
                        data: col2Data,
                        backgroundColor: 'rgba(255, 99, 132, 0.6)',
                        borderColor: 'rgba(255, 99, 132, 1)',
                        borderWidth: 1
                    }
                ]
            },
            options: {
                responsive: true,
                plugins: {
                    legend: {
                        position: 'top',
                    }
                },
                scales: {
                    y: {
                        beginAtZero: true
                    }
                }
            }
        });
    </script>

    <%
    } catch (Exception e) {
        out.println("<p style='color:red; text-align:center;'>Error: " + e.getMessage() + "</p>");
        e.printStackTrace();
    } finally {
        if (rs != null) try { rs.close(); } catch (Exception ignored) {}
        if (stmt != null) try { stmt.close(); } catch (Exception ignored) {}
        if (conn != null) try { conn.close(); } catch (Exception ignored) {}
    }
    %>
</div>

</body>
</html>
