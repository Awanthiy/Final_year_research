const express = require("express");

const router = express.Router();

const {
  globalSearch,
} = require("../controllers/adminSearchController");

/* =========================================================
   GLOBAL SEARCH

   GET /api/admin/search?q=...
========================================================= */

router.get(
  "/search",
  globalSearch
);

module.exports = router;