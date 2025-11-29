<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <title>Face Recognition Login</title>

  <style>
    body {
      font-family: Arial, sans-serif;
      background-color: #f3f4f6;
      text-align: center;
      padding: 30px;
    }
    h2 { color: #222; }
    video, canvas {
      border-radius: 10px;
      box-shadow: 0 0 10px rgba(0,0,0,0.2);
      margin-top: 15px;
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
      background-color: #4caf50;
      color: white;
      padding: 10px 20px;
      border-radius: 6px;
      cursor: pointer;
      margin-top: 20px;
      font-size: 16px;
    }
  </style>
</head>
<body>

<h2>Face Recognition Login</h2>

<div id="video-container">
  <video id="video" width="480" height="360" autoplay muted playsinline></video>
  <canvas id="canvas" width="480" height="360"></canvas>
</div>

<br>
<button onclick="loginWithFace()">Login with Face</button>

<script>
let videoStream = null;
let video = document.getElementById("video");
let canvas = document.getElementById("canvas");
let ctx = canvas.getContext("2d");

let processing = false;
let autoRetryInterval;

async function startCamera() {
  videoStream = await navigator.mediaDevices.getUserMedia({ video: true });
  video.srcObject = videoStream;
  drawFaceBox("gray", "Align your face");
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
  ctx.fillStyle = color;
  ctx.font = "18px Arial";
  ctx.fillText(text, 110, 30);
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
    drawFaceBox("red", "Multiple faces! Only one allowed");
    clearInterval(autoRetryInterval);
    setTimeout(() => startAutoRetry(), 2500);
  }
  else if (result.error === "No face detected") {
    drawFaceBox("gray", "No face found");
  }
  else {
    drawFaceBox("red", "Not recognized");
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
