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
  https://mooncakes.io/docs/qqq66668/groklite@0.2.12.
- The application form's contact number is the applicant's contact channel; it
  is intentionally not stored in the public repository.

Check with:

```sh
git log --format='%an <%ae>' | sort -u
curl -s https://api.github.com/repos/qqq66668/groklite | grep '"login"'
```

Both commands point at `qqq66668`; the application form points at 黄惠欣. There
is no second contributor identity in the history. One GitHub web-merge commit
(`fc2d3b3`, PR #2) carries the merge tool's author metadata with an older personal
address in the commit object; that address appears in commit metadata only, not in
any tracked file, and the history is left unrewritten because rewriting it would
re-point published tags.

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

The commit page returns HTTP 200.

### Tier 1 — commit author metadata (verified)

This binds the public name 黄惠欣 to the `qqq66668` account through GitHub's own
commit-author metadata. A third party can fetch it without asking the applicant,
which is why it is recorded separately from the ownership statement above.

What it proves: in a public repository owned by `qqq66668`, one commit records
`黄惠欣 <qqq66668@users.noreply.github.com>` as its author, and the API resolves
`author_login` to `qqq66668`.

What it does not prove: that any platform checked the legal person behind the
account. `name` is still `null` for the account.

### Tier 2 — platform verification (not provided)

This tier is empty. It is recorded as empty rather than implied by Tier 1.

- GitHub account public email: `null`. Checked 2026-12-17 and rechecked
  2026-12-25 with
  `gh api users/qqq66668 --jq '{login:.login,name:.name,email:.email}'`, which
  returns `{"email":null,"login":"qqq66668","name":null}`. With no public address
  there is nothing to compare against the registration address, so the "same
  email" route is not satisfied.
- Event account-binding form: no screenshot and no submission id were available
  when this file was written. The form receipt, the event-group join record and
  this binding record are applicant-side evidence; none is reproduced here, and
  none was fabricated.
- Consequence: the applicant-to-account link rests on Tier 1 plus the ownership
  statement. A reviewer who needs platform-level proof must ask the event
  organiser for the binding record, or ask the applicant to publish an email
  address that matches the registration one.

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
