# Transclusion notes — ཚད་མ་ཀུན་བཏུས་རྣམ་བཤད། རྒྱལ་ཚབ་རྗེ།

Placed by matching the commentary's quotations against the root and by reading the unmatched passages. Not checked by a human. Line numbers refer to the commentary in `1-SOURCES/Commentaries/` as of this build.

## How the root was placed

- The root goes in front of the commentary's `རྩ་བ།` marker. Where there is no shad before `རྩ་བ།` (for example `དང་པོ་དངོས་ནི་རྩ་བ།`), it goes after `རྩ་བ།`, so that the commentary is never cut without a shad.
- A whole root paragraph is transcluded from the source file. A paragraph that the commentary quotes in parts is split into `རྩ་བ། ཚད་མ་ཀུན་བཏུས་ཚིགས་རྐང་ཕྱེས་པ།.md`, including half lines where the two halves are quoted separately.
- Where the commentary quotes the end of a root line separately, after an objection (`ཞེ་ན། ་ཐ་དད་མིན། །`), only that ending is placed there and the start of the line stays at the earlier quotation.
- Root order is kept throughout.

## Placements to check

| Root | Commentary line | What to check |
|---|---|---|
| 0-1 (title) | 47 | The commentary does not quote the title; placed with the མཚན་བྱང་ under མཚན་གྱི་དོན། |
| 1-38, 1-39 (`རིགས་མི་མཐུན་པར་སྦྱར་ན་ཡང་།…`) | 401 | The commentary quotes a different translation (`རིགས་མི་མཐུན་ལས་གྱུར་པ་ཡི།…`). |
| 1-40 (`དེའི་ཕྱིར་གྲངས་ཅན་ལུགས་དོར་ཏེ།…`) | 413 | The commentary quotes a different translation (`དེའི་ཕྱིར་རེ་རེའི་དངོས་པོ་ལ།…`). |
| 2-56 (`ཞེ་ན་དྲན་འདོད་ཞེ་སྡང་དང་།…`) | 936 | `རྩ་བ།` stands after `དྲན་འདོད་ཞེ་སྡང་དང་།` in the commentary, so the root is placed before that paragraph. |
| two lines beginning `འཇིམ་པའི་ཐ་དད` (chapter 5) | 1968 | No shad before the quotation (`ཧ་ཅང་ཐལ་བ་ནི་རྩ་བ`), so the root is placed before the heading `གཉིས་པ་ཧ་ཅང་ཐལ་བ།` |
| 6-30 closing verses (`འཇམ་པའི་མགོན་པོའི་བཀས་བསྐུལ།…`) | 2290 | The commentary does not quote them; placed after the translators' colophon because they speak of the translation. |

## Things noticed in the sources (not changed)

- The root file has three paragraphs without a block ID (མཚན་བྱང་, the colophon of chapter 6, and མཛད་བྱང་). They are in the copy file instead.
- Commentary line 653 reads `རྩ་བརྟགས་ཀྱི་`, apparently for `རྩ་བ། རྟགས་ཀྱི་`.
- Commentary line 1968 ends `ནི་རྩ་བ` without a shad.
