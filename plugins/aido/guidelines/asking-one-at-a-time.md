# Asking One Item at a Time

## One Item at a Time

When a skill says to ask about items one at a time, such as review comments or design findings, the
user reasons about each one instead of picking from a list:

- ask one `AskUserQuestion` per item, in order, and wait for its answer before the next
- the question names the item and shows it in a line or two, so it makes sense alone
- the options are the ones the skill names. Mark one of them recommended, and say why in a few
  words in its description
- the skill decides what each answer does, and when it acts on it
- when `AskUserQuestion` isn't available, ask about the first undecided item only, as text, and stop,
  as "A Question That Can't Be Asked" in `language.md` describes. Don't list the other items or their
  recommendations: they wait for the answer

This is the exception to being interrupted once per stage. Questions that "Asking Questions" in
`language.md` joins stay joined, in one call.

## Design Findings

**Asking about a finding:** when a skill says to ask about findings one at a time, ask about each
one on its own, as "One Item at a Time" describes. A skill that has the user pick from a list keeps
its list:

- the question shows the finding in two lines, as **Showing a finding** in `systemic-refactoring.md`
  describes, with the options the skill names
- the skill names which of its options matches each class, and that option is recommended. A
  low-confidence finding never recommends building or planning it
- a finding classed no action is listed in one line, with no question
