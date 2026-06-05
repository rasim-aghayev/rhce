<?php
// 1️⃣ DB connection
$host = "localhost";	    // MariaDB server
$db   = "rhce13";           // Database
$user = "aghayev";          // User
$pass = "12345";            // Password

try {
    $pdo = new PDO(
        "mysql:host=$host;dbname=$db;charset=utf8",
        $user,
        $pass
    );
    $pdo->setAttribute(PDO::ATTR_ERRMODE, PDO::ERRMODE_EXCEPTION);
} catch (PDOException $e) {
    die("Xəta: " . $e->getMessage());
}

// 2️⃣ Students select
$sql = "SELECT * FROM students";
$stmt = $pdo->prepare($sql);
$stmt->execute();
$students = $stmt->fetchAll(PDO::FETCH_ASSOC);
?>

<!DOCTYPE html>
<html lang="az">
<head>
<meta charset="UTF-8">
<title>Students Management Panel</title>

<style>
body {
    font-family: "Segoe UI", Tahoma, sans-serif;
    background: linear-gradient(135deg, #1e1e2f, #252540);
    color: #fff;
    margin: 0;
    padding: 40px;
}
h2 {
    text-align: center;
    margin-bottom: 20px;
    font-size: 28px;
    letter-spacing: 1px;
}
.container {
    max-width: 1000px;
    margin: auto;
    background: #2f2f4f;
    padding: 25px;
    border-radius: 12px;
    box-shadow: 0 15px 40px rgba(0,0,0,0.4);
}
.search-box {
    margin-bottom: 15px;
}
.search-box input {
    width: 100%;
    padding: 10px;
    border-radius: 8px;
    border: none;
    font-size: 15px;
    outline: none;
}
table {
    width: 100%;
    border-collapse: collapse;
    margin-top: 15px;
}
th, td {
    padding: 12px;
    text-align: center;
}
th {
    background: #3f3f6f;
    cursor: pointer;
    user-select: none;
}
tr:nth-child(even) {
    background: rgba(255,255,255,0.05);
}
tr:hover {
    background: rgba(255,255,255,0.15);
    transition: 0.2s;
}
td {
    font-size: 15px;
}
.footer {
    text-align: center;
    margin-top: 15px;
    font-size: 13px;
    color: #bbb;
}

/* Responsive */
@media screen and (max-width: 700px) {
    table, thead, tbody, th, td, tr {
        display: block;
    }
    th {
        text-align: left;
    }
    td {
        text-align: left;
        padding-left: 50%;
        position: relative;
    }
    td::before {
        position: absolute;
        left: 10px;
        top: 12px;
        content: attr(data-label);
        font-weight: bold;
    }
}
</style>
</head>

<body>
<div class="container">
    <h2>🎓 Students Management Panel</h2>

    <div class="search-box">
        <input type="text" id="search" placeholder="Axtar... (ad, soyad, email, yaş)">
    </div>

    <table id="studentsTable">
        <thead>
        <tr>
            <th onclick="sortTable(0)">ID ⬍</th>
            <th onclick="sortTable(1)">Ad ⬍</th>
            <th onclick="sortTable(2)">Soyad ⬍</th>
            <th onclick="sortTable(3)">Yaş ⬍</th>
            <th onclick="sortTable(4)">Email ⬍</th>
        </tr>
        </thead>
        <tbody>
        <?php foreach ($students as $s): ?>
        <tr>
            <td data-label="ID"><?= htmlspecialchars($s['id']) ?></td>
            <td data-label="Ad"><?= htmlspecialchars($s['name']) ?></td>
            <td data-label="Soyad"><?= htmlspecialchars($s['surname']) ?></td>
            <td data-label="Yaş"><?= htmlspecialchars($s['age']) ?></td>
            <td data-label="Email"><?= htmlspecialchars($s['email']) ?></td>
        </tr>
        <?php endforeach; ?>
        </tbody>
    </table>

    <div class="footer">
        © <?= date("Y") ?> RHCE Student Lab | Powered by PHP & MariaDB
    </div>
</div>

<script>
// 🔍 Search
document.getElementById("search").addEventListener("keyup", function() {
    let filter = this.value.toLowerCase();
    let rows = document.querySelectorAll("#studentsTable tbody tr");

    rows.forEach(row => {
        row.style.display = row.textContent.toLowerCase().includes(filter) ? "" : "none";
    });
});

// ↕️ Sort
function sortTable(n) {
    let table = document.getElementById("studentsTable");
    let rows = Array.from(table.rows).slice(1);
    let asc = table.getAttribute("data-sort") !== "asc";
    table.setAttribute("data-sort", asc ? "asc" : "desc");

    rows.sort((a, b) => {
        let x = a.cells[n].innerText.toLowerCase();
        let y = b.cells[n].innerText.toLowerCase();
        return asc ? x.localeCompare(y, undefined, {numeric:true}) : y.localeCompare(x, undefined, {numeric:true});
    });

    rows.forEach(row => table.tBodies[0].appendChild(row));
}
</script>
</body>
</html>

