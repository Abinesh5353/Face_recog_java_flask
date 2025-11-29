package com.facelogin.servlet;

import java.io.*;
import java.net.*;
import javax.servlet.*;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

//@WebServlet("/SendToPythonServlet") // ✅ Makes sure Tomcat maps it correctly

public class SendToPythonServlet extends HttpServlet {

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
    	// 🟢 DEBUG: Log when JSP calls this servlet
        System.out.println("📸 [JAVA] Received image data from JSP...");
        // ✅ Allow JSON body from JSP JavaScript fetch
        StringBuilder sb = new StringBuilder();
        try (BufferedReader reader = request.getReader()) {
            String line;
            while ((line = reader.readLine()) != null) {
                sb.append(line);
            }
        }
        String jsonData = sb.toString();
     // 🟢 DEBUG: Print what data you got from JSP
        System.out.println("📦 [JAVA] JSON received from JSP: " + jsonData);
        // ✅ Send this JSON to your Python Flask API
        URL url = new URL("http://127.0.0.1:5000/save_face");
        HttpURLConnection conn = (HttpURLConnection) url.openConnection();
        conn.setRequestMethod("POST");
        conn.setRequestProperty("Content-Type", "application/json");
        conn.setDoOutput(true);

        try (OutputStream os = conn.getOutputStream()) {
            byte[] input = jsonData.getBytes("utf-8");
            os.write(input, 0, input.length);
        }
     // 🟢 DEBUG: Indicate data sent to Python
        System.out.println("➡️ [JAVA] Sent data to Flask API...");
        // ✅ Get Python’s response
        StringBuilder pythonResponse = new StringBuilder();
        try (BufferedReader br = new BufferedReader(
                new InputStreamReader(conn.getInputStream(), "utf-8"))) {
            String line;
            while ((line = br.readLine()) != null) {
                pythonResponse.append(line.trim());
            }
        }
     // 🟢 DEBUG: Print Flask’s response
        System.out.println("✅ [JAVA] Response from Flask: " + pythonResponse.toString());

        // ✅ Return Python response to front-end
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        response.getWriter().write(pythonResponse.toString());
    }
}
