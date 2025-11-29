<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8" %>
<!DOCTYPE html>
<html lang="en">

<head>
  <meta charset="UTF-8">
  <title>Admin Face Registration</title>

  <!-- GOOGLE FONT -->
  <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@300;400;500;600&display=swap" rel="stylesheet">

  <style>
    body {
      font-family: 'Poppins', sans-serif;
      background: linear-gradient(135deg, #1B4B79, #0D1C2E);
      margin: 0;
      padding: 0;
      color: #333;
    }

    .container {
      width: 90%;
      max-width: 750px;
      margin: 40px auto;
      background: #ffffff;
      border-radius: 15px;
      box-shadow: 0px 8px 28px rgba(0, 0, 0, 0.18);
      padding: 35px;
      animation: fadeIn 0.7s ease-in-out;
    }

    @keyframes fadeIn {
      from { opacity: 0; transform: translateY(20px); }
      to { opacity: 1; transform: translateY(0); }
    }

    h2 {
      text-align: center;
      color: #1B4B79;
      font-weight: 600;
      margin-bottom: 20px;
    }

    .progress {
      height: 10px;
      background: #e2e6ea;
      border-radius: 50px;
      margin-bottom: 25px;
    }

    .progress-bar {
      height: 100%;
      width: 0%;
      background: linear-gradient(90deg, #1B4B79, #3FA9F5);
      border-radius: 50px;
      transition: width 0.5s ease-in-out;
    }

    .step {
      display: none;
    }

    .step.active {
      display: block;
    }

    label {
      font-weight: 500;
      margin-top: 10px;
      display: block;
    }

    input,
    select {
      width: 100%;
      padding: 12px;
      margin-top: 6px;
      border: 1px solid #cfd6dd;
      border-radius: 8px;
      outline: none;
      transition: 0.3s;
      background: #f8fafc;
    }

    input:focus,
    select:focus {
      border-color: #1B4B79;
      box-shadow: 0 0 5px rgba(0, 91, 180, 0.4);
    }

    video, canvas {
      border-radius: 12px;
      box-shadow: 0 4px 20px rgba(0, 0, 0, 0.20);
      margin-top: 10px;
    }

    .btn {
      background: linear-gradient(90deg, #1B4B79, #3FA9F5);
      border: none;
      color: #fff;
      padding: 12px 20px;
      border-radius: 8px;
      font-size: 16px;
      cursor: pointer;
      margin-top: 15px;
      width: 100%;
      transition: 0.3s;
      font-weight: 500;
    }

    .btn:hover {
      opacity: 0.9;
      transform: translateY(-2px);
    }

    .status-text {
      text-align: center;
      font-size: 18px;
      font-weight: 500;
      margin-top: 15px;
      color: #1B4B79;
    }

  </style>
</head>

<body>

  <div class="container">

    <h2>Admin Face Registration</h2>
    <div class="progress">
      <div class="progress-bar" id="progressBar"></div>
    </div>

    <!-- STEP 1 -->
    <div class="step active" id="step1">
      <h3>Step 1: Enter User Details</h3>

      <label>Full Name</label>
      <input type="text" id="fullName" placeholder="Enter full name" required>

      <label>User ID</label>
      <input type="text" id="userId" placeholder="Enter unique ID" required>

      <label>Role</label>
      <select id="role">
        <option value="">Select role</option>
        <option value="student">Student</option>
        <option value="teacher">Teacher</option>
        <option value="admin">Admin</option>
      </select>

      <button class="btn" onclick="startRegistration()">Next</button>
    </div>

    <!-- STEP 2 -->
    <div class="step" id="step2">
      <h3>Step 2: Capture Angled Photos</h3>
      <p class="status-text" id="angleStatus">Current Angle: front</p>

      <video id="video" width="480" height="350" autoplay></video>
      <canvas id="canvas" width="480" height="350" style="display:none;"></canvas>

      <button class="btn" onclick="captureAngle()">Capture Angle</button>
    </div>

    <!-- STEP 3 -->
    <div class="step" id="step3">
      <h3>Step 3: Finalizing Registration</h3>
      <p class="status-text">Encoding your images…</p>
      <p style="text-align:center;">Please wait while the system processes the captured photos.</p>
    </div>

    <!-- STEP 4 -->
    <div class="step" id="step4">
      <h3>Registration Complete</h3>
      <p class="status-text">🎉 User has been registered successfully!</p>

      <button class="btn" onclick="restart()">Register Another User</button>
    </div>

  </div>

  <script>
    let currentStep = 1;
    let currentAngle = 0;
    const angles = ["front", "left", "right", "up", "down"];

    function updateProgress() {
      document.getElementById("progressBar").style.width = (currentStep - 1) * 33 + "%";
    }

    function nextStep() {
      document.getElementById("step" + currentStep).classList.remove("active");
      currentStep++;
      document.getElementById("step" + currentStep).classList.add("active");
      updateProgress();
    }

    function startRegistration() {
      const fullName = document.getElementById("fullName").value.trim();
      const userId = document.getElementById("userId").value.trim();
      const role = document.getElementById("role").value;

      if (fullName === "" || userId === "" || role === "") {
        alert("⚠️ All fields are required!");
        return;
      }

      nextStep();
      startCamera("video");
    }

    function startCamera(videoId) {
      navigator.mediaDevices.getUserMedia({ video: true })
        .then(stream => document.getElementById(videoId).srcObject = stream);
    }

    function stopCamera() {
      let video = document.getElementById("video");
      let stream = video.srcObject;
      if (stream) {
        stream.getTracks().forEach(track => track.stop());
        video.srcObject = null;
      }
    }

    function captureAngle() {
      const video = document.getElementById("video");
      const canvas = document.getElementById("canvas");
      const ctx = canvas.getContext("2d");

      ctx.drawImage(video, 0, 0, canvas.width, canvas.height);
      const imageData = canvas.toDataURL("image/png");

      const angle = angles[currentAngle];
      const userId = document.getElementById("userId").value;
      const fullName = document.getElementById("fullName").value;
      const role = document.getElementById("role").value;

      fetch("http://localhost:5000/save_face", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
          userId,
          name: fullName,
          role,
          angle,
          imageData
        })
      })
        .then(resp => resp.json())
        .then(data => {

          if (!data.success) {
            alert(data.message || "Error occurred!");
            return;
          }

          currentAngle++;

          if (currentAngle < angles.length) {
            document.getElementById("angleStatus").innerText =
              "Current Angle: " + angles[currentAngle];
          } else {
            stopCamera();
            nextStep();

            setTimeout(() => nextStep(), 3000);
          }
        })
        .catch(err => alert("Server error!"));
    }

    function restart() {
      location.reload();
    }
  </script>

</body>
</html>
