# Architecture Decision Records for smith-axiom-identifier

An Architecture Decision Record (ADR) states one decision that shapes the
`smith-axiom-identifier` skill, with its context, options and consequences.

## Conventions

- One decision per file.
- The file name, without `.md`, is the record's id:
  `YYYY-MM-DD-«one to four lowercase ASCII words or digits joined by hyphens»`,
  matching `^\d{4}-\d{2}-\d{2}-[a-z0-9]+(-[a-z0-9]+)*$`. The date is the
  decision's date. An id is never renamed or reused.
- The sorted listing of this folder is the index.
- YAML front matter: `status` (`proposed` until the owner rules on the
  decision, then `accepted`; `superseded` once replaced; a merge alone
  does not change it), `date`, `authors` (each as git writes an author,
  `«name» <«email»>`, matching the user ID of the signing GPG key),
  `assisted-by` (each agent in the attribution hook's form
  `«agent»:«model id»`), `reviewers`, `supersedes`, `superseded-by`.
- The body follows the minimal template of MADR (Markdown Architectural
  Decision Records, https://adr.github.io/madr/): a heading
  `# «id» — «title»`, a one-sentence Y-statement
  (https://socadk.github.io/design-practice-repository/artifact-templates/DPR-ArchitecturalDecisionRecordYForm.html),
  worded without a first-person pronoun, then Context,
  Decision drivers, Considered options, Decision outcome and Consequences,
  one short paragraph each.
- Links run one way: a record cites only records dated on or before its
  own, by a relative link such as
  `[2026-12-03-anchor-form](2026-12-03-anchor-form.md)`. Evidence outside
  this folder is cited by a commit-pinned link; external sources by URL.
