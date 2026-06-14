const express = require("express");
const mysql = require("mysql2");
const cors = require("cors");
const bodyParser = require("body-parser");

// 🔐 JWT & BCRYPT
const jwt = require("jsonwebtoken");
const bcrypt = require("bcryptjs");

const app = express();
app.use(cors());
app.use(bodyParser.json());

// 🔑 SECRET KEY
const SECRET_KEY = "RAHASIA_SUPER";

// =======================
// 🔌 KONEKSI DATABASE
// =======================
const db = mysql.createConnection({
  host: "localhost",
  user: "root",
  password: "",
  database: "db_sekolah",
});

db.connect((err) => {
  if (err) {
    console.error("Database Tidak Terhubung! " + err);
    return;
  }
  console.log("Terhubung ke MySQL!");
});

// =======================
// 🔐 MIDDLEWARE JWT
// =======================
function verifyToken(req, res, next) {
  const bearer = req.headers["authorization"];

  if (!bearer) {
    return res.status(403).json({ message: "Token tidak ada" });
  }

  const token = bearer.split(" ")[1];

  jwt.verify(token, SECRET_KEY, (err, decoded) => {
    if (err) {
      return res.status(401).json({ message: "Token tidak valid" });
    }

    req.user = decoded;
    next();
  });
}

// =======================
// 👤 REGISTER
// =======================
app.post("/register", async (req, res) => {
  const { username, password } = req.body;

  try {
    const hashed = await bcrypt.hash(password, 10);

    db.query(
      "INSERT INTO users (username, password) VALUES (?, ?)",
      [username, hashed],
      (err) => {
        if (err) return res.status(500).send(err);

        res.json({ message: "Register berhasil" });
      },
    );
  } catch (err) {
    res.status(500).send(err);
  }
});

// =======================
// 🔑 LOGIN
// =======================
app.post("/login", (req, res) => {
  const { username, password } = req.body;

  db.query(
    "SELECT * FROM users WHERE username = ?",
    [username],
    async (err, results) => {
      if (err) return res.status(500).send(err);

      if (results.length === 0) {
        return res.status(401).json({ message: "User tidak ditemukan" });
      }

      const user = results[0];

      const isMatch = await bcrypt.compare(password, user.password);

      if (!isMatch) {
        return res.status(401).json({ message: "Password salah" });
      }

      const token = jwt.sign(
        { id: user.id, username: user.username },
        SECRET_KEY,
        { expiresIn: "1d" },
      );

      res.json({ token });
    },
  );
});

// =======================
// 📚 SISWA (PROTECTED)
// =======================

// GET semua siswa
app.get("/siswa", verifyToken, (req, res) => {
  db.query("SELECT * FROM siswa", (err, results) => {
    if (err) return res.status(500).send(err);
    res.json(results);
  });
});

// TAMBAH siswa
app.post("/siswa", verifyToken, (req, res) => {
  const { nama, kelas, nis } = req.body;

  const sql = "INSERT INTO siswa (nama, kelas, nis) VALUES (?, ?, ?)";

  db.query(sql, [nama, kelas, nis], (err, results) => {
    if (err) return res.status(500).send(err);
    res.json({ message: "Data masuk!", id: results.insertId });
  });
});

// DELETE siswa
app.delete("/siswa/:id", verifyToken, (req, res) => {
  const { id } = req.params;

  db.query("DELETE FROM siswa WHERE id = ?", [id], (err) => {
    if (err) return res.status(500).send(err);
    res.json({ message: "Data dihapus!" });
  });
});

// =======================
// 📄 JENIS CATATAN (PROTECTED)
// =======================
app.get("/jenis_catatan/:tipe", verifyToken, (req, res) => {
  const { tipe } = req.params;

  const sql = "SELECT * FROM jenis_catatan WHERE tipe = ?";

  db.query(sql, [tipe], (err, results) => {
    if (err) return res.status(500).send(err);
    res.json(results);
  });
});

// =======================
const PORT = process.env.PORT || 3000;
app.listen(PORT, () => {
  console.log(`Server berjalan di port ${PORT}`);
});
