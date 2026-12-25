# Task: find the sa bcad (the author's OWN divisions) in a Tibetan annotation commentary

Vault: C:/Users/LENOVO/Obside/Compendium-of-Valid-Cognition-rails (paths below are relative to it). No Python; you only need the Read and Write tools.
Never edit anything under 1-SOURCES.
Text: an interlinear-style commentary (mchan 'grel, "rig lam rab gsal") on Dignaga's Pramanasamuccaya. Six chapters: mngon sum; rang don rjes dpag;
gzhan don; dpe dang dpe ltar snang; gzhan sel; ltag chod.
The text is split into three files in 0-INBOX/temp/TOC-tsad-mchan/: c1.txt (source lines 1-153), c2.txt (154-301), c3.txt (302-end).
Lines are "N| text" (N = source line number); "N+ text" continues the same source line.
Read ALL of your one file, in order, in portions of about 30 lines (Read with offset/limit; smaller if too large). Do not skim or sample.

## What to record
Every place where the author himself frames a division of the exposition. Base it on the words of the text only: NO outside knowledge of other
outlines of the Pramanasamuccaya, NO invented headings, NO summarising headings of your own.
Such frames can look like:
- numbered: "X ལ་གཉིས/གསུམ...", "X གཉིས་ཏེ།", "དེ་ཡང་གསུམ་སྟེ།", followed by the parts; "དང་པོ་...ནི།", "གཉིས་པ་...ལ།"
- un-numbered but explicit opening formulas that start a stretch of exposition: "...ནི།", "...བཤད་པ་ནི།", "...དགག་པ་ལ།", "...བསྟན་པ་ནི།",
  "ཐོག་མར་...", "གཞུང་དོན་དངོས་ནི་", colophon phrases ending a chapter or a named section ("...བརྟག་པའོ། ། ... ལེའུ་སྟེ་").
NOT divisions: doctrinal lists that are only content (e.g. "there are two valid cognitions"), quotations, root verses, objections and replies
(ཞེ་ན།, ...ན་རེ།), syllogism arms ("དང་པོ་ལྟར་ན" in a dilemma), numbered footnote digits.
When unsure whether something is a structural frame or just content, record it with type D and say why.

## Output: cN.tsv (N = your chunk), one row per frame, TAB-separated, in text order
  line <TAB> cue <TAB> title <TAB> type <TAB> parent note
- line = source line number where that part's explanation opens.
- cue = exact snippet of 8-40 characters copied from that line at the opening point (must really occur there).
- title = the part's name copied VERBATIM, a contiguous string of the source (without final ནི / ལ / ལ་གཉིས). Never paraphrase or correct spelling.
- type: A = numbered/announced by an explicit enumeration; B = explicit un-numbered section-opening formula; C = chapter or text colophon; D = doubtful.
- parent note: which earlier enumeration or section it belongs to, with that line number, or "-" if the text does not say.
Write the file progressively. Then write cN-notes.md with: (1) every sentence (quoted, with line number) that states how the text or a chapter is
divided; (2) doubtful points. Reply ONLY with the row counts per type and the doubtful points in a few lines.
