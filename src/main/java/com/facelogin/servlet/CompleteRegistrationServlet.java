package com.facelogin.servlet;

import java.io.*;
import javax.servlet.*;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

//@WebServlet("/CompleteRegistrationServlet")
public class CompleteRegistrationServlet extends HttpServlet {
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        System.out.println("✅ Registration complete servlet triggered!");
        
        // Example: Read JSON body (userId)
        StringBuilder sb = new StringBuilder();
        try (BufferedReader reader = request.getReader()) {
            String line;
            while ((line = reader.readLine()) != null) sb.append(line);
        }
        String jsonData = sb.toString();
        System.out.println("📦 Data received: " + jsonData);
        
        // Here you can save to DB, mark registration complete, etc.
        
        // Respond to frontend
        response.setContentType("application/json");
        response.getWriter().write("{\"success\": true, \"message\": \"Registration complete!\"}");
    }
}
