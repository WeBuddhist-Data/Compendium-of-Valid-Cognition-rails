# Task: check where each root passage is placed in Dignaga's auto-commentary

Root: Dignaga's Pramanasamuccaya, Tibetan (root-K.txt). Commentary: Dignaga's own auto-commentary (rang 'grel). The auto-commentary CONTAINS most root verses itself (as separate verse lines, or woven into prose), often in a slightly different translation, and explains them.

The root passages will be inserted into the commentary as Obsidian transclusions, each directly ABOVE the place where the commentary takes up those words. A program has already proposed the places by matching words. It can be wrong. Your job is to check every proposal against the actual words and meaning, and to place the passages it could not place. The user asked for this to be done very carefully.

## Inputs (your part number K is in your prompt)
Folder: C:\Users\LENOVO\Obside\Compendium-of-Valid-Cognition-rails\0-INBOX\temp\TX-rang\
- review-K.txt : the commentary. One source line per row "L<n><TAB><text>". A marker ⟦key:first-last⟧ stands exactly where root lines first..last of root paragraph key are proposed to be inserted (the marker is not part of the text). Read ALL of it (Read with offset/limit; if a page is refused as too large, use fewer rows).
- root-K.txt : the root paragraphs in order, with their lines and the proposed markers. "(NOT PLACED)" means no proposal.
- toc.txt : the table of contents of this commentary, each entry with the commentary line where it starts.
Read only these files and this brief. Edit nothing except your own output file.

## Rules for a right placement
1. The passage goes where the commentary itself gives those root words. If the commentary gives them as verse lines, above the first of those verse lines; keep a verse of the commentary whole (do not insert inside its four lines unless the lines belong to two different root paragraphs). If woven into prose, above the sentence in which they occur, or above the short lead-in sentence that introduces them (the question, "ཞེ་ན།", "དེ་སྐད་དུ།" and the like).
2. An insertion point must be at the start of a source line or right after a shad (། ༎ ༑; after final ག ཀ ཤ the shad is normally omitted and a space follows). Never inside a clause.
3. Check against toc.txt: a passage about a new topic must come after the sentence that closes the previous topic, and must not sit before the section it belongs to. If the lines of one root paragraph belong to two sections or are explained in two separate places, split them into separate units.
4. Every root line is in exactly one unit, units are consecutive lines of ONE paragraph, and positions never go backwards in root order. If the commentary takes words out of root order, keep root order, put them together at the first of those places and say so in the note.
5. Lines the proposal attached to a unit only because they follow it may really be taken up later: check each line, not only the first line of the unit.

## Output
Write fix-K.tsv in the same folder. Include ONLY the root paragraphs you change (moved, split, merged or newly placed), plus paragraphs you are unsure about. For each such paragraph give ALL of its units (they replace the proposal for that paragraph entirely), one per row, tab-separated:

key <TAB> first line index <TAB> last line index <TAB> commentary line (e.g. L945) <TAB> anchor <TAB> confidence (H, M or L) <TAB> short note (may be empty)

anchor = the first 15 to 45 characters, copied EXACTLY from review-K.txt (without any ⟦⟧ marker), of the text that will follow the inserted passage. It must be at the start of the row's text or immediately after a shad plus spaces.
H = the commentary gives these words there and you read the context; M = placed by meaning or a judgement call; L = uncertain. A root passage the commentary never takes up: give the position of the previous unit, L, note "not found".

## Final reply
Only: how many paragraphs you changed, the L rows (key, lines, one-line reason), anything that looks wrong in toc.txt, and whether you read every row of the review file (say plainly if not).
