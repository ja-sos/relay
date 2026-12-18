# Specification documents

Read the documents that govern an issue before ruling on what the code should do. The
`## References` table routes each issue to its documents.

The calling skill supplies two things: the **issue set** to read for, and what a stop here ends.

## The table

| Repository | Match | Document |
|---|---|---|
| `owner/product` | `*` | `docs/specs/SRS_*.md` |
| `owner/product` | `customer-acme` | `/srv/specs/acme/Addendum.docx` |

- **Repository** is `owner/repo`.
- **Match** is `*`, for every issue in that repository, or the name of one label or component.
- **Document** is a file, or a folder and a file-name pattern.

## Selecting rows

A row applies where its Repository is the issue's and its Match is `*` or one of the labels or
components `view` prints for that issue. Compare both ignoring case. Select once per issue in the
set, then read each selected document once.

An issue `view` answers not-found for leaves the set, and the user is told in one line. Where the
set is empty - a finding not filed yet, a pull request naming no issue - only the `*` rows for
`verify-checkout`'s repository apply.

Where no row applies, tell the user in one line, naming each issue's repository, labels and
components, and go on as though there were no table.

## Resolving a Document

- One starting with `/` is absolute.
- Any other is relative to the checkout of the row's Repository: `git rev-parse --show-toplevel`
  where that is `verify-checkout`'s repository, and its path in `## Repositories` otherwise. It
  resolves to nothing where a segment of it is `..`, or where `## Repositories` has no row for it.
- One whose last segment holds `*` or `?` is the one file this prints, `<folder>` being the root
  itself where the pattern has no `/`:

  ```
  find "<folder>" -maxdepth 1 -type f -name '<pattern>' | sort -V | tail -1
  ```

## Reading one

Read a `.md` or `.txt` file as it is. Convert any other with
`pandoc -t gfm "<file>" -o "<scratch dir>/<file name>.md"`, outside every checkout, and read the
result.

List the headings first, with `grep -n '^#' "<file>"`, then read the sections that bear on the
question. Read the whole file where it has no headings.

## Stops

Each of these is a stop: a selected row that resolves to nothing, a file that cannot be read, and
a document that needs `pandoc` where `command -v pandoc` finds none. Name the row as the table
writes it. Never rule without the document.

## Citing

Text that leaves the session names a document by its file name, the heading of the section, and
the clause quoted. Never by its path.
