package com.facelogin.servlet;

import java.io.*;
import java.nio.file.*;
import java.util.Base64;
import javax.servlet.*;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import org.json.JSONObject;


public class CaptureFaceServlet extends HttpServlet {

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        // Read JSON data from frontend
        BufferedReader reader = request.getReader();
        StringBuilder sb = new StringBuilder();
        String line;
        while ((line = reader.readLine()) != null) {
            sb.append(line);
        }

        // Parse JSON
        JSONObject json = new JSONObject(sb.toString());
        String userId = json.getString("userId");
        String angle = json.has("angle") ? json.getString("angle") : "unknown";

        String imageData = json.getString("imageData");

        // Remove data:image/png;base64, part
        String base64Image = imageData.split(",")[1];

        // Decode the base64 string
        byte[] imageBytes = Base64.getDecoder().decode(base64Image);

        // Create folder to store the image
        File dir = new File("C:/faces/" + userId);
        if (!dir.exists()) {
            dir.mkdirs();
        }

        // Save image as front.png, left.png, etc.
        Path imagePath = Paths.get(dir.getAbsolutePath(), angle + ".png");
        Files.write(imagePath, imageBytes);

        
        
        
        
        
        
        
           
        // Respond to frontend
        response.setContentType("application/json");
        response.getWriter().write("{\"success\": true}");
    }
}
