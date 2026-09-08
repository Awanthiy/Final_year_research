const pool = require("../config/db");

/* =========================================================
   GLOBAL ADMIN SEARCH
   Searches:
   - Farmers
   - Collectors
   - Collections
========================================================= */

exports.globalSearch = async (req, res) => {
  try {
    const q = String(req.query.q || "").trim();

    if (!q) {
      return res.status(200).json({
        success: true,
        results: [],
      });
    }

    const search = `%${q}%`;

    // ======================================================
    // FARMERS
    // ======================================================

    const [farmers] = await pool.query(
      `
      SELECT
        f.id,
        f.farmer_id,
        f.full_name,
        f.phone_number,
        f.nic_number,
        f.district,
        f.status,
        r.route_name
      FROM farmers f
      LEFT JOIN routes r
        ON f.route_id = r.id
      WHERE
        f.farmer_id LIKE ?
        OR f.full_name LIKE ?
        OR f.phone_number LIKE ?
        OR f.nic_number LIKE ?
        OR f.district LIKE ?
        OR r.route_name LIKE ?
      ORDER BY f.full_name ASC
      LIMIT 8
      `,
      [
        search,
        search,
        search,
        search,
        search,
        search,
      ]
    );

    // ======================================================
    // COLLECTORS
    // ======================================================

    const [collectors] = await pool.query(
      `
      SELECT
        c.id,
        c.collector_id,
        c.full_name,
        c.phone_number,
        c.nic_number,
        c.status,
        r.route_name
      FROM collectors c
      LEFT JOIN routes r
        ON c.route_id = r.id
      WHERE
        c.collector_id LIKE ?
        OR c.full_name LIKE ?
        OR c.phone_number LIKE ?
        OR c.nic_number LIKE ?
        OR r.route_name LIKE ?
      ORDER BY c.full_name ASC
      LIMIT 8
      `,
      [
        search,
        search,
        search,
        search,
        search,
      ]
    );

    // ======================================================
    // COLLECTIONS
    // ======================================================

    const [collections] = await pool.query(
      `
      SELECT
        c.id,
        c.collection_id,
        c.collection_date,
        c.status,
        c.net_weight,
        c.estimated_value,

        f.farmer_id,
        f.full_name AS farmer_name,

        col.collector_id,
        col.full_name AS collector_name

      FROM collections c

      INNER JOIN farmers f
        ON c.farmer_id = f.id

      INNER JOIN collectors col
        ON c.collector_id = col.id

      WHERE
        c.collection_id LIKE ?
        OR f.farmer_id LIKE ?
        OR f.full_name LIKE ?
        OR col.collector_id LIKE ?
        OR col.full_name LIKE ?

      ORDER BY c.id DESC
      LIMIT 8
      `,
      [
        search,
        search,
        search,
        search,
        search,
      ]
    );

    // ======================================================
    // FORMAT FARMERS
    // ======================================================

    const farmerResults = farmers.map((farmer) => ({
      type: "farmer",
      id: farmer.id,
      code: farmer.farmer_id,
      name: farmer.full_name,
      subtitle:
        farmer.phone_number ||
        farmer.district ||
        "",
      status: farmer.status,
      route_name: farmer.route_name || "",
    }));

    // ======================================================
    // FORMAT COLLECTORS
    // ======================================================

    const collectorResults = collectors.map(
      (collector) => ({
        type: "collector",
        id: collector.id,
        code: collector.collector_id,
        name: collector.full_name,
        subtitle:
          collector.phone_number || "",
        status: collector.status,
        route_name:
          collector.route_name || "",
      })
    );

    // ======================================================
    // FORMAT COLLECTIONS
    // ======================================================

    const collectionResults =
      collections.map((collection) => ({
        type: "collection",
        id: collection.id,
        code: collection.collection_id,
        name: collection.farmer_name,
        subtitle:
          `Collector: ${collection.collector_name}`,
        status: collection.status,
        date: collection.collection_date,
        value: collection.estimated_value,
        net_weight: collection.net_weight,
        farmer_id: collection.farmer_id,
        collector_id:
          collection.collector_id,
      }));

    // ======================================================
    // FINAL RESULTS
    // ======================================================

    return res.status(200).json({
      success: true,
      results: [
        ...farmerResults,
        ...collectorResults,
        ...collectionResults,
      ],
    });
  } catch (error) {
    console.error(
      "Global admin search error:",
      error
    );

    return res.status(500).json({
      success: false,
      message: "Server error",
    });
  }
};