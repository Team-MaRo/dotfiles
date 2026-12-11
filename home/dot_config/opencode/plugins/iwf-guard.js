// Blocks host-level php/composer/yarn in IWF projects (.iwf.yml present) —
// those must run inside the container via the `iwf` CLI. Throwing in the
// tool execute.before hook fails the shell call before execution and the
// error message is returned to the model (opencode v2.5.1; the tool is
// `shell`, it was `bash` in v1). ctx.location is where the plugin loaded,
// not the session's project, so the root comes from the session.
import { existsSync } from "node:fs";
import { isAbsolute, join } from "node:path";
import { Plugin } from "@opencode/plugin";

const HOST_BLOCKED = /(^|[;&|]\s*)(php|composer|yarn)\b/;

export default Plugin.define({
  id: "iwf-guard",
  async setup(ctx) {
    const sessionRoot = async (sessionID) => {
      const session = await ctx.session.get({ sessionID }).catch(() => undefined);
      return session?.location?.directory ?? ctx.location.directory;
    };

    await ctx.tool.hook("execute.before", async (event) => {
      if (event.tool !== "shell") return;
      const command = String(event.input?.command ?? "");
      if (!HOST_BLOCKED.test(command)) return;

      const root = await sessionRoot(event.sessionID);
      const workdir = event.input?.workdir;
      const cwd = workdir ? (isAbsolute(workdir) ? workdir : join(root, workdir)) : root;
      if (!existsSync(join(cwd, ".iwf.yml")) && !existsSync(join(root, ".iwf.yml"))) return;

      throw new Error(
        "IWF project (.iwf.yml present): don't run php/composer/yarn on the host. " +
        'Use the iwf CLI instead — `iwf composer ...`, `iwf yarn ...`, ' +
        '`iwf symfony console ...`, or `iwf run "..."` for arbitrary commands.'
      );
    });
  },
});
