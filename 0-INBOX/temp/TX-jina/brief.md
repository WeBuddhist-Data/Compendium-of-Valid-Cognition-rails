# Task: map each root passage to where the commentary starts explaining it

Root: Dignaga's Pramanasamuccaya (verses), Tibetan.
Commentary: Jinendrabuddhi's sub-commentary (Tibetan). It explains the root verses AND Dignaga's auto-commentary, in order. It does not copy verses whole: it quotes a few opening words of a pada or of an auto-commentary sentence, followed by ཞེས་པ་ / ཅེས་པ་ (often "... ཞེས་པ་ལ་སོགས་པ"). The commentary's translators were not the root's translators, so quoted wording can differ from the root text (synonyms, word order). Judge by meaning, not only by string match.

The result will be used to insert each root passage (as an Obsidian transclusion) directly ABOVE the point in the commentary where the discussion of that passage begins. The user asked for this to be done very carefully, according to the actual words and meaning of the commentary.

## Inputs (your chapter N is named in your prompt)
Folder: C:\Users\LENOVO\Obside\Compendium-of-Valid-Cognition-rails\0-INBOX\temp\TX-jina\
- com-chN.txt : the commentary of the chapter. One paragraph per row: "L<source line number><TAB><text>". Read ALL of it, in pages (use Read with offset/limit, about 40 rows a page; if a page is refused as too large, use fewer rows).
- root-chN.txt : the root lines of the chapter: "key<TAB>line index within that root paragraph<TAB>text". The key is the root block ID (e.g. 2-5); a key ending in + is a root paragraph without an ID.

Read only these two files and this brief. Do not open other commentaries, do not use outside knowledge of the text in place of what these files say. Do not edit anything except your own output file.

## Output
Write units-chN.tsv in the same folder. One row per unit, tab-separated, in ROOT ORDER:

key <TAB> first line index <TAB> last line index <TAB> commentary line (e.g. L945) <TAB> anchor <TAB> confidence (H, M or L) <TAB> short note (may be empty)

- A unit is a run of consecutive lines of ONE root paragraph whose explanation starts at one place.
- Every line of root-chN.txt must be covered exactly once, in order.
- anchor = the first 20 to 45 characters, copied EXACTLY, of the sentence in that commentary line where the discussion of these root lines begins. The anchor must start at the beginning of the row's text or immediately after a shad (།) plus spaces. Never start an anchor in the middle of a clause.
- "Where the discussion begins" = the sentence that opens the topic of these root lines: often a set-up question or lead-in ("འོ་ན་ ... ཞེ་ན། གསུངས་པ།") right before the quoted words; take that lead-in sentence, not only the quoting sentence. Do not place the root lines where the commentary only refers back to them or mentions them in passing while explaining something else.
- Keep a whole stanza as one unit unless the commentary clearly explains its lines in separate places (then split by those places). Do not cut into single lines without that reason.
- Positions must never go backwards as you go down the rows (same position for several rows is fine). If the commentary takes lines of one passage in a different order, or takes a later passage before an earlier one, keep root order, put them together at the first of those positions, and say so in the note.
- If you cannot find where a passage is explained, still give the row, with the position of the previous row, confidence L, and note "not found".
- Confidence H = the commentary quotes these words there and you read the context; M = placed by meaning, or the start of the discussion is a judgement call; L = uncertain.

## Final reply
Only: the number of rows, the counts of H / M / L, the rows with L (key, lines, one-line reason), and whether you read every page of the commentary file (say plainly if you did not, and which part was skipped).
