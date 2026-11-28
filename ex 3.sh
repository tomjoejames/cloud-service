#!/bin/bash
set -e

echo "=== Installing lightweight web server ==="
sudo apt update
sudo apt install -y nginx

echo "=== Creating bookstore website ==="
sudo mkdir -p /var/www/bookstore

sudo tee /var/www/bookstore/index.html > /dev/null <<'EOF'
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Cloud Bookstore</title>
<style>
* { box-sizing: border-box; }
body {
  margin: 0;
  font-family: Arial, sans-serif;
  background: #f4f5f8;
  color: #222;
}
header {
  background: #243b55;
  color: white;
  padding: 22px 7%;
  display: flex;
  justify-content: space-between;
  align-items: center;
}
header h1 { margin: 0; }
.hero {
  background: #dce8f5;
  padding: 40px 7%;
  text-align: center;
}
.hero h2 { font-size: 30px; }
.search {
  padding: 12px;
  width: min(90%, 400px);
  border: 1px solid #bbb;
  border-radius: 6px;
}
.container { padding: 30px 7%; }
.books {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(190px, 1fr));
  gap: 20px;
}
.book {
  background: white;
  padding: 20px;
  border-radius: 10px;
  box-shadow: 0 2px 8px #0001;
  text-align: center;
}
.cover {
  font-size: 65px;
  padding: 15px;
  background: #eef2f8;
  border-radius: 8px;
}
.price { color: #167447; font-weight: bold; }
button {
  background: #243b55;
  color: white;
  border: 0;
  padding: 11px 18px;
  border-radius: 5px;
  cursor: pointer;
}
footer {
  background: #243b55;
  color: white;
  padding: 20px;
  text-align: center;
}
</style>
</head>
<body>

<header>
  <h1>📚 Cloud Bookstore</h1>
  <div>🛒 Cart: <span id="cart">0</span></div>
</header>

<section class="hero">
  <h2>Welcome to Our Online Bookstore</h2>
  <p>Discover your next favourite book!</p>
  <input class="search" id="search"
         placeholder="Search for books..."
         oninput="filterBooks()">
</section>

<main class="container">
  <h2>Available Books</h2>
  <div class="books" id="books"></div>
</main>

<footer>
  <p>Cloud Bookstore | Hosted on AWS EC2</p>
  <p>Online Book Shopping Demonstration</p>
</footer>

<script>
const inventory = [
  {name:"The Alchemist",author:"Paulo Coelho",price:299,icon:"📘"},
  {name:"Atomic Habits",author:"James Clear",price:399,icon:"📗"},
  {name:"Clean Code",author:"Robert Martin",price:499,icon:"📙"},
  {name:"Rich Dad Poor Dad",author:"Robert Kiyosaki",price:349,icon:"📕"},
  {name:"The Psychology of Money",author:"Morgan Housel",price:299,icon:"📔"},
  {name:"Wings of Fire",author:"A.P.J. Abdul Kalam",price:250,icon:"📚"}
];

let cart = 0;

function displayBooks(items) {
  document.getElementById("books").innerHTML = items.map((book,i) => `
    <div class="book">
      <div class="cover">${book.icon}</div>
      <h3>${book.name}</h3>
      <p>${book.author}</p>
      <p class="price">₹${book.price}</p>
      <button onclick="addToCart()">Add to Cart</button>
    </div>
  `).join("");
}

function addToCart() {
  cart++;
  document.getElementById("cart").textContent = cart;
}

function filterBooks() {
  const query = document.getElementById("search").value.toLowerCase();
  displayBooks(inventory.filter(book =>
    book.name.toLowerCase().includes(query) ||
    book.author.toLowerCase().includes(query)
  ));
}

displayBooks(inventory);
</script>

</body>
</html>
EOF

echo "=== Configuring Nginx ==="

sudo tee /etc/nginx/sites-available/bookstore > /dev/null <<'EOF'
server {
    listen 80;
    server_name _;
    root /var/www/bookstore;
    index index.html;

    location / {
        try_files $uri $uri/ =404;
    }
}
EOF

sudo ln -sf /etc/nginx/sites-available/bookstore /etc/nginx/sites-enabled/bookstore
sudo rm -f /etc/nginx/sites-enabled/default

sudo nginx -t
sudo systemctl enable nginx
sudo systemctl restart nginx

echo "=== BOOKSTORE DEPLOYED ==="
echo "Find your EC2 Public IPv4 address."
echo "Open http://YOUR-PUBLIC-IP"
