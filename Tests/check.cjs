const { chromium } = require("playwright"),
  assert = require("node:assert/strict"),
  path = require("path");
(async () => {
  const browser = await chromium.launch({
    executablePath: process.env.CHROME || "/usr/bin/chromium",
    args: ["--no-sandbox"],
  });
  try {
    let p = await browser.newPage({ timezoneId: "Pacific/Auckland" }),
      errors = [];
    p.on("pageerror", (e) => errors.push(e.message));
    p.setDefaultTimeout(2500);
    await p.goto("file://" + path.resolve("App/Timekeeper.html"));
    const click = (name) =>
        p.getByRole("button", { name, exact: true }).first().click(),
      ev = (s) => p.evaluate(s),
      fill = (k, v) => p.fill("#f_" + k, v);
    await click("Clients");
    await click("+ New client");
    await fill("name", "Example Client");
    await fill("rate", "125");
    await click("Save");
    await click("Timer");
    await click("+ Add time");
    await fill("desc", "Workshop");
    await fill("client", "Example Client");
    await p.check("[name=bill]");
    await fill("start", await ev("day(now()).slice(0,8)+'02T08:00'"));
    await fill("minutes", "480");
    await click("Save");
    await click("+ Add time");
    await fill("desc", "Study");
    await fill("start", await ev("day(now()).slice(0,8)+'03T08:00'"));
    await fill("minutes", "60");
    await click("Save");
    assert.deepEqual(await ev("totals(rows())"), [32400, 28800, 100000, 0]);
    console.log("PASS monthly totals");
    await click("Pin favourite");
    await click("Continue entry");
    await p.reload();
    assert(await ev("!!active()"));
    await click("■ Stop");
    assert(!(await ev("active()")));
    console.log("PASS continue, reload, stop");
    assert.deepEqual(
      await ev("[5,10,15].map(round=>seconds({start:0,end:3180,round})/60)"),
      [55, 50, 60],
    );
    await click("Workshop");
    await click("Delete");
    await click("Undo");
    assert.equal(await ev("db.entries.length"), 3);
    await click("Data");
    let dl = p.waitForEvent("download");
    await click("Export CSV");
    let csv = require("fs").readFileSync(await (await dl).path(), "utf8");
    await p.evaluate((s) => preview(s), csv);
    assert.match(await p.innerText("dialog"), /3 possible duplicates/);
    await click("Cancel");
    dl = p.waitForEvent("download");
    await click("Back up JSON");
    let b = await (await dl).path();
    await p.setInputFiles("input[type=file]", {
      name: "backup.json",
      mimeType: "application/json",
      buffer: require("fs").readFileSync(b),
    });
    await click("Replace");
    assert.equal(await ev("db.entries.length"), 3);
    console.log("PASS rounding, undo, CSV duplicates, backup restore");
    await click("Timesheet");
    await p.setViewportSize({ width: 375, height: 812 });
    for (let k of ["Timesheet", "Clients", "Data", "Timer"]) {
      await click(k);
      assert(await ev("document.documentElement.scrollWidth<=375"), k);
    }
    await ev("draft='Admin';start()");
    await p.waitForTimeout(1100);
    assert(await ev("seconds(active())>=1"));
    await ev("stop()");
    await ev(
      "preview('Description,Client,Project,Task,Start date,Start time,End date,End time,Billable\\nReview,Sample,Plan,Read,2026-12-01,23:45:00,2026-12-02,00:15:00,Yes')",
    );
    await click("Import");
    await ev("period='Custom';from=to='2026-12-02';query='Review'");
    assert.deepEqual(await ev("totals(rows())"), [900, 900, 0, 1]);
    assert(
      await ev(
        "(()=>{try{validate({...db,entries:[{}]});return false}catch{return true}})()",
      ),
    );
    console.log("PASS live timer, import, midnight, unrated time, bad backup");
    await p.screenshot({ path: "/tmp/mobile.png" });
    assert.deepEqual(errors, []);
    assert.equal(
      await ev("period='Today';let [a,b]=range(stamp('2026-09-27T12:00'));b-a"),
      82800,
    );
    assert.equal(
      await ev("range(stamp('2026-04-05T12:00')).reduce((x,y)=>y-x)"),
      90000,
    );
    console.log("PASS phone width and NZ daylight saving");
  } finally {
    await browser.close();
  }
})().catch((e) => {
  console.error(e);
  process.exitCode = 1;
});
