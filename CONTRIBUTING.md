# Contributing to SELECT * FROM Chaos

Thanks for wanting to improve the labs. The rules are short,
and they are the same ones that shaped the series.

## The formula

- **Functional, not reading-only.** Every lab must have the
  learner run real commands against a real database and see
  real output. A lab that only explains something does not
  belong here.
- **One reference database.** Every lab uses the same Fern &
  Fable seed. If your change needs new data, add it to the
  seed in `data/` and update the counts in `VERIFICATION.md`,
  the lab READMEs, and `tests/test_sql.py` — all of them.
- **Numbers must be real.** Every "expected output" in a lab
  README is either observed output from a real run, or
  labelled as an example. If you change the seed, re-run the
  labs and re-capture the numbers.
- **Beginner to intermediate.** Explain the jargon the first
  time it appears. Assume no prior SQL. Do not assume a
  computer-science background.

## How to contribute

1. Fork the repository and create a branch.
2. Make your change. Keep it focused — one lab, or one fix.
3. Run the checks:
   ```bash
   bash tools/reset-db.sh
   python3 -m pytest tests/ -v
   bash -n labs/*/*.sh tools/*.sh
   ```
   Every shell script must pass `bash -n`; every YAML file
   must parse; every SQL file must run against real
   PostgreSQL (the CI does this with a `postgres:18.7`
   service container).
4. Update `VERIFICATION.md` if your change alters what was
   verified, and update the wiki pages in `docs/wiki/` if it
   changes what a learner reads.
5. Open a pull request with a short description of what
   changed and what you ran to verify it.

## Style

- SQL keywords in UPPERCASE, identifiers in lowercase.
- Lab READMEs: objective, prerequisites, steps, expected
  output, "Check your work", gotchas. Keep that order.
- No placeholders. Nothing unfinished. No filler text. If something
  is not finished, it does not go in.

## License

Contributions are licensed under the Apache License 2.0, the
same as the repository.
