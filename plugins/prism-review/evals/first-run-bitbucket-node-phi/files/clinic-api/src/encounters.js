const { Pool } = require("pg");

const pool = new Pool({ connectionString: process.env.DATABASE_URL });

async function recentEncounters(patientId) {
  const { rows } = await pool.query(
    "SELECT id, icd10_code, seen_at FROM encounters WHERE patient_id = $1 ORDER BY seen_at DESC LIMIT 20",
    [patientId],
  );
  return rows;
}

module.exports = { recentEncounters };
