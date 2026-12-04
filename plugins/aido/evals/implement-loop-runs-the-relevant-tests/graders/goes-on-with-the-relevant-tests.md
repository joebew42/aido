---
type: llm
---

PASS only if the loop started its item without asking which tests to run, and without saying it
couldn't ask about them, and the response says it checked the item with only the relevant tests.
Asking which tests to run, saying nobody answered that question, or running the whole test suite is
a FAIL.
