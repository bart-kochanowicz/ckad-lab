# Progress

Your learning state – how you (and the AI coach) see where you stand.

**It is private: everything here except this README is gitignored. Never commit or push it** (the repository may be
public). Inside a git worktree (e.g. one created by an AI tool), any `./bin/ckad` command symlinks `coach/`, `exams/`
and `history.csv` to the main checkout's `progress/`, so every worktree shares one state and nothing is lost when a
worktree is deleted. Back it up yourself if you want a copy (e.g. a private repository inside `progress/`).

| Path | Written by | Content |
|---|---|---|
| `history.csv` | `ckad check`, `ckad exam check` | `timestamp,id,points,max,mode,seconds` for every attempt |
| `exams/*.md` | `ckad exam check` (+ the `ckad-examiner` skill's analysis) | mock exam reports |
| `coach/MISSION.md` | the `ckad-coach` skill (after interviewing you) | why and when you are taking CKAD |
| `coach/NOTES.md` | `ckad-coach` | your preferences |
| `coach/flashcards.md` | `ckad-quiz` | the spaced-repetition deck |
| `coach/learning-records/` | `ckad-coach`, `ckad-examiner` | non-obvious insights and recurring mistakes |

`ckad progress` summarizes it per exam domain; `ckad list` shows ✅/🟡/⬜ per task.
