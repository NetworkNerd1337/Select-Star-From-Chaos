# Maintaining This Wiki

How this wiki is built, and how to change it.

## Source of truth

The pages live in the repository under `docs/wiki/`. They
are the source of truth. A workflow
(`.github/workflows/wiki.yml`) publishes them to the GitHub
wiki on every push to `main` that touches `docs/wiki/**`,
and on manual dispatch.

That means **edits made in the wiki editor are overwritten**
on the next push. To change a page, edit the file in
`docs/wiki/` and open a pull request.

## First run

The wiki's git repository does not exist until the first
page is created in the Wiki tab on GitHub. If the publish
workflow fails at the clone step, create any first page in
the Wiki tab and re-run the workflow.

## Page conventions

- File names match page titles with dashes:
  `Lab-04-Data-Quality-Chaos.md` is the page "Lab 04 —
  Data Quality Chaos".
- Every page ends with a **Next** line, forming one chain:
  Home → The Reference Database → Lab 00 → … → Lab 06 →
  Capstone → Roadmap → Maintaining This Wiki → Home.
  Reading Order and Contents sit outside the chain; the
  Glossary and Troubleshooting link onward to Contributing.
- Internal links use the page name, not the file name:
  `[Lab 04](Lab-04-Data-Quality-Chaos)`.
- Mermaid diagrams use the terminal palette: charcoal
  `#1A1A1A`, terminal green `#4ADE80` / `#22C55E`, bronze
  `#C9A86A`, blue `#38BDF8`. The classDefs are declared in
  each diagram that uses them.
- The `_Sidebar` lists the labs and the reference pages;
  the `_Footer` carries the series links.

## Checking links

Before pushing a wiki change, verify the internal links:

```bash
python3 - <<'PY'
import re, pathlib
pages = {p.stem for p in pathlib.Path('docs/wiki').glob('*.md')}
missing = []
for p in sorted(pathlib.Path('docs/wiki').glob('*.md')):
    for target in re.findall(r'\]\(([^)#]+)(?:#[^)]*)?\)', p.read_text()):
        if target.startswith(('http', 'mailto:')) or target.endswith(('.md', '.yml', '.sql', '.sh')):
            continue
        if target not in pages:
            missing.append((p.name, target))
print('missing:', missing or 'none')
PY
```

The CI does not run this check; run it by hand before
pushing.

**Next:** [Home](Home)
