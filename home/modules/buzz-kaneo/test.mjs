import assert from "node:assert/strict";
import { readFile } from "node:fs/promises";
import { spawnSync } from "node:child_process";

const source = await readFile(new URL("./plugin.js", import.meta.url), "utf8");
const { apply } = await import(`data:text/javascript;base64,${Buffer.from(source).toString("base64")}`);
let preview;
let tool;
const url = "https://tasks.sdelcore.com/workspace/task/PROJECT-123";
apply({
  react: {},
  conversation: { registerLinkPreview(value) { preview = value; } },
  agents: { addTool(value) { tool = value; } },
  host: { async spawn(_id, options) { return {
    async end(input) { assert.equal(input, url); options.onStdout(JSON.stringify({ title: "Task", status: "done", assignee: null, url })); },
    exited: Promise.resolve(0),
    async kill() {},
  }; } },
});
assert.equal(preview.matches(url), true);
assert.equal(preview.matches("https://tasks.sdelcore.com.evil/workspace/task/PROJECT-123"), false);
assert.equal(preview.matches("https://tasks.sdelcore.com/workspace/task/PROJECT-123?token=secret"), false);
assert.equal(await tool.call({}, {}, { url }), `Task\nStatus: done\nAssignee: Unassigned\n${url}`);
await assert.rejects(tool.call({}, {}, { url: "https://evil.invalid/task/PROJECT-123" }));
const python = spawnSync("python3", [new URL("./test_task.py", import.meta.url).pathname], { stdio: "inherit" });
assert.equal(python.status, 0);
console.log("Kaneo plugin tests passed");
