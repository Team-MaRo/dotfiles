// Restores v1's plan approval: the Plan agent calls plan_exit, the user
// approves in the question dock, and the session switches to Build with its
// history and model. Plugins can't reach core's blocking Form.ask, so the
// tool creates the form and polls its state until it's answered.
import { Plugin } from "@opencode/plugin";

const PLAN = "plan";
const BUILD = "build";
const POLL_MS = 300;

const GUIDANCE =
  "When the plan is ready for implementation, call the plan_exit tool to ask the user to approve it and switch to " +
  "Build. If the user asks you to implement changes, call plan_exit instead of telling them to switch agents. " +
  "Do not ask for this approval through the question tool.";

const withGuidance = (instructions) => {
  if (!instructions) return GUIDANCE;
  if (typeof instructions === "string") return `${instructions}\n\n${GUIDANCE}`;
  return { ...instructions, selected: `${instructions.selected}\n\n${GUIDANCE}` };
};

const sleep = (ms, signal) =>
  new Promise((resolve, reject) => {
    const timer = setTimeout(resolve, ms);
    signal.addEventListener("abort", () => {
      clearTimeout(timer);
      reject(signal.reason);
    }, { once: true });
  });

export default Plugin.define({
  id: "plan-exit",
  async setup(ctx) {
    await ctx.agent.transform((editor) => {
      editor.update(PLAN, (agent) => {
        agent.instructions = withGuidance(agent.instructions);
      });
    });

    await ctx.session.hook("context", (event) => {
      if (event.agent !== PLAN && event.tools) delete event.tools.plan_exit;
    });

    const awaitAnswer = async (sessionID, formID, signal) => {
      try {
        for (;;) {
          const { state } = await ctx.session.form.get({ sessionID, formID });
          if (state.status !== "pending") return state;
          await sleep(POLL_MS, signal);
        }
      } catch (error) {
        if (signal.aborted) await ctx.session.form.cancel({ sessionID, formID }).catch(() => {});
        throw error;
      }
    };

    await ctx.tool.transform((editor) => {
      editor.add({
        name: "plan_exit",
        description:
          "Plan mode only. When the plan is complete, ask the user to approve it and switch this session to the " +
          "Build agent to implement it. Declining keeps the session in Plan.",
        input: { type: "object", properties: {}, additionalProperties: false },
        options: { codemode: false },
        execute: async (_input, context) => {
          if (context.agent !== PLAN) throw new Error("plan_exit is only available to the Plan agent.");
          const session = await ctx.session.get({ sessionID: context.sessionID });
          if (session.parentID) throw new Error("plan_exit is only available in a top-level session.");

          const form = await ctx.session.form.create({
            sessionID: context.sessionID,
            title: "Plan approval",
            metadata: { kind: "question", tool: { messageID: context.messageID, id: context.id } },
            fields: [
              {
                key: "approval",
                type: "string",
                title: "Build",
                description: "Approve the plan and switch to Build to implement it?",
                required: true,
                options: [
                  { value: "approve", label: "Approve and switch to Build", description: "Implement the plan in this session." },
                  { value: "decline", label: "Keep planning", description: "Stay in Plan without modifying project files." },
                ],
              },
            ],
          });

          const state = await awaitAnswer(context.sessionID, form.id, context.signal);
          if (state.status === "cancelled") {
            throw new Error(state.message ?? "The user dismissed the plan approval. Wait for their next message.");
          }

          if (state.answer.approval !== "approve") {
            return { content: "The user chose to keep planning. Stay in Plan and do not modify project files." };
          }
          await ctx.session.switchAgent({ sessionID: context.sessionID, agent: BUILD });
          return {
            content:
              "The user approved the plan. This session is now in Build. Implement the agreed plan without asking " +
              "for approval again.",
          };
        },
      });
    });
  },
});
