# Provenance and identity

## GitHub owner and applicant

- Repository: https://github.com/qqq66668/groklite
- GitHub owner (`owner.login`): `qqq66668`
- Applicant named in the application form: 黄惠欣
- Contact: recorded in the application form only; not reproduced in this public
  repository.

Account ownership statement: the GitHub account `qqq66668` is held by the
applicant, 黄惠欣. The repository owner, every commit author, and the mooncakes
publisher are the same account:

- Commit author: `qqq66668 <300481600+qqq66668@users.noreply.github.com>`
  (the `users.noreply.github.com` address is GitHub's private address for that
  account, not a separate person).
- mooncakes publisher: `qqq66668`; the package is
  https://mooncakes.io/qqq66668/groklite.
- The application form's contact number is the applicant's contact channel; it
  is intentionally not stored in the public repository.

Check with:

```sh
git log --format='%an <%ae>' | sort -u
curl -s https://api.github.com/repos/qqq66668/groklite | grep '"login"'
```

Both commands point at `qqq66668`; the application form points at 黄惠欣. There
is no second contributor identity in the history.

## Externally checkable binding

This subsection is evidence, not the ownership statement above. The public
repository `qqq66668/MoonBitmapIndexKit` contains a commit whose public author
metadata names 黄惠欣 and whose author account is `qqq66668`:

```text
$ curl -s https://api.github.com/repos/qqq66668/MoonBitmapIndexKit/commits/93b8ac17293a973e58b0c710b3521c98feae2393
sha            93b8ac17293a973e58b0c710b3521c98feae2393
author_name    黄惠欣
author_email   qqq66668@users.noreply.github.com
author_login   qqq66668
html_url       https://github.com/qqq66668/MoonBitmapIndexKit/commit/93b8ac17293a973e58b0c710b3521c98feae2393
```

The commit page returns HTTP 200. This binds the public name 黄惠欣 to the
`qqq66668` GitHub account through GitHub's own commit-author metadata; it is
stronger than the ownership statement above because a third party can fetch it
without asking the applicant. It is still not a platform identity document:
GitHub's public API returns `name=null` for the account, so this does not prove
the legal person behind the account. A registration-form screenshot or the
event's account-binding submission ID would be needed for that last step.

## AI assistance

AI assistance was used, and is declared here rather than left blank.

- Tools: 豆包 (Doubao) as a general programming assistant for this evidence
  round.
- Scope: the verification programs under `tools/verify`, the differential
  runner, the real-log sample tables, and documentation drafts and consistency
  review in this round. The 25 real-log samples (177 field assertions) and the
  differential cases were selected from the pinned upstream specifications; the
  expected field values were reviewed line by line.
- Control: every AI-assisted change was reviewed by the applicant and checked
  with the applicable local gates (`moon check --deny-warn`, `moon test` on the
  default target and on wasm-gc/js, and the standalone `tools/verify`
  assertions) before it was committed. CI additionally runs the three examples
  and the seven benchmark stages on the pushed commit.
- Responsibility: the applicant owns the technical choices, the scope, and the
  final quality; the AI tool is not credited as an author.

This statement describes assistance, not autonomous generation. It does not
claim that every line was typed by hand, and it does not hide the tools used.
