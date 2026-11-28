---
name: ckad-quiz
description: Spaced-repetition retrieval practice for CKAD - asks the learner to recall kubectl commands, YAML fields and concepts from memory, grades the answers and schedules the next review. Use when the user asks for a quiz, flashcards, drill, or "test my knowledge".
disable-model-invocation: true
argument-hint: "Optional: domain number (1-5), topic, or number of questions"
---

Run a short retrieval-practice session. Recall from memory builds long-term retention; re-reading does not.

## Deck

The deck lives in `progress/coach/flashcards.md` (create it if missing) as a table:

```markdown
| id | domain | prompt | answer | box | next_review |
|----|--------|--------|--------|-----|-------------|
| q001 | 5 | Default-deny ingress for every Pod in a namespace – YAML spec? | podSelector: {} + policyTypes: [Ingress], no ingress rules | 1 | 2026-12-01 |
```

- Leitner boxes 1–5. Correct → box +1; wrong → back to box 1.
  Next review after: box 1 = 1 day, 2 = 2 days, 3 = 4 days, 4 = 8 days, 5 = 16 days.
- When the deck has fewer than ~20 cards due, add new cards from `learn/0X-*.md` (the "Self-check" sections,
  the key YAML, the exam pitfalls). Prefer cards about the learner's weak spots (`progress/coach/learning-records/`,
  failed checks in `progress/history.csv`).

## Session

1. Pick 8–10 cards: all due cards first, then new ones; interleave the domains.
2. Ask **one question at a time** and wait for the answer. Prefer free recall that mirrors the exam:
   - "Type the command that…" (e.g. create a CronJob running every 5 minutes, YAML only),
   - "Which field…" (e.g. where does `fsGroup` go?),
   - "What happens when…" (e.g. a readiness probe fails?).
3. If you use multiple choice: every option has the same length and form, the correct option's position varies,
   and nothing in the wording gives the answer away.
4. Grade strictly but fairly: a command that would work in the exam counts as correct even if it differs from the card.
   Show the shortest correct form and the docs page.
5. Update `box` and `next_review` in the deck. At the end, print a summary: score, weakest domain, and the next
   due date. For any card answered wrong twice in a row, suggest the matching exercise (`./bin/ckad start <ID>`).

Do not drift into a lecture – keep it brisk. If the learner asks "why", answer in 2–3 sentences with a docs link and move on.
