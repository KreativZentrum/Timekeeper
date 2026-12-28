const { chromium } = require("playwright"),
  assert = require("node:assert/strict"),
  path = require("path");
(async () => {
  const b = await chromium.launch({
    executablePath: process.env.CHROME || "/usr/bin/chromium",
    args: ["--no-sandbox"],
  });
  try {
    let file = "",
      writes = 0,
      mutate = false;
    async function device() {
      const p = await b.newPage();
      p.setDefaultTimeout(3000);
      await p.exposeFunction("readShared", () => file);
      await p.exposeFunction("writeShared", (s) => {
        writes++;
        file = s;
      });
      await p.exposeFunction("maybeMutate", () => {
        if (mutate) file += " ";
      });
      await p.addInitScript(() => {
        window.showOpenFilePicker = async () => [
          {
            name: "shared.json",
            getFile: async () => ({ text: window.readShared }),
            requestPermission: async () => "granted",
            createWritable: async () => {
              await window.maybeMutate();
              let temp;
              return {
                write: (s) => {
                  temp = s;
                },
                close: () => window.writeShared(temp),
                abort: async () => {},
              };
            },
          },
        ];
      });
      await p.goto("file://" + path.resolve("App/Timekeeper.html"));
      await p.evaluate(() => go(3));
      return (s) => p.evaluate(s);
    }
    const a = await device(),
      z = await device();
    await a("draft='Trip';start()");
    file = await a("JSON.stringify(sharedCopy(db,uid(),1))");
    for (const run of [a, z]) {
      await run("syncFile(true)");
      await run("$('editor').requestSubmit()");
      assert.equal(await run("active().desc"), "Trip");
    }
    await z("stop();syncFile(false)");
    await a("syncFile(false)");
    assert.equal(await a("!!active()"), false);
    assert.equal(writes, 1);
    console.log("PASS timer handoff");
    await a("save(d=>d.clients.push(newClient('A')));syncFile(false)");
    await z("save(d=>d.clients.push(newClient('B')));syncFile(false)");
    await a("syncFile(false)");
    assert.equal(await a("db.clients.length"), 2);
    let copy = file;
    await a("save(d=>d.entries[0].desc='Local');syncFile(false)");
    let newer = file;
    await z("save(d=>d.entries[0].desc='Remote');syncFile(false)");
    assert.match(await z("fileMessage"), /Conflict/);
    assert.equal(file, newer);
    file = copy;
    await a("syncFile(false)");
    assert.match(await a("fileMessage"), /older/);
    file = newer;
    await z("save(d=>d.entries[0].desc='Local');syncFile(false)");
    await a("start();syncFile(false)");
    await z("start();syncFile(false)");
    assert.match(await z("fileMessage"), /Two timers/);
    await a("stop()");
    mutate = true;
    await a("syncFile(false)");
    assert.match(await a("fileMessage"), /changed/);
    file = "{}";
    await a("syncFile(false)");
    assert.equal(file, "{}");
    assert.equal(await a("statusText()"), "Check sync");
    console.log(
      "PASS independent merge, edit conflict, stale file, competing timers, mid-write change, invalid JSON structure",
    );
  } finally {
    await b.close();
  }
})().catch((e) => {
  console.error(e);
  process.exitCode = 1;
});
