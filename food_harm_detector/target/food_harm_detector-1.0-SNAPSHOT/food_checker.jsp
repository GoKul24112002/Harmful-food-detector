<%@ page contentType="text/html" pageEncoding="UTF-8" %>
<!DOCTYPE html>
<html>
<head>
    <title>Food Harmfulness Checker</title>
    <style>
        body { font-family: Arial, sans-serif; background-color: #f4f4f9; margin-top: 50px; }
        .container { width: 50%; margin: auto; background-color: #fff; padding: 20px; border-radius: 10px; box-shadow: 0 4px 8px rgba(0,0,0,0.1); }
        h2 { text-align: center; color: #333; }
        input, button { width: 100%; padding: 10px; margin: 10px 0; border: 1px solid #ccc; border-radius: 5px; }
        button { background-color: #28a745; color: white; cursor: pointer; }
        button:hover { background-color: #218838; }
    </style>
</head>
<body>

<div class="container">
    <h2>Food Harmfulness Checker</h2>
    <form action="CheckFoodServlet" method="post">
        <label for="ingredients">Enter Ingredients and Quantities (e.g., Sodium Nitrite:60, MSG:1000):</label>
        <input type="text" id="ingredients" name="ingredients" placeholder="E.g., Sodium Nitrite:60, MSG:1000" required>
        <button type="submit">Check</button>
    </form>
</div>

</body>
</html>
