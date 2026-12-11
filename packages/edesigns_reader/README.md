# edesigns_reader

Readers for Brother `.pec` and `.pes` embroidery design files. This is the
core library the eDesigns app will build on — the file scanner, the three
library views, the single-file preview, and the PEC→PES converter all sit
on top of `readEmbroideryDesign()`.

## What's here

- `lib/src/models.dart` — `EmbroideryDesign`, `Stitch`, `ThreadColor`,
  `EmbeddedThumbnail`. Format-independent; this is what the rest of the
  app should work with.
- `lib/src/pec_reader.dart` — decodes a standalone `.pec` file, or the
  PEC block embedded inside a `.pes` file.
- `lib/src/pes_reader.dart` — reads a `.pes` file's header just enough to
  find its embedded PEC block, then hands off to `PecReader`. Every PES
  version uses the same 8-byte magic + 4-byte pointer structure, so this
  works across versions without needing to parse each version's
  metadata layout.
- `lib/src/format_sniffer.dart` — `readEmbroideryDesign(bytes)`, the one
  function the rest of the app should call. Detects PEC vs PES by
  content, not by file extension.
- `lib/src/thread_palette.dart` — the 64-entry Brother PEC thread
  palette (name + hex per palette index).

## How this was validated

I don't have a Dart SDK available in the environment I built this in, so
I validated the *decoding logic* in Python first — porting it
byte-for-byte to Dart afterward — and cross-checked every one of your 14
real files against `pyembroidery`, an established third-party embroidery
library, before writing the Dart version:

- All 9 `.pec` files (ANGEL001, Barny001, Betty001, BIRD001, BIRDS001,
  KITTY001, LACES001, XMAS001, ZGZAG001)
- All 5 `.pes` files (LittleElephantApplique3_5x7, BC_AdorableOwlsApplique3_4x4,
  BC_BakingSentiments6_4x4, BC_BeachSentiments11_5x7, InMyKitchenSentiments7_5x7)
  — covering both PES header versions your libraries actually contain
  (`#PES0001` and `#PES0040`).

Stitch counts, trim counts, and decoded design size matched exactly for
all 14 files. `test/reader_test.dart` encodes those same expected values
as the test oracle, and your 14 real files are copied into
`test/fixtures/` so the test suite runs against your actual data, not
synthetic samples.

**What I haven't been able to do:** actually run `dart test` myself —
this sandbox can't reach dart.dev/pub.dev to install the SDK. The logic
is validated, but please run the suite once on your machine before
building on top of it:

```bash
dart pub get
dart test
```

If anything fails, it's most likely a transcription slip going from the
Python prototype to Dart (an off-by-one, an endianness slip) rather than
a wrong algorithm — the algorithm itself is proven against your files.
Paste me the failure and I'll fix it fast.

## Known limitations / open questions

- **Two header bytes (offset 40–41 in the PEC block) are unidentified.**
  They're `FF 00` in some files and `00 00` in others; decoding doesn't
  depend on them, so they're currently ignored. Not a blocker.
- **Color-change count vs. thread count:** for one file (ANGEL001) the
  raw color-change marker count is 13 but the palette lists 14 threads
  — that's expected (the first thread doesn't need a "change to
  this color" marker), not a bug.
- **PES metadata (design name, author, embedded preview image) is not
  read yet.** The reader jumps straight to the PEC block. Worth adding
  later if you want to show the *original* design name from inside the
  file rather than just the file name — I noticed some of your PES
  labels are truncated to 8 characters inside the PEC block (e.g.
  `Littl` for "LittleElephantApplique3_5x7"), so the real name likely
  lives in the PES metadata section instead.
- **Trim representation:** a stitch byte that's flagged as a "trim"
  is recorded as one point (not split into a zero-length trim marker
  plus a separate jump, the way some other libraries do it). This is
  documented in `pec_reader.dart` and doesn't affect stitch/trim counts
  or design size — just something to know if you ever compare raw
  stitch-by-stitch output against another tool.

## Next up

Once you confirm `dart test` passes locally: the stitch-based preview
renderer (draws the design in thread colors using the decoded stitch
list), then the PES writer for the PEC→PES converter.
