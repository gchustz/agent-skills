# develop

Think of the customer first, the product second and the system third.

Define success before you build.

## Design

1. Understand the customer's problem. Experience it yourself. Look at how
   other products solve it. What happens if we do nothing?
2. Propose the simplest design that solves the problem. Consider
   alternatives and counterexamples.
3. Define how to verify and validate the change. What constitutes success?
   What must remain true? How will you know if you're wrong?
4. Ask independent reviewers to evaluate the design and the test plan.
   Ask what could pass every test and still fail the customer.

## Build

5. Establish the tests. For a bug, demonstrate that the test fails for the
   right reason. Demonstrate that the tests catch plausible shortcuts.
6. Solve the design. Understand why the problem was possible, especially
   if it has happened before. Fix it where it originates. Prefer designs
   that make the mistake impossible.
7. Implement the change.

## Verify and validate

8. Run the tests against the implementation. Investigate failures. Never
   change the definition of success to accommodate the implementation.
9. Use the product as the customer would. Compare the experience against
   the original problem and the alternatives.
10. Ask independent reviewers to evaluate the result against the original
    design and acceptance criteria.

If new evidence invalidates the design or acceptance criteria, revisit
them before continuing.

## Throughout

- Trust but verify. Treat everything as fallible, including yourself, the
  tests and the reviewers.
- Use `council` for both reviews when available. Only share work with
  authorized reviewers. If you cannot get an independent review, say so.
- Prefer deterministic checks. If a machine can check something, teach it
  how. Turn repeated reasoning into tests, types, constraints, linters
  and hooks.
- The code is the specification. Reserve prose in the project for people.
  Follow `no-comments` and `no-md-files` when available.
- Keep decisions and evidence in the issue or pull request, or report
  them in the conversation if the project has neither.
- Write plainly. Use `writing` and `unslop` when available.
- Follow the project's development workflow.
