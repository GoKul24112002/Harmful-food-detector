import java.io.IOException;
import java.sql.*;
import java.util.*;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

@WebServlet("/CheckFoodServlet")
public class CheckFoodServlet extends HttpServlet {

    private static final String DB_URL = "jdbc:mysql://localhost:3306/db";
    private static final String DB_USER = "root";
    private static final String DB_PASSWORD = "system";

    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        String ingredients = request.getParameter("ingredients");
        Map<String, Double> harmfulResults = checkHarmfulness(ingredients);
        Map<String, Double> permittedLimits = getPermittedLimits(harmfulResults.keySet());

        // Pass data to result.jsp
        request.setAttribute("harmfulResults", harmfulResults);
        request.setAttribute("permittedLimits", permittedLimits);
        request.getRequestDispatcher("result.jsp").forward(request, response);
    }

    private Map<String, Double> checkHarmfulness(String ingredients) {
        Map<String, Double> ingredientMap = new HashMap<>();
        String[] ingredientArray = ingredients.split(",");

        // Sum the quantities of the same ingredient
        for (String ingredient : ingredientArray) {
            String[] ingredientData = ingredient.split(":");
            if (ingredientData.length == 2) {
                String ingredientName = ingredientData[0].trim();
                double quantity = Double.parseDouble(ingredientData[1].trim());

                // Add or update the ingredient quantity in the map
                ingredientMap.put(ingredientName, ingredientMap.getOrDefault(ingredientName, 0.0) + quantity);
            }
        }

        Map<String, Double> harmfulResults = new HashMap<>();

        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            Connection conn = DriverManager.getConnection(DB_URL, DB_USER, DB_PASSWORD);
            PreparedStatement stmt = conn.prepareStatement("SELECT permitted_limit FROM harmful_ingredients WHERE ingredient_name = ?");

            for (Map.Entry<String, Double> entry : ingredientMap.entrySet()) {
                String ingredientName = entry.getKey();
                double totalQuantity = entry.getValue();

                stmt.setString(1, ingredientName);
                ResultSet rs = stmt.executeQuery();

                if (rs.next()) {
                    double permittedLimit = rs.getDouble("permitted_limit");

                    // Check if the total quantity exceeds the permitted limit
                    if (totalQuantity > permittedLimit) {
                        harmfulResults.put(ingredientName, totalQuantity);
                    }
                }
            }

            conn.close();
        } catch (Exception e) {
            e.printStackTrace();
        }

        return harmfulResults;
    }

    private Map<String, Double> getPermittedLimits(Set<String> ingredientNames) {
        Map<String, Double> permittedLimits = new HashMap<>();

        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            Connection conn = DriverManager.getConnection(DB_URL, DB_USER, DB_PASSWORD);
            PreparedStatement stmt = conn.prepareStatement("SELECT permitted_limit FROM harmful_ingredients WHERE ingredient_name = ?");

            for (String ingredientName : ingredientNames) {
                stmt.setString(1, ingredientName);
                ResultSet rs = stmt.executeQuery();

                if (rs.next()) {
                    permittedLimits.put(ingredientName, rs.getDouble("permitted_limit"));
                }
            }

            conn.close();
        } catch (Exception e) {
            e.printStackTrace();
        }

        return permittedLimits;
    }
}
