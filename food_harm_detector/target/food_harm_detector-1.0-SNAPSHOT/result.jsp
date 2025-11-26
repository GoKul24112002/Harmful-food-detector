<%@ page import="java.util.*" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<html>
<head>
    <title>Analysis Result</title>
    <script type="text/javascript" src="https://www.gstatic.com/charts/loader.js"></script>
    <script type="text/javascript">
        google.charts.load('current', {'packages':['corechart']});
        google.charts.setOnLoadCallback(drawChart);

        function drawChart() {
            var data = google.visualization.arrayToDataTable([
                ['Ingredient', 'Quantity (mg)', 'Permitted Limit (mg)'],
                <% 
                    Map<String, Double> harmfulResults = (Map<String, Double>) request.getAttribute("harmfulResults");
                    Map<String, Double> permittedLimits = (Map<String, Double>) request.getAttribute("permittedLimits");

                    for (String ingredient : harmfulResults.keySet()) {
                        double quantity = harmfulResults.get(ingredient);
                        double permittedLimit = permittedLimits.getOrDefault(ingredient, 0.0);
                %>
                    ['<%= ingredient %>', <%= quantity %>, <%= permittedLimit %>],
                <% } %>
            ]);

            var options = {
                title: 'Harmful Ingredients Analysis',
                hAxis: {title: 'Ingredient', titleTextStyle: {color: '#333'}},
                vAxis: {minValue: 0},
                chartArea: {width: '50%', height: '70%'},
                colors: ['#FF5733', '#33B5E5']
            };

            var chart = new google.visualization.ColumnChart(document.getElementById('chart_div'));
            chart.draw(data, options);
        }
    </script>
</head>
<body>
    <h2>Ingredients Analysis Result</h2>

    <% if (harmfulResults.isEmpty()) { %>
        <p style="color:green;">No harmful ingredients or quantity within permitted limits.</p>
    <% } else { %>
        <p style="color:red;">Harmful ingredients with excess quantity detected:</p>
        <ul>
            <% 
                for (String ingredient : harmfulResults.keySet()) {
                    double quantity = harmfulResults.get(ingredient);
                    double permittedLimit = permittedLimits.getOrDefault(ingredient, 0.0);
            %>
            <li><b><%= ingredient %></b>: <%= quantity %> mg (Permitted: <%= permittedLimit %> mg)</li>
            <% } %>
        </ul>

        <div id="chart_div" style="width: 700px; height: 400px;"></div>
    <% } %>

    <br><a href="food_checker.jsp">🔄 Check Another</a>
  <br><a href="ftir_insert_chart.jsp">microplastic</a>
     <br><a href="home.jsp">home</a>
</body>
</html>

