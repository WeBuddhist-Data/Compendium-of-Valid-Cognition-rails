# Task: map each root passage to where the commentary starts explaining it

Root: Dignaga's Pramanasamuccaya (verses), Tibetan.
Commentary: the Tibetan commentary "tshad ma kun btus rgyan" (author unidentified). It explains the root verses in order, mostly under its own sa bcad headings. It usually does not copy a verse whole: it quotes a few words followed by ཞེས་པ་ / ཅེས་པ་ / ཞེས་ཏེ / ཞེས་སོགས་, or paraphrases the verse as an argument (ཆོས་ཅན། ... ཕྱིར།). Wording can differ from the root text. Judge by meaning, not only by string match.

The result will be used to insert each root passage (as an Obsidian transclusion) directly ABOVE the point in the commentary where the discussion of that passage begins. The user asked for this to be done very carefully, according to the actual words and meaning of the commentary, and with close attention to the commentary's own sa bcad.

## Inputs (your chapter N is named in your prompt)
Folder: C:\Users\LENOVO\Obside\Compendium-of-Valid-Cognition-rails\0-INBOX\temp\TX-gyan\
- com-chN.txt : the commentary of the chapter. One paragraph per row: "L<source line number><TAB><text>". Read ALL of it, in pages (use Read with offset/limit, about 30-40 rows a page; if a page is refused as too large, use fewer rows).
- toc-chN.txt : the commentary's own sa bcad in this line range: "id title (L<line where that section opens>)". Read it first and use it: a root passage belongs inside the section that explains its topic.
- root-chN.txt : the root lines of the chapter: "key<TAB>line index within that root paragraph<TAB>text". The key is the root block ID (e.g. 2-5); a key ending in + is a root paragraph without an ID.

Read only these three files and this brief. Do not use outside knowledge of the text in place of what these files say. Do not edit anything except your own output file. Never edit anything under 1-SOURCES. There is no python; use the Read/Write tools (perl is available if needed).

## Output
Write units-chN.tsv in the same folder (write it progressively, appending as you go). One row per unit, tab-separated, in ROOT ORDER:

key <TAB> first line index <TAB> last line index <TAB> commentary line (e.g. L945) <TAB> anchor <TAB> confidence (H, M or L) <TAB> short note (may be empty)

- A unit is a run of consecutive lines of ONE root paragraph whose explanation starts at one place.
- Every line of root-chN.txt must be covered exactly once, in order.
- anchor = the first 20 to 45 characters, copied EXACTLY from that commentary line, of the sentence where the discussion of these root lines begins. The anchor must start at the beginning of the row's text or immediately after a shad (།) plus spaces. Never start an anchor in the middle of a clause.
- "Where the discussion begins" = the point that opens the topic of these root lines: the sa bcad heading sentence of that section (e.g. "གཉིས་པ་...ནི།" / "དང་པོ་ནི།") when the section is devoted to these lines, or a set-up question / lead-in right before the quoted words. Take that opening, not merely the later quoting sentence. But if one section covers several passages one after another, place each passage where its own part starts, not all at the heading.
- Do not place root lines where the commentary only refers back to them or mentions them in passing while explaining something else (objections, other scholars' positions).
- Keep a whole stanza as one unit unless the commentary clearly explains its lines in separate places (several sentences apart, each with its own quotation or section); then split by those places. Check the later lines of each stanza: if the commentary quotes line 3 or 4 on its own further down, split there. Do not cut into single lines without that reason.
- Positions must never go backwards as you go down the rows (same position for several rows is fine). If the commentary takes lines of one passage in a different order, or takes a later passage before an earlier one, keep root order, put them together at the first of those positions, and say so in the note.
- If you cannot find where a passage is explained, still give the row, with the position of the previous row, confidence L, and note "not found". If it is a title, homage or colophon that the commentary does not comment on at all, note "not in commentary".
- Confidence H = the commentary quotes these words there and you read the context; M = placed by meaning, or the start of the discussion is a judgement call; L = uncertain.

## Before finishing
Check with perl that every anchor really occurs on its line, at the line start or right after a shad, and that positions never go backwards and every root line is covered once. Fix any failure.

## Final reply
Only: the number of rows, the counts of H / M / L, the rows with L (key, lines, one-line reason), and whether you read every page of the commentary file (say plainly if you did not, and which part was skipped).
