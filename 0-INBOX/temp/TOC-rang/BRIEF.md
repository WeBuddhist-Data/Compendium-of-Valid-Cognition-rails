# Task: find the section structure that Dignaga's auto-commentary states in its own words

Vault: C:/Users/LENOVO/Obside/Compendium-of-Valid-Cognition-rails  (cd there; paths are relative to it)
Work dir: 0-INBOX/temp/TOC-rang/   There is NO python; use perl/grep and the Read/Write tools. Never edit anything under 1-SOURCES.
Text: the Tibetan translation of Dignaga's Pramanasamuccaya-vrtti (his own commentary). It has almost no numbered sa bcad. Six chapters, ending with colophons at lines 223 (ch1 mngon sum), 500 (ch2), 832 (ch3), 968 (ch4), 1280 (ch5), 1419 (ch6).
Your part: read/<chunk>.txt ("N| text", N = source line number; "N+ text" continues the same line). c1 = lines 1-500, c2 = lines 501-968, c3 = 969-end.
Read ALL of your file in order, in portions of about 30-50 lines (smaller if a portion is too large). No skimming or sampling. Use only the words of this text: NO outside knowledge of how scholars outline it, NO invented headings.

The user's rule for the table of contents: take only the divisions the text itself states, with its own wording; never invent headings.

## What to record — parts/<chunk>.tsv, one row per place, in text order, TAB separated
level <TAB> class <TAB> N <TAB> cue <TAB> title <TAB> evidence
- class A = the text explicitly announces or marks the section: "ད་ནི་…", "… བཤད་པར་བྱའོ/བརྟག་པར་བྱ་སྟེ" opening a new topic, "… བཤད་ཟིན་ཏོ" + new topic, an announced list of N topics that are then treated one after another (record each treated one), a verse or sentence saying "for the sake of X … is taught".
- class B = a clear new section where the text does not announce it but names the topic at its opening (for example the start of the examination of a particular school: the school or its treatise is named).
- Do NOT record: objections and replies inside an argument, inline doctrinal lists that are only content, single quotations, sentences that merely contain བརྟག་པར་བྱ inside an argument.
- level: 1 = directly under the chapter, 2 = inside the level-1 section before it, 3 = inside level 2. (Do not give rows for the chapter itself.) Items before chapter 1's first topic (homage, purpose) are level 1.
- N = source line, cue = exact snippet (10-40 characters) copied from that line where the section opens; it must start at the line start or right after a shad or a space.
- title = a contiguous string copied VERBATIM from the text that names the topic (from the announcement or the opening), as short as still names it, ending in a shad: after ང write "ང་།"; after ག ཀ ཤ (incl. with vowel) write nothing; otherwise "།". Never paraphrase or add words.
- evidence = one short English line: why this is a section and where it ends if the text says so.
Write the file progressively. Then check with perl that every cue occurs on line N and every title (minus final shad/tsheg) occurs in the text (ignoring spaces and line breaks).

Also write parts/<chunk>-notes.md: doubtful places. Reply ONLY with: number of A rows, number of B rows, and the main doubts in a few lines.
