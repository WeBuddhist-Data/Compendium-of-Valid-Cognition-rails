## MOUNT

Chapter section (id 9, ltag chod, lines 1892-2033)

- Line 961: "གཉིས་པ་དེ་ལ་བརྟེན་ནས་གདུལ་བྱ་གཞན་རྗེས་སུ་འཛིན་པའི་ཐབས་བཤད་པ་ལ་གཉིས་ཏེ། ལེའུའི་གཞུང་བཤད་པ་དང་། ལེའུའི་མཚན་བསྟན་པའོ། །དང་པོ་ལ་གསུམ་སྟེ། རྒོལ་བའི་རྟེན་ཅན་སྒྲུབ་ངག་ཡན་ལག་དང་བཅས་པ་བཤད་པ་དང་། གཉིས་ཀའི་རྟེན་ཅན་སྒྲ་རྟོག་གི་འཇུག་ཚུལ་གཞན་སེལ་བ་བཤད་པ་དང་། ཕྱི་རྒོལ་གྱི་རྟེན་ཅན་སུན་འབྱིན་ལྟར་སྣང་དང་ལྟག་ཆོད་བཤད་པའོ། །"
- Line 1892: "གསུམ་པ་ཕྱིར་རྒོལ་བའི་རྟེན་ཅན་ལྟག་ཆོད་བཤད་པ་ལ་གཉིས་ཏེ། ལེའུ་གཞུང་བཤད་པ་དང་། ལེའུ་མཚན་བསྟན་པའོ། །"
- So id 9 is the third of the three parts announced at line 961.

Closing divisions of the whole treatise (ids 10 and 14)

- Line 93: "ད་ནི་བསྟན་བཅོས་ཀུན་ལས་བཏུས་པ་འཆད་པ་ལ་གསུམ་སྟེ། མཚན་གྱི་དོན་དང་། གཞུང་གི་དོན་དང་། མཇུག་གི་དོན་ནོ། །"
- Line 102: "གཉིས་པ་ལ་གསུམ་སྟེ། ཚད་མ་ཀུན་ལས་བཏུས་ཀྱི་བཤད་པ་ལ་འཇུག་པ་དང་། དེའི་བཤད་པ་ཉེ་བར་དགོད་པ་དང་། དེའི་བཤད་པ་མཐར་ཕྱིན་པའི་བྱ་བའོ། །"
- Id 10 (line 2003, "གསུམ་པ་ཀུན་ལས་བཏུས་པའི་བཤད་པ་མཐར་ཕྱིན་པའི་བྱ་བ") is the third part of top-level 2 (line 102).
- Id 14 (line 2091, "གསུམ་པ་འཇུག་གི་དོན") is top-level 3 (line 93, spelled there མཇུག་གི་དོན).

## Ids differ from the brief

- The brief asks for ids 8, 8.1 ... for the closing divisions. check.pl rejects a top-level 8 after 9, and there are two closing divisions at different levels, so ids 10 and 14 are used (11-13 are the appended refutation, below).
- Id 10 opens at line 2003, BEFORE 9.2 (the chapter title, line 2032). It is therefore listed between 9.1.2.3.2 and 9.2, in text order, not after all the 9 nodes. The author places the treatise's completion section inside chapter 6, before the chapter title.

## Doubtful nodes

- Ids 11, 12, 13 (lines 2038-2090): a refutation appended after the chapter title, on the smoke/fire reason. It has no announced parent, number or heading of its own, so the three are listed top-level. The joiner must decide where to hang them.
  - Line 2036 announces them as three reasons: "དེ་ནི་རྣམ་པ་ཐམས་ཅད་དུ་མི་འཐད་དེ། དུ་བ་དེ་སྒྲབ་ཀྱི་རྟགས་ཡང་དག་ཏུ་མི་འཐད་པ་དང་། མེ་དེ་སྒྲབ་ཀྱི་བསྒྲུབ་བྱའི་ཆོས་སུ་མི་འཐད་པ་དང་། འཐད་ན་ཧ་ཅང་ཐལ་བའི་ཕྱིར་རོ། །"
  - The 2nd and 3rd are opened by ordinal and subdivided, so they are treated as section frames.
  - Id 11 has no "དང་པོ" at its opening (line 2038). The ordinal is supplied and the name is from line 2036.
- 9.1.2.2.1.2.5: the author treats the 5th and 6th of eight together ("ལྔ་པ་དང་དྲུག་པ་ལ་གཉིས་ཏེ", line 1939), so they are one node. The 7th and 8th therefore have ids .6 and .7. The only check.pl warning is this title: the compound ordinal is not stripped by the checker, and the name itself is verbatim from line 1925.
- 9.1.2.2.1.2.2: the title keeps the stray shad "མ་བརྗོད་།པ" (line 1925). No clean spelling of the name occurs in the source. Line 1929 has "རྟག་ཆོད" for ལྟག་ཆོད.
- 9.1.2.2.1.2.3.1: opens with no "དང་པོ་ནི", directly after the enumeration (line 1933).
- 11, 12, 13 and their children rest on the author's ordinals, not on an explicit heading for the whole appendix.

## Counts that differ / parts not made into nodes

- Line 1943: "གཉིས་པ་ལ་གཉིས་ཏེ" announces two but lists three phrases: "མ་ངེས་པའི་ལྟར་སྣང་དུ་འགྱུར་བའི་དཔེ་དང་། དཔེ་ལྟར་སྣང་གི་སུན་འབྱིན་ལྟར་སྣང་དུ་བསྟན་པ་དང་། འཁྲུལ་པ་ལྟར་སྣང་གཉིས་སུ་འགྱུར་བའི་རྒྱུ་མཚན་ནོ།". Two nodes are given (lines 1945, 1949).
  - The third (reason) appears to be answered at line 1947 ("སུན་འབྱིན་ལྟར་སྣང་གཉིས་བཤད་པའི་རྒྱུ་མཚན་ཅི་ཞེ་ན"), before the part the author calls གཉིས་པ (line 1949). It is not numbered, so it is not a node.
- Lines 1983-1993 (the other ten ltag chod of the Nyaya list) are content with no ordinals, so they are not nodes.
