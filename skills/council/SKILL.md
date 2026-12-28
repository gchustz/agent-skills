---
name: council
description: >
  TRIGGER on "council", "counsel", "panel of", "judges", "have them vote", "until they all
  agree", "9/10 from each". Ask models from different providers to review the same
  work independently.
---

# council

The user's choice of reviewers, threshold and criteria takes precedence.

Choose one model per provider. Count the company that made the model, even when
one service hosts several models. Only use providers authorized to see the work.

1. Ask models from two to four providers, each in a fresh session. If a provider is
   unavailable, continue with the others. If fewer than two remain, say so and leave
   the decision open.
2. Give each the goal in the user's words, the rubrics that fit and the work to review.
3. They advise, vote or score. A vote requires unanimous agreement. For a score to
   pass, every reviewer must give at least 9/10.
4. Fix real issues. Make other changes if they genuinely help the product. Rebut nitpicks that
   add little value. Ask again until it passes.
5. Keep working on whatever isn't being judged. After three rounds without a gain, tell the user
   what they disagree on.
6. Report each model and provider, its verdict, its biggest objection and who was missing.

## Examples

- "Have a council score this design." Ask GPT (OpenAI), Claude Opus (Anthropic) and
  Gemini Pro (Google). Scores of 10, 9 and 8 fall short because each reviewer must give at
  least 9. Address the objection behind the 8 and ask again.
- "Have two judges vote on this checkout flow." Ask GPT and Gemini Pro to try the same
  purchase and refund in a test store. One yes and one no leaves the vote unresolved.
- Claude Sonnet and Claude Opus both come from Anthropic. Even in separate sessions, they
  count as one provider.

## Rubrics

Give a 9 when all feedback has been reasonably addressed, by a fix or a rebuttal, and no major
or blocking issue is left. Nitpicks and unlikely edge cases are never major.

For UI/UX, games and hardware, pick comparable existing products before the first round. Every
member judges against the same ones.

- **UI/UX.** Do real tasks on every screen. The next step is obvious, common tasks take few
  clicks, it responds at once and it looks finished.
- **Game.** Play it. The hook is strong, it stays fun, the physics and controls convince, the
  frame rate holds and it looks good.
- **Software.** Use it. It does the whole job, it is fast, it never loses data and it beats the
  alternatives.
- **Hardware.** It can be built from the drawings and parts list within budget. The mechanics,
  electronics and firmware are checked. It is easy to maintain and looks like a product.
- **Design.** It meets the user's goals and decisions. The assumptions hold, the parts fit
  together, nothing simpler would do and it is worth building.
- **Implementation.** Compare it with the design. Everything promised is there and works. It is
  safe, fast and readable. For a diff, review the code directly.
- **Validation.** It tests real cases, not stand-ins. The assumptions are reasonable, the
  comparisons are fair, the results can be reproduced and a known failure gets caught.
