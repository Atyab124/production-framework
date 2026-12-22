---
name: dispatching-parallel-agents
description: Use when facing 2+ independent tasks that can be worked on without shared state or sequential dependencies
---

# Dispatching Parallel Agents

## Overview

You delegate tasks to specialized agents with isolated context. By precisely crafting their instructions and context, you ensure they stay focused and succeed at their task. They should never inherit your session's context or history — you construct exactly what they need. This also preserves your own context for coordination work.

When you have multiple unrelated failures (different test files, different subsystems, different bugs), investigating them sequentially wastes time. Each investigation is independent and can happen in parallel.

**Core principle:** Dispatch one agent per independent problem domain. Let them work concurrently.

## When to Use

```dot
digraph when_to_use {
    "Multiple failures?" [shape=diamond];
    "Are they independent?" [shape=diamond];
    "Single agent investigates all" [shape=box];
    "One agent per problem domain" [shape=box];
    "Can they work in parallel?" [shape=diamond];
    "Sequential agents" [shape=box];
    "Parallel dispatch" [shape=box];

    "Multiple failures?" -> "Are they independent?" [label="yes"];
    "Are they independent?" -> "Single agent investigates all" [label="no - related"];
    "Are they independent?" -> "Can they work in parallel?" [label="yes"];
    "Can they work in parallel?" -> "Parallel dispatch" [label="yes"];
    "Can they work in parallel?" -> "Sequential agents" [label="no - shared state"];
}
```

**Use when:**
- 3+ test files failing with different root causes
- Multiple subsystems broken independently
- Each problem can be understood without context from others
- No shared state between investigations

**Don't use when:**
- Failures are related (fix one might fix others)
- Need to understand full system state
- Agents would interfere with each other

## The Pattern

### 1. Identify Independent Domains

Group failures by what's broken:
- File A tests: Tool approval flow
- File B tests: Batch completion behavior
- File C tests: Abort functionality

Each domain is independent - fixing tool approval doesn't affect abort tests.

### 2. Create Focused Agent Tasks

Each agent gets:
- **Specific scope:** One test file or subsystem
- **Clear goal:** Make these tests pass
- **Constraints:** Don't change other code
- **Expected output:** Summary of what you found and fixed

### 3. Dispatch in Parallel

```typescript
// In Claude Code / AI environment
Task("Fix agent-tool-abort.test.ts failures")
Task("Fix batch-completion-behavior.test.ts failures")
Task("Fix tool-approval-race-conditions.test.ts failures")
// All three run concurrently
```

### 3.5. Foreground vs background

Both modes run agents concurrently if dispatched in one message. The distinction is what your session does while they run:

- **Foreground** — your session blocks waiting for their results. Returns inline; immediately visible in your tool output. Default for parallel dispatches.
- **Background** — your session keeps working. Results arrive as separate notifications you have to pick up and merge into context. Use only when your session has real, productive, independent work to fill the wait.

**Decision table:**

| Situation | Use |
|---|---|
| Next step blocks on all parallel outputs AND no other independent work | foreground |
| Next step blocks on all outputs BUT there is independent work (other reads, doc writes, plan drafting) | background |

**Why background is not the default:**

- Same wall-clock time when next step blocks on all outputs anyway.
- Foreground returns inline; background returns as separate notifications that have to be picked up.
- Multiple background agents = multiple silent failure modes harder to notice.
- Cognitive overhead scales with concurrency — every pending background agent is open mental state.

Source: Claude Code Agent tool guidance — "Use background when you have genuinely independent work to do in parallel."

### 4. Review and Integrate

When agents return:
- Read each summary
- Verify fixes don't conflict
- Run full test suite
- Integrate all changes

## Agent Prompt Structure

Good agent prompts are:
1. **Focused** - One clear problem domain
2. **Self-contained** - All context needed to understand the problem
3. **Specific about output** - What should the agent return?

```markdown
Fix the 3 failing tests in src/agents/agent-tool-abort.test.ts:

1. "should abort tool with partial output capture" - expects 'interrupted at' in message
2. "should handle mixed completed and aborted tools" - fast tool aborted instead of completed
3. "should properly track pendingToolCount" - expects 3 results but gets 0

These are timing/race condition issues. Your task:

1. Read the test file and understand what each test verifies
2. Identify root cause - timing issues or actual bugs?
3. Fix by:
   - Replacing arbitrary timeouts with event-based waiting
   - Fixing bugs in abort implementation if found
   - Adjusting test expectations if testing changed behavior

Do NOT just increase timeouts - find the real issue.

Return: Summary of what you found and what you fixed.
```

