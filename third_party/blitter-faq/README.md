# BLiTTER FAQ (third-party, NOT under this repository's MIT licence)

`BLIT_FAQ.TXT` is "The Atari ST(E) BLiTTER in brief — A comprehensive overview" by
**The Paranoid of Paradox** (2012), kept **unmodified** (ASCII, CR LF line ends, 2392 lines).
A summary in this repository's own words is in `docs/16-blitter.md`.

SHA-256 (see `SHA256SUMS`):
`6cfaebcf3be8861008f42ec70cb5eaa11470f191ba0fabe024fb012cc6e037e0`

## Why it is here (exception to rule 5)

The document carries no licence statement. Its appendix "Original Atari BLiTTER sample code"
reproduces Atari's BLiTTER programming manual sample (marked "(c) 1987 Atari Corporation, all
rights reserved"). The repository owner decided, on 2026-12-02, to publish it here anyway as
historical and educational documentation, treating it as public domain. This is a deliberate,
owner-made exception to rule 5 of `CLAUDE.md`, limited to this file; it does not extend to
other documents, ROMs or programs.

Consequences:

- keep the file **byte-identical** (`sha256sum -c SHA256SUMS`); `.gitattributes` marks it
  `-text` so git never rewrites its CR LF line ends;
- credit the author when quoting it;
- remove it if its author or a rights holder asks.
