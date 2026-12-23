# E01 — Scope and overlap

**Status:** reproduced in Concord MCP 0.29.1. Two shell identities, not two live model sessions.

| Step | Expected/observed |
| --- | --- |
| Frontend declares src/page.ts | No overlap |
| Backend declares src/page.ts | Same-file warning; both tasks active |
| concord check src/page.ts | Exit code 1 |
| Backend adds src/api.ts to its existing task | Original file remains in expectedFiles |
| Release Backend task and claim src/api.ts with a new task | Same-directory warning (not exact-file conflict) |
| concord check --task api-only src/api.ts | Exit code 0 |
| Separate backend scope into server/api.ts | No overlap |

Run the reproducible script in a disposable environment with Node.js 22.12+ and Concord 0.29.1 on PATH:

```bash
bash experiments/reproduce-overlap.sh
```

The script creates a fresh temporary Git repository and isolated HOME, disables telemetry and global/adapter registration, and retains the experiment output for review. It does not install Concord or modify the upstream repository.
