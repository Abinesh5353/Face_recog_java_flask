<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <title>Face Recognition Login</title>

  <!-- PROFESSIONAL FONT -->
  <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@300;400;500;600&display=swap" rel="stylesheet">

  <style>
    body {
      font-family: 'Poppins', sans-serif;
      background: linear-gradient(135deg, #1B4B79, #0D1C2E);
      margin: 0;
      padding: 40px 0;
      text-align: center;
      color: #fff;
    }

    .login-box {
      width: 90%;
      max-width: 600px;
      margin: auto;
      background: #ffffff;
      padding: 40px;
      border-radius: 18px;
  
      animation: fadeIn 0.7s ease-in-out;
      color: #1B4B79;
    }

    @keyframes fadeIn {
      from { opacity: 0; transform: translateY(20px); }
      to { opacity: 1; transform: translateY(0); }
    }

    h2 {
      margin-bottom: 10px;
      font-weight: 600;
    }

    p {
      margin-top: 0;
      margin-bottom: 20px;
    }

    video, canvas {
      border-radius: 12px;
      
      width: 100%;
      max-width: 480px;
      margin-top: 10px;
    }

    #video-container {
      position: relative;
      display: inline-block;
    }

    canvas {
      position: absolute;
      top: 0;
      left: 0;
      z-index: 2;
    }

    button {
      width: 100%;
      max-width: 480px;
      padding: 14px;
      margin-top: 25px;
      font-size: 16px;
      border: none;
      background: linear-gradient(90deg, #1B4B79, #3FA9F5);
      color: #fff;
      border-radius: 10px;
      cursor: pointer;
      font-weight: 500;
      transition: 0.3s;
    }

    button:hover {
      opacity: 0.92;
      transform: translateY(-2px);
    }

  </style>
</head>

<body>

  <div class="login-box">
    <h2>Face Recognition Login</h2>
    <p>Please align your face inside the frame</p>

    <div id="video-container">
      <video id="video" width="480" height="360" autoplay muted playsinline></video>
      <canvas id="canvas" width="480" height="360"></canvas>
    </div>

    <button onclick="loginWithFace()">Login with Face</button>
  </div>


<script>
let videoStream = null;
let video = document.getElementById("video");
let canvas = document.getElementById("canvas");
let ctx = canvas.getContext("2d");

let processing = false;
let autoRetryInterval;

async function startCamera() {
  try {
    videoStream = await navigator.mediaDevices.getUserMedia({ video: true });
    video.srcObject = videoStream;
    drawFaceBox("gray", "Align your face here");
  } catch (e) {
    alert("Camera access denied");
  }
}

function stopCamera() {
  if (videoStream) {
    videoStream.getTracks().forEach(t => t.stop());
  }
  clearInterval(autoRetryInterval);
}

function drawFaceBox(color, text="") {
  ctx.clearRect(0,0,480,360);
  ctx.strokeStyle = color;
  ctx.lineWidth = 3;
  ctx.strokeRect(80,40,320,280);

  ctx.font = "18px Poppins";
  ctx.fillStyle = color;
  ctx.fillText(text, 120, 30);
}

async function loginWithFace() {
  if (processing) return;
  processing = true;

  drawFaceBox("yellow", "Detecting...");
  ctx.drawImage(video, 0, 0, canvas.width, canvas.height);

  const img64 = canvas.toDataURL("image/png");

  const response = await fetch("http://localhost:5000/verify_face", {
    method: "POST",
    headers: {"Content-Type":"application/json"},
    body: JSON.stringify({ imageData: img64 })
  });

  const result = await response.json();

  if (result.match) {
    drawFaceBox("green", "Welcome " + result.userId);
    stopCamera();
    setTimeout(() => {
      window.location.href = "dashboard.jsp?user=" + result.userId;
    }, 1500);
  }
  else if (result.error === "Multiple faces detected") {
    drawFaceBox("red", "Multiple faces detected!");
  }
  else if (result.error === "No face detected") {
    drawFaceBox("gray", "No face detected");
  }
  else {
    drawFaceBox("red", "Face not recognized");
  }

  processing = false;
}

function startAutoRetry() {
  autoRetryInterval = setInterval(() => {
    if (!processing) loginWithFace();
  }, 2500);
}

window.onload = () => {
  startCamera();
  startAutoRetry();
}
</script>

</body>
</html>
