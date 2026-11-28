#!/bin/bash
set -e

echo "===== STUDENT ATTENDANCE SYSTEM ====="

# Install Nginx on fresh Ubuntu
sudo apt update
sudo apt install -y nginx

# Create website directory
sudo mkdir -p /var/www/attendance

# Create attendance application
sudo tee /var/www/attendance/index.html > /dev/null <<'EOF'
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Student Attendance System</title>
<style>
* { box-sizing: border-box; }
body {
  margin: 0;
  font-family: Arial, sans-serif;
  background: #f3f5f9;
  color: #222;
}
header {
  background: #243b55;
  color: white;
  padding: 22px 7%;
}
header h1 { margin: 0; }
.container {
  max-width: 1000px;
  margin: 30px auto;
  padding: 0 18px;
}
.summary {
  display: grid;
  grid-template-columns: repeat(auto-fit,minmax(140px,1fr));
  gap: 15px;
  margin: 20px 0;
}
.card {
  background: white;
  padding: 20px;
  border-radius: 10px;
  box-shadow: 0 2px 8px #0001;
}
.card h2 { margin: 5px 0; }
.toolbar {
  display: flex;
  flex-wrap: wrap;
  gap: 10px;
  margin: 20px 0;
}
input, button {
  padding: 11px;
  border-radius: 6px;
  border: 1px solid #ccc;
}
button {
  background: #243b55;
  color: white;
  border: 0;
  cursor: pointer;
}
button:hover { opacity: .85; }
table {
  width: 100%;
  border-collapse: collapse;
  background: white;
  border-radius: 10px;
  overflow: hidden;
}
th, td {
  padding: 14px;
  text-align: left;
  border-bottom: 1px solid #eee;
}
th { background: #e9edf4; }
.present { background: #16834b; }
.absent { background: #c0392b; }
.status { font-weight: bold; }
footer {
  text-align: center;
  padding: 25px;
  color: #666;
}
</style>
</head>
<body>

<header>
  <h1>🎓 Student Attendance System</h1>
  <p>Student Attendance Management Dashboard</p>
</header>

<div class="container">

  <h2>Attendance Dashboard</h2>

  <label>Select Date: </label>
  <input type="date" id="date">

  <div class="summary">
    <div class="card">
      <p>Total Students</p>
      <h2 id="total">0</h2>
    </div>
    <div class="card">
      <p>Present</p>
      <h2 id="presentCount">0</h2>
    </div>
    <div class="card">
      <p>Absent</p>
      <h2 id="absentCount">0</h2>
    </div>
  </div>

  <h2>Manage Students</h2>

  <div class="toolbar">
    <input id="studentName" placeholder="Student name">
    <input id="rollNumber" placeholder="Roll number">
    <button onclick="addStudent()">Add Student</button>
  </div>

  <h2>Attendance Register</h2>

  <div style="overflow-x:auto">
    <table>
      <thead>
        <tr>
          <th>Roll No.</th>
          <th>Student Name</th>
          <th>Status</th>
          <th>Action</th>
        </tr>
      </thead>
      <tbody id="studentList"></tbody>
    </table>
  </div>

  <div class="toolbar">
    <button onclick="markAll('Present')">Mark All Present</button>
    <button onclick="saveAttendance()">Save Attendance</button>
    <button onclick="resetAttendance()">Reset Today's Attendance</button>
  </div>

  <p id="message"></p>

</div>

<footer>
  Student Attendance System | Hosted on AWS EC2
</footer>

<script>
const defaultStudents = [
  {roll:"101",name:"Arun"},
  {roll:"102",name:"Priya"},
  {roll:"103",name:"Rahul"},
  {roll:"104",name:"Divya"},
  {roll:"105",name:"Karthik"}
];

let students = JSON.parse(localStorage.getItem("students")) || defaultStudents;
let attendance = JSON.parse(localStorage.getItem("attendance")) || {};

const dateInput = document.getElementById("date");
dateInput.value = new Date().toLocaleDateString("en-CA");

function getRecords() {
  if (!attendance[dateInput.value]) {
    attendance[dateInput.value] = {};
  }
  return attendance[dateInput.value];
}

function render() {
  const records = getRecords();

  document.getElementById("studentList").innerHTML =
    students.map(s => {
      const status = records[s.roll] || "Not Marked";
      return `
      <tr>
        <td>${s.roll}</td>
        <td>${s.name}</td>
        <td class="status">${status}</td>
        <td>
          <button class="present" onclick="mark('${s.roll}','Present')">Present</button>
          <button class="absent" onclick="mark('${s.roll}','Absent')">Absent</button>
        </td>
      </tr>`;
    }).join("");

  updateCounts();
}

function mark(roll,status) {
  getRecords()[roll] = status;
  render();
}

function markAll(status) {
  students.forEach(s => getRecords()[s.roll] = status);
  render();
}

function updateCounts() {
  const records = getRecords();
  const present = students.filter(s => records[s.roll] === "Present").length;
  const absent = students.filter(s => records[s.roll] === "Absent").length;

  document.getElementById("total").textContent = students.length;
  document.getElementById("presentCount").textContent = present;
  document.getElementById("absentCount").textContent = absent;
}

function addStudent() {
  const name = document.getElementById("studentName").value.trim();
  const roll = document.getElementById("rollNumber").value.trim();

  if (!name || !roll) {
    alert("Enter both student name and roll number");
    return;
  }

  if (students.some(s => s.roll === roll)) {
    alert("Roll number already exists");
    return;
  }

  students.push({roll,name});
  localStorage.setItem("students",JSON.stringify(students));

  document.getElementById("studentName").value = "";
  document.getElementById("rollNumber").value = "";
  render();
}

function saveAttendance() {
  localStorage.setItem("attendance",JSON.stringify(attendance));
  document.getElementById("message").textContent =
    "Attendance saved successfully!";
}

function resetAttendance() {
  if (confirm("Reset attendance for this date?")) {
    attendance[dateInput.value] = {};
    saveAttendance();
    render();
  }
}

dateInput.addEventListener("change",render);

render();
</script>

</body>
</html>
EOF

# Configure Nginx
sudo tee /etc/nginx/sites-available/attendance > /dev/null <<'EOF'
server {
    listen 80;
    server_name _;
    root /var/www/attendance;
    index index.html;

    location / {
        try_files $uri $uri/ =404;
    }
}
EOF

# Enable website
sudo ln -sf /etc/nginx/sites-available/attendance /etc/nginx/sites-enabled/attendance
sudo rm -f /etc/nginx/sites-enabled/default

# Start Nginx
sudo nginx -t
sudo systemctl enable nginx
sudo systemctl restart nginx

echo "================================"
echo "ATTENDANCE SYSTEM DEPLOYED!"
echo "Open http://YOUR-EC2-PUBLIC-IP"
echo "================================"