## The canonical mutation trio: pick → parallel-isolated → sequential-merge (v2.7.0, FP-8)

When N agents must EDIT one shared codebase (fix campaigns, closure sweeps, refactor waves), the race-free shape is a 3-stage loop:

1. **Pick** — select a batch of N work items; bucket by file-scope disjointness (only parallelize items whose write-sets don't overlap — §17 N7's "file-disjoint AND complete-coverage" axis: also confirm the UNION of write-sets covers the full critical path).
2. **Parallel-mutate, isolated** — dispatch N Builders each with `isolation: worktree`, **branched off CURRENT HEAD at dispatch time, not session-start / workflow-launch base** (FP-12 + FP-18: stale-base worktrees cost 14 unmergeable dispatches + 4 spurious PAUSEs in one cycle). Give every agent a standing baseSha precondition: "first `git rev-parse --short HEAD`; if ≠ <expected>, STOP → BLOCKED." When HEAD has advanced mid-session, pre-create the worktrees yourself (`git worktree add <path> HEAD`) and pass absolute paths.
3. **Sequential merge** — ONE agent (or the CTO) merges branches back and updates any coordination/tracker doc. **Never let parallel agents edit the coordination doc** — workers race; the merge step serializes.

Include a **batch manifest** in every parallel dispatch prompt: the sibling-task list + their declared write-sets, so an agent classifies foreign uncommitted edits as "sibling's declared work," not an anomaly to escalate or clean up (NOTE-23d).

Each outer-loop iteration pulls latest HEAD before picking the next batch, so batch N+1 sees batch N's merges.

## Common Mistakes

**❌ Too broad:** "Fix all the tests" - agent gets lost
**✅ Specific:** "Fix agent-tool-abort.test.ts" - focused scope

**❌ No context:** "Fix the race condition" - agent doesn't know where
**✅ Context:** Paste the error messages and test names

**❌ No constraints:** Agent might refactor everything
**✅ Constraints:** "Do NOT change production code" or "Fix tests only"

**❌ Vague output:** "Fix it" - you don't know what changed
**✅ Specific:** "Return summary of root cause and changes"

## When NOT to Use

**Related failures:** Fixing one might fix others - investigate together first
**Need full context:** Understanding requires seeing entire system
**Exploratory debugging:** You don't know what's broken yet
**Shared state:** Agents would interfere (editing same files, using same resources)

## Real Example from Session

**Scenario:** 6 test failures across 3 files after major refactoring

**Failures:**
- agent-tool-abort.test.ts: 3 failures (timing issues)
- batch-completion-behavior.test.ts: 2 failures (tools not executing)
- tool-approval-race-conditions.test.ts: 1 failure (execution count = 0)

**Decision:** Independent domains - abort logic separate from batch completion separate from race conditions

**Dispatch:**
```
Agent 1 → Fix agent-tool-abort.test.ts
Agent 2 → Fix batch-completion-behavior.test.ts
Agent 3 → Fix tool-approval-race-conditions.test.ts
```

**Results:**
- Agent 1: Replaced timeouts with event-based waiting
- Agent 2: Fixed event structure bug (threadId in wrong place)
- Agent 3: Added wait for async tool execution to complete

**Integration:** All fixes independent, no conflicts, full suite green

**Time saved:** 3 problems solved in parallel vs sequentially

## Key Benefits

1. **Parallelization** - Multiple investigations happen simultaneously
2. **Focus** - Each agent has narrow scope, less context to track
3. **Independence** - Agents don't interfere with each other
4. **Speed** - 3 problems solved in time of 1

## Verification

After agents return:
1. **Review each summary** - Understand what changed
2. **Check for conflicts** - Did agents edit same code?
3. **Run full suite** - Verify all fixes work together
4. **Spot check** - Agents can make systematic errors

## Real-World Impact

From debugging session (2025-10-03):
- 6 failures across 3 files
- 3 agents dispatched in parallel
- All investigations completed concurrently
- All fixes integrated successfully
- Zero conflicts between agent changes
