require("dotenv").config();

const request = require("supertest");
const app = require("../server");
const pool = require("../config/db");

describe("Tea Collection Management System - Backend API Tests", () => {
  let farmerToken;
  let collectorToken;

  let farmer;
  let collector;
  let admin;

  const farmerPhone = process.env.TEST_FARMER_PHONE;
  const farmerPassword = process.env.TEST_FARMER_PASSWORD;

  const collectorPhone = process.env.TEST_COLLECTOR_PHONE;
  const collectorPassword = process.env.TEST_COLLECTOR_PASSWORD;

  const adminEmail = process.env.TEST_ADMIN_EMAIL;
  const adminPassword = process.env.TEST_ADMIN_PASSWORD;

  // Actual existing farmer used for integration testing
  const TEST_FARMER_ID = "FRM00076";

  // ----------------------------------------------------
  // Check required test environment variables
  // ----------------------------------------------------
  beforeAll(() => {
    const requiredVariables = {
      TEST_FARMER_PHONE: farmerPhone,
      TEST_FARMER_PASSWORD: farmerPassword,
      TEST_COLLECTOR_PHONE: collectorPhone,
      TEST_COLLECTOR_PASSWORD: collectorPassword,
      TEST_ADMIN_EMAIL: adminEmail,
      TEST_ADMIN_PASSWORD: adminPassword,
    };

    const missingVariables = Object.entries(requiredVariables)
      .filter(([, value]) => !value)
      .map(([key]) => key);

    if (missingVariables.length > 0) {
      throw new Error(
        `Missing test environment variables: ${missingVariables.join(", ")}`
      );
    }
  });

  // ====================================================
  // TC01 - API Health Check
  // ====================================================
  test("TC01 - API health check should return success", async () => {
    const response = await request(app).get("/");

    expect(response.statusCode).toBe(200);
    expect(response.body.success).toBe(true);
  });

  // ====================================================
  // TC02 - Valid Farmer Login
  // ====================================================
  test("TC02 - Farmer should login with valid credentials", async () => {
    const response = await request(app)
      .post("/api/auth/login/password")
      .send({
        phone_number: farmerPhone,
        password: farmerPassword,
      });

    expect(response.statusCode).toBe(200);
    expect(response.body.success).toBe(true);
    expect(response.body.token).toBeDefined();
    expect(response.body.farmer).toBeDefined();

    farmerToken = response.body.token;
    farmer = response.body.farmer;
  });

  // ====================================================
  // TC03 - Invalid Farmer Password
  // ====================================================
  test("TC03 - Farmer login should fail with invalid password", async () => {
    const response = await request(app)
      .post("/api/auth/login/password")
      .send({
        phone_number: farmerPhone,
        password: "WrongPassword123!",
      });

    expect(response.statusCode).toBe(401);
    expect(response.body.success).toBe(false);
  });

  // ====================================================
  // TC04 - Farmer Login Validation
  // ====================================================
  test("TC04 - Farmer login should reject missing credentials", async () => {
    const response = await request(app)
      .post("/api/auth/login/password")
      .send({
        phone_number: farmerPhone,
      });

    expect(response.statusCode).toBe(400);
    expect(response.body.success).toBe(false);
  });

  // ====================================================
  // TC05 - Farmer Registration Validation
  // ====================================================
  test("TC05 - Farmer registration should reject missing required fields", async () => {
    const response = await request(app)
      .post("/api/auth/register")
      .send({
        full_name: "Test Farmer",
      });

    expect(response.statusCode).toBe(400);
    expect(response.body.success).toBe(false);
  });

  // ====================================================
  // TC06 - Duplicate Farmer Phone Number
  // ====================================================
  test("TC06 - Farmer registration should reject duplicate phone number", async () => {
    expect(farmer).toBeDefined();

    const response = await request(app)
      .post("/api/auth/register")
      .send({
        full_name: "Duplicate Test Farmer",
        nic_number: `TEST${Date.now()}`,
        phone_number: farmerPhone,
        password: "TestPassword123",
        district: "Gampaha",
      });

    expect(response.statusCode).toBe(409);
    expect(response.body.success).toBe(false);
  });

  // ====================================================
  // TC07 - Valid Collector Login
  // ====================================================
  test("TC07 - Collector should login with valid credentials", async () => {
    const response = await request(app)
      .post("/api/collector-auth/login")
      .send({
        phone_number: collectorPhone,
        password: collectorPassword,
      });

    expect(response.statusCode).toBe(200);
    expect(response.body.success).toBe(true);
    expect(response.body.token).toBeDefined();
    expect(response.body.collector).toBeDefined();

    collectorToken = response.body.token;
    collector = response.body.collector;
  });

  // ====================================================
  // TC08 - Invalid Collector Password
  // ====================================================
  test("TC08 - Collector login should fail with invalid password", async () => {
    const response = await request(app)
      .post("/api/collector-auth/login")
      .send({
        phone_number: collectorPhone,
        password: "WrongPassword123!",
      });

    expect(response.statusCode).toBe(401);
    expect(response.body.success).toBe(false);
  });

  // ====================================================
  // TC09 - Valid Admin Login
  // ====================================================
  test("TC09 - Admin should login with valid credentials", async () => {
    const response = await request(app)
      .post("/api/admin-auth/login")
      .send({
        email: adminEmail,
        password: adminPassword,
      });

    expect(response.statusCode).toBe(200);
    expect(response.body.success).toBe(true);
    expect(response.body.token).toBeDefined();
    expect(response.body.admin).toBeDefined();

    admin = response.body.admin;
  });

  // ====================================================
  // TC10 - Find Existing Farmer
  // ====================================================
  test("TC10 - Collector should find an existing farmer", async () => {
    expect(collectorToken).toBeDefined();

    const response = await request(app)
      .get(`/api/collections/farmers/${TEST_FARMER_ID}`)
      .set("Authorization", `Bearer ${collectorToken}`);

    expect(response.statusCode).toBe(200);
    expect(response.body.success).toBe(true);
    expect(response.body.farmer).toBeDefined();
  });

  // ====================================================
  // TC11 - Find Non-existing Farmer
  // ====================================================
  test("TC11 - Collector should receive 404 for a non-existing farmer", async () => {
    expect(collectorToken).toBeDefined();

    const response = await request(app)
      .get("/api/collections/farmers/FARMER-DOES-NOT-EXIST")
      .set("Authorization", `Bearer ${collectorToken}`);

    expect(response.statusCode).toBe(404);
    expect(response.body.success).toBe(false);
  });

  // ====================================================
  // TC12 - Create Collection and Calculate Net Weight
  // ====================================================
  test("TC12 - Collector should create collection and calculate net weight correctly", async () => {
    expect(collectorToken).toBeDefined();

    const response = await request(app)
      .post("/api/collections")
      .set("Authorization", `Bearer ${collectorToken}`)
      .send({
        farmer_id: TEST_FARMER_ID,
        collection_date: new Date().toISOString().slice(0, 10),
        gross_weight: 50,
        bag_count: 3,
        bag_deduction: 1,
        other_deduction: 0,
        rate: 116,
      });

    expect(response.statusCode).toBe(201);
    expect(response.body.success).toBe(true);

    const collection =
      response.body.collection ||
      response.body.data ||
      response.body;

    /*
      Gross weight = 50 kg
      Bag count = 3
      Deduction per bag = 1 kg

      Total bag deduction = 3 kg

      Net weight = 50 - 3
                 = 47 kg

      Estimated value = 47 × 116
                      = 5452
    */

    expect(Number(collection.net_weight)).toBe(47);
    expect(Number(collection.estimated_value)).toBe(5452);
  });

  // ====================================================
  // TC13 - Invalid Gross Weight
  // ====================================================
  test("TC13 - Collection should reject invalid gross weight", async () => {
    expect(collectorToken).toBeDefined();

    const response = await request(app)
      .post("/api/collections")
      .set("Authorization", `Bearer ${collectorToken}`)
      .send({
        farmer_id: TEST_FARMER_ID,
        collection_date: new Date().toISOString().slice(0, 10),
        gross_weight: -10,
        bag_count: 2,
        bag_deduction: 1,
        other_deduction: 0,
        rate: 116,
      });

    expect(response.statusCode).toBe(400);
    expect(response.body.success).toBe(false);
  });

  // ====================================================
  // TC14 - Unauthorized Collection Request
  // ====================================================
  test("TC14 - Collection creation should reject unauthenticated request", async () => {
    const response = await request(app)
      .post("/api/collections")
      .send({
        farmer_id: TEST_FARMER_ID,
        collection_date: new Date().toISOString().slice(0, 10),
        gross_weight: 20,
        bag_count: 2,
        bag_deduction: 1,
        other_deduction: 0,
        rate: 116,
      });

    expect([401, 403]).toContain(response.statusCode);
  });

  // ====================================================
  // TC15 - Invalid API Route
  // ====================================================
  test("TC15 - Invalid API route should return 404", async () => {
    const response = await request(app).get(
      "/api/invalid-test-route"
    );

    expect(response.statusCode).toBe(404);
  });

  // ====================================================
  // Close database connection after tests
  // ====================================================
  afterAll(async () => {
    await pool.end();
  });
});