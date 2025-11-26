<%@ page import="java.sql.*" %>
<%@ page import="java.util.*" %>
<%@ page import="org.jfree.chart.*" %>
<%@ page import="org.jfree.chart.plot.*" %>
<%@ page import="org.jfree.chart.renderer.category.*" %>
<%@ page import="org.jfree.data.category.*" %>
<%@ page import="org.jfree.chart.ChartUtils" %>

<%@ page import="java.awt.*" %>

<%
    // DB Connection Details
    String url = "jdbc:mysql://localhost:3306/db";
    String user = "root";
    String password = "system";
    
    // Prepare dataset
    DefaultCategoryDataset dataset = new DefaultCategoryDataset();

    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        Connection conn = DriverManager.getConnection(url, user, password);
        
        // Fetch data from the table
        String query = "SELECT polymer_name, peak_cm FROM ftir_characteristic_peaks";
        Statement stmt = conn.createStatement();
        ResultSet rs = stmt.executeQuery(query);
        
        // Add data to dataset
        while (rs.next()) {
            String polymerName = rs.getString("polymer_name");
            int peakCM = rs.getInt("peak_cm");
            
            // Add data to dataset (Polymer as row, Peak as column)
            dataset.addValue(peakCM, polymerName, Integer.toString(peakCM));
        }
        
        rs.close();
        stmt.close();
        conn.close();
    } catch (Exception e) {
        out.println("Error: " + e.getMessage());
    }
    
    // Create Bar Chart
    JFreeChart barChart = ChartFactory.createBarChart(
        "FTIR Characteristic Peaks for Various Polymers",
        "Peak (cm?¹)",
        "Value",
        dataset,
        PlotOrientation.VERTICAL,
        true,
        true,
        false
    );

    // Customize Chart Appearance
    barChart.setBackgroundPaint(Color.white);
    CategoryPlot plot = barChart.getCategoryPlot();
    plot.setBackgroundPaint(Color.lightGray);
    plot.setRangeGridlinePaint(Color.white);
    
    BarRenderer renderer = (BarRenderer) plot.getRenderer();
    renderer.setSeriesPaint(0, new Color(79, 129, 189)); // Blue for series 1
    
    // Generate Chart as PNG
    String fileName = "FTIRChart.png";
    String filePath = application.getRealPath("/") + "charts/" + fileName;
    java.io.File chartFile = new java.io.File(filePath);
  ChartUtils.saveChartAsPNG(chartFile, barChart, 800, 600);

%>

<html>
<head>
    <title>FTIR Peaks Chart</title>
</head>
<body>
    <h2>FTIR Characteristic Peaks for Various Polymers</h2>
    <img src="charts/FTIRChart.png" alt="FTIR Peaks Chart" />
</body>
</html>
