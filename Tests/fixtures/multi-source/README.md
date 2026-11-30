# Multi-source parser fixtures (Phase B2)

The files in this directory are the frozen cross-language contract for the M3U parser and
source registry. `flutter_app/test/playlist_parser_test.dart` (B2-D),
`Tests/live-foundation/main.swift` (B2-S) and `Tests/webos/playlist_parser.test.js`
(B2-J) all read the *same* bytes from this directory, so a value asserted in one
port is a value asserted in all three. Editing a fixture here therefore changes
three hosted suites at once; add a file instead of rewriting one.

Placeholder hosts only (`*.example`). No real stream address, credential, or
authorized-source list belongs in this directory.

## 2026-11-30 — `subtitle-renditions.m3u` (task #106 Round C)

`subtitle-renditions.m3u` is the sixth file here and the only one added since Phase B2 froze the original
five. It exists so the subtitle-tag round can pin one behavior on three ports from identical bytes: an
`#EXT-X-MEDIA` line is recognized and counted, and nothing it carries becomes an address. The file is
deliberately ordinary apart from that — three `#EXTINF` rows, two lines spelling `TYPE=SUBTITLES`, one
`TYPE=AUDIO` line and one line with no `TYPE` at all, plus one row whose address follows its tag line so the
accepted-`#EXTINF` behavior is pinned in the same bytes.

The rendition URIs carry slash-free sentinel path segments (`qsubrendition8`, `qaudio9`, `qnotype7`,
`qsubrendition3`). They are not addresses, they name no station, and their only job is to make an
absence assertion exact: a slash-free token survives JSON escaping (`/` is written `\/` by Foundation), so the
same substring check works against parsed objects, encoded documents and raw fixture text on all three ports
without putting a host or a channel name into a test title.
