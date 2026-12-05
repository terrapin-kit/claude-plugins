const { recentEncounters } = require("../../src/encounters");

test("no encounters for an unknown patient", async () => {
  expect(await recentEncounters(-1)).toEqual([]);
});
