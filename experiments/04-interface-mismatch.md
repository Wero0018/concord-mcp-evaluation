# E04 — Integration mismatch without file overlap

**Status:** reproduced with Concord 0.29.1 and an independently written minimal frontend/backend fixture. This is a limitation of using file-overlap detection alone, not a bug in Concord's advertised overlap functionality.

1. Frontend claims frontend/form.mjs, backend claims backend/api.mjs. Concord reports zero overlaps.
2. Frontend sends `{email: value}`; backend checks `body.correo`.
3. The integration assertion fails: actual 400, expected 200.
4. The participants record a shared version-1 contract (required string field `email`, success 200) as decisions on their tasks. Concord preserves the decision.
5. The backend is aligned with the contract and an independent test validates the request and response; the integration and contract tests pass.

```text
Concord reported zero overlaps.
Before: 400 !== 200
PASS: request matches shared contract and API accepts it
```

```bash
bash experiments/reproduce-interface-mismatch.sh
```

The test fixture and contract check are our demonstration, not an existing feature of Concord. The product already provides a place to record decisions; a structured project charter with a shared, versioned, testable interface agreement could make those decisions easier to apply consistently. See [P02](../proposals/02-interface-contracts.md).
