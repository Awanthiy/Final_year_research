const mysql = require("mysql2/promise");
require("dotenv").config();

// Reuse the same pool during warm Vercel serverless instances
const globalForMysql = globalThis;

if (!globalForMysql.mysqlPool) {
  globalForMysql.mysqlPool = mysql.createPool({
    host: process.env.DB_HOST,
    user: process.env.DB_USER,
    password: process.env.DB_PASSWORD,
    database: process.env.DB_NAME,
    port: Number(process.env.DB_PORT) || 3306,

    // Clever Cloud allows only 5 connections for this DB user.
    // Keep this low because Vercel can create multiple instances.
    connectionLimit: 1,

    waitForConnections: true,
    queueLimit: 0,

    // Helps avoid stale connections
    enableKeepAlive: true,
    keepAliveInitialDelay: 0,

    connectTimeout: 10000,
  });
}

const pool = globalForMysql.mysqlPool;

module.exports = pool;