const { chromium } = require("playwright");

(async () => {
  const browser = await chromium.launch({ headless: true });

  try {
    const page = await browser.newPage();

    const baseURL = process.env.BASE_URL || "http://localhost:8000";

    console.log("Opening CinePass:", baseURL);

    const response = await page.goto(baseURL, {
      waitUntil: "networkidle",
      timeout: 30000
    });

    if (!response || !response.ok()) {
      throw new Error("Website failed to load");
    }

    console.log("PASS: Website loaded");

    await page.locator("#movieGrid .card").first().waitFor({
      timeout: 15000
    });

    console.log("PASS: Movie listings loaded");

    await page.locator("[data-book]").first().click();

    await page.locator("[data-show]").first().click();

    await page.locator("[data-seat]:not([disabled])").first().click();

    const seatStatus = await page.locator("#seatStatus").innerText();

    if (!seatStatus.includes("Selected seats:")) {
      throw new Error("Seat selection failed");
    }

    console.log("PASS: Seat selection works");

    console.log("CinePass smoke test passed");

  } catch (error) {
    console.error("CinePass smoke test failed:", error);
    process.exitCode = 1;
  } finally {
    await browser.close();
  }
})();

