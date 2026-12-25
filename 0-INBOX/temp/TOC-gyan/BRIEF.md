# Task: extract the sa bcad (the author's OWN announced divisions) of a long Tibetan commentary

Vault: C:/Users/LENOVO/Obside/Compendium-of-Valid-Cognition-rails  (cd there; paths below are relative to it)
Work dir: 0-INBOX/temp/TOC-gyan/   There is NO python; use perl/grep and the Read/Write tools.
Text: the commentary "rGyan" (ornament) on Dignaga's Pramanasamuccaya (tshad ma kun btus rgyan), author unidentified. Never edit anything under 1-SOURCES.
Chunks (by the root's chapters): c1 lines 1-598 (opening of the whole treatise + mngon sum), c2 599-960 (rang don rjes dpag),
c3 961-1487 (gzhan don rjes dpag), c4 1488-1891 (TWO chapters: dpe / dpe ltar snang from line 1488, and gzhan sel from line 1622),
c5 1892-end (ltag chod + closing of the whole treatise).
Your part: read/<chunk>.txt. Every line is "N| text" (N = source line number); "N+ text" continues the same source line.
Read ALL of your file, in order, in portions of about 30-60 lines (Read with offset/limit; if a portion is too large, take a smaller one). Do not skim,
sample or grep your way through. Base everything on the words of this text only: NO outside knowledge of other outlines, NO invented divisions.

## How the author announces divisions
Often inline, several in one sentence: "X ལ་གཉིས། A་དང་། B་འོ། །དང་པོ་A་ལ་གསུམ། ..." ; "དང་པོ་ནི།"; later parts open with "གཉིས་པ་B (ནི / ལ་གསུམ)", "གསུམ་པ་...".
Follow the nesting with care: which level a "གཉིས་པ་" belongs to is decided by the part name given in the enumeration, not by proximity.
Parts may open many pages after the enumeration.
NOT divisions: numbered doctrinal lists that are only content, quotations, root verses (after རྩ་བ།), objections and answers, positions of other schools,
the arguments of a syllogism chain — unless the author actually uses them as section frames by later opening each part with its ordinal and treating it.

## Titles
- Ordinal (དང་པོ་ གཉིས་པ་ གསུམ་པ་ ...) + the part's name copied VERBATIM (a contiguous string of the source), preferably the wording where the section
  opens (without the final ནི / ལ་གཉིས), else the wording in the enumeration. Never paraphrase, expand, shorten in the middle, or correct spelling.
- The title ends with a shad: after ང write "ང་།"; after ག ཀ ཤ (incl. with vowel) write nothing; otherwise "།".
- A part that is announced by number but never named: title = ordinal + [གཞུང་ནང་མཚན་མི་འདུག]

## Output  parts/<chunk>.tsv  — one node per line, five TAB-separated fields
   id <TAB> title <TAB> N <TAB> cue <TAB> A or U
- N = source line where that part's own explanation opens.  cue = an exact snippet (8-40 characters) copied from that line at the point where the part
  opens (normally starting at its ordinal). It must really occur on line N (do not copy across a "N+" break unless it is contiguous in the source).
  Nodes are listed in the order they open in the text; if two open on the same line, in their order within the line. A parent comes before its children
  (they may share N and even the cue).
- A = named part, U = unnamed. A part that is announced but whose own opening you cannot find: give the enumeration's line and cue, and mention it in notes.
- Write the file progressively (after every few portions append the new nodes), so nothing is lost.
- id = dot-separated sibling numbers in the order of the author's enumeration, no gaps.
  c1: absolute ids from the top of the whole treatise (first top-level part = 1). Everything in lines 1-598.
  c2..c5: you do not know the levels above your chapter. Give your chapter's own section (the one whose opening sentence begins the chapter, e.g.
  "...བཤད་པ་ལ་གཉིས་ཏེ། ལེའུའི་གཞུང་བཤད་པ་...") the id 9, its children 9.1, 9.2, and so on. It will be re-numbered when the chapters are joined.
  c4: the dpe chapter is 9, the gzhan sel chapter is 10. c5 only: divisions that close the whole treatise after the chapter ends get ids 8, 8.1, ...
  placed after all the 9 nodes in the file; say in MOUNT what they belong to.
- Root-verse lines and summary verses (བསྡུ་བའི་ཚིགས་སུ་བཅད་པ) are not divisions unless the author announces them as a part.
- Debate branches like དང་པོ་ལྟར་ན / གཉིས་པ་ལྟར་ན / དང་པོ་མ་གྲུབ་ན are arguments, not divisions.

Also write parts/<chunk>-notes.md: (1) "## MOUNT": quote, with line numbers, every sentence that says how your chapter's section is part of a larger
division (and c1: every sentence that announces the top levels of the whole treatise, down to where the chapters hang); (2) doubtful nodes and
enumerations whose announced count differs from the parts found.

## Before finishing
Run  perl 0-INBOX/temp/TOC-gyan/check.pl <chunk>  and fix until "errors 0" (look at every "title not verbatim" warning).
Completeness pass: list every place in your range with  ལ་གཉིས / ལ་གསུམ / ལ་བཞི / ལ་ལྔ / དང་པོ  (perl on your read file) and make sure each real
division is represented by a parent with all its children. Then reply ONLY with: node count, errors, and the doubtful points in a few lines.
