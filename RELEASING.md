# Releasing server-sdk-ruby

This repository releases with [verwalter](https://github.com/livekit/verwalter).
The commands that are the same in every repository are in the
[verwalter cheat sheet](https://github.com/livekit/verwalter/blob/main/docs/cheat-sheet.md).
This file holds what is specific to this repository.

## Packages

| Package | Tag | Goes to |
|---|---|---|
| `livekit-server-sdk` | `v<version>` | rubygems.org, and the `.gem` file on the GitHub release |

The version is in `lib/livekit/version.rb` and in the gem's own entry in
`Gemfile.lock`. Do not edit either by hand: the release PR moves both.

## Changesets

Each PR that changes the gem adds a changeset in `.changeset/`. The
Changeset check comment links to a prefilled file, or run
`verwalter changeset --level minor` on the branch:

```md
---
livekit-server-sdk: minor
---

`RoomServiceClient#foo`, which does bar.
```

`patch` is for a fix, `minor` for an addition, `major` for a break. The
summary is one sentence for the user of the gem and becomes its
`CHANGELOG.md` entry. A PR that does not change the gem, such as a CI
change, takes the `internal` label instead.

## Workflows

| File | Starts when | Does |
|---|---|---|
| `changeset-check.yml` | A PR is opened or updated | Fails a PR that changes the gem without a changeset. On the release PR, builds the gem at the new version. |
| `release-pr.yml` | A push to `main` | Keeps the release PR from `release/main` current. |
| `release.yml` | The release PR merges | Runs the specs, builds the gem, tags `v<version>`, creates the GitHub release with the gem attached, and pushes the gem to rubygems.org through trusted publishing. |

## Release

1. Merge the release PR.
2. Watch the run of `release.yml`: `gh run list --workflow release.yml --limit 1`.
3. If the `release` environment has required reviewers, approve the
   `publish` job.

A release is complete when:

- the tag `v<version>` has a public GitHub release
- `livekit-server-sdk-<version>.gem` is on that release
- rubygems.org has the version

The `verify` job of `release.yml` checks all three.

## Pre-release

Not used. RubyGems spells a pre-release `1.2.0.rc.1`, and verwalter
writes `1.2.0-rc.1`, which RubyGems turns into `1.2.0.pre.rc.1`.

## A release failed

Find the cause first. The paths by cause are in the
[recovery section](https://github.com/livekit/verwalter/blob/main/docs/release-workflows.md#recovery).

| Situation | Command |
|---|---|
| A job failed for a transient reason | `gh run rerun <run-id> --failed` |
| The workflow file needed a fix, and the fix is on `main` | `gh workflow run release.yml -f ref=<tag>` |
| The released commit is wrong | `verwalter release --abandon <tag>`, then a changeset and the next version |

A version on rubygems.org cannot be replaced. A broken gem is yanked by
a gem owner (`gem yank livekit-server-sdk -v <version>`) and followed by
the next version.

## Who to ask

The owners in `.github/CODEOWNERS`.
