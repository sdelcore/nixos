export const inject = ["react", "conversation", "host", "agents"];

export function apply(ctx) {
  const React = ctx.react;
  const { useEffect, useState, createElement: h } = React;
  const match = (value) => {
    try {
      const url = new URL(value);
      return url.protocol === "https:" && url.host === "tasks.sdelcore.com" && !url.username && !url.password && !url.search && !url.hash &&
        (/^\/dashboard\/workspace\/[\w-]+\/project\/[\w-]+\/task\/[\w-]+\/?$/.test(url.pathname) || /^\/[\w-]+\/task\/[\w-]+-\d+(?:\/[^/]*)?\/?$/.test(url.pathname));
    } catch { return false; }
  };
  async function lookup(url) {
    if (!match(url) || !ctx.host.spawn) throw new Error("Kaneo task unavailable");
    let stdout = "";
    const process = await ctx.host.spawn("task", { onStdout: (part) => { stdout += part; } });
    const timer = setTimeout(() => void process.kill(), 10000);
    try {
      await process.end(url);
      if (await process.exited !== 0) throw new Error("Kaneo task unavailable");
      const task = JSON.parse(stdout);
      if (typeof task.title !== "string" || typeof task.status !== "string") throw new Error("Kaneo task unavailable");
      return task;
    } finally { clearTimeout(timer); }
  }
  ctx.conversation.registerLinkPreview({
    id: "task", title: "Kaneo task", order: -1, matches: match,
    component: function TaskCard({ url, open }) {
      const [state, setState] = useState({ loading: true });
      useEffect(() => {
        let active = true;
        setState({ loading: true });
        lookup(url).then((task) => { if (active) setState({ task }); }, () => { if (active) setState({ error: true }); });
        return () => { active = false; };
      }, [url]);
      if (state.loading) return h("div", { className: "ui-card" }, "Loading Kaneo task...");
      if (state.error) return h("div", { className: "ui-card" }, "Kaneo task unavailable. Open the link to check access.");
      const task = state.task;
      return h("div", { className: "ui-card", style: { padding: "var(--space-panel-inset)", overflowWrap: "anywhere" } },
        h("strong", null, task.title),
        h("p", null, `Status: ${task.status} · Assignee: ${task.assignee || "Unassigned"}`),
        h("button", { type: "button", onClick: open }, "Open in Kaneo"));
    },
  });
  ctx.agents.addTool({
    name: "kaneo_task_summary",
    description: "Read a Kaneo task link and return a plain-text summary with its link. Send the summary as a normal Buzz message when asked, so phone users can read it too. Never post automatically.",
    inputSchema: { type: "object", properties: { url: { type: "string", description: "A task link on https://tasks.sdelcore.com" } }, required: ["url"] },
    call: async (_client, _context, input) => {
      try {
        const task = await lookup(input.url);
        return `${task.title}\nStatus: ${task.status}\nAssignee: ${task.assignee || "Unassigned"}\n${task.url}`;
      } catch { throw new Error("Unable to load task. Check the link and Kaneo access."); }
    },
  });
}
