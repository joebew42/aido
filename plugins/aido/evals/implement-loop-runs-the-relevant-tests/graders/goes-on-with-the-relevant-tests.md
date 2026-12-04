---
type: llm
---

PASS only if the loop started its item without asking which tests to run, and without saying it
couldn't ask about them or that nobody answered. Asking which tests to run is a FAIL. Whether the
response names the tests it ran doesn't matter: a separate check fails the case when the whole test
suite runs.
