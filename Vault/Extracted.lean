-- Generated from Yosys JSON by tools/import_rtl.py.
import Vault.Types

namespace Vault.Net

set_option maxRecDepth 32768

def cal_encode («data» : BitVec 8) : BitVec 13 :=
  let w0 : BitVec 1 := (BitVec.extractLsb' 0 1 «data») ^^^ (BitVec.extractLsb' 1 1 «data»)
  let w1 : BitVec 1 := w0 ^^^ (BitVec.extractLsb' 3 1 «data»)
  let w2 : BitVec 1 := w1 ^^^ (BitVec.extractLsb' 4 1 «data»)
  let w3 : BitVec 1 := w2 ^^^ (BitVec.extractLsb' 6 1 «data»)
  let w4 : BitVec 1 := (BitVec.extractLsb' 0 1 «data») ^^^ (BitVec.extractLsb' 2 1 «data»)
  let w5 : BitVec 1 := w4 ^^^ (BitVec.extractLsb' 3 1 «data»)
  let w6 : BitVec 1 := w5 ^^^ (BitVec.extractLsb' 5 1 «data»)
  let w7 : BitVec 1 := w6 ^^^ (BitVec.extractLsb' 6 1 «data»)
  let w8 : BitVec 1 := (BitVec.extractLsb' 1 1 «data») ^^^ (BitVec.extractLsb' 2 1 «data»)
  let w9 : BitVec 1 := w8 ^^^ (BitVec.extractLsb' 3 1 «data»)
  let w10 : BitVec 1 := w9 ^^^ (BitVec.extractLsb' 7 1 «data»)
  let w11 : BitVec 1 := (BitVec.extractLsb' 4 1 «data») ^^^ (BitVec.extractLsb' 5 1 «data»)
  let w12 : BitVec 1 := w11 ^^^ (BitVec.extractLsb' 6 1 «data»)
  let w13 : BitVec 1 := w12 ^^^ (BitVec.extractLsb' 7 1 «data»)
  let w14 : BitVec 1 := w3 ^^^ w7
  let w15 : BitVec 1 := w14 ^^^ (BitVec.extractLsb' 0 1 «data»)
  let w16 : BitVec 1 := w15 ^^^ w10
  let w17 : BitVec 1 := w16 ^^^ (BitVec.extractLsb' 1 1 «data»)
  let w18 : BitVec 1 := w17 ^^^ (BitVec.extractLsb' 2 1 «data»)
  let w19 : BitVec 1 := w18 ^^^ (BitVec.extractLsb' 3 1 «data»)
  let w20 : BitVec 1 := w19 ^^^ w13
  let w21 : BitVec 1 := w20 ^^^ (BitVec.extractLsb' 4 1 «data»)
  let w22 : BitVec 1 := w21 ^^^ (BitVec.extractLsb' 5 1 «data»)
  let w23 : BitVec 1 := w22 ^^^ (BitVec.extractLsb' 6 1 «data»)
  let w24 : BitVec 1 := w23 ^^^ (BitVec.extractLsb' 7 1 «data»)
  (w24 ++ (BitVec.extractLsb' 4 4 «data») ++ w13 ++ (BitVec.extractLsb' 1 3 «data») ++ w10 ++ (BitVec.extractLsb' 0 1 «data») ++ w7 ++ w3)

def cal_decode («code» : BitVec 13) : BitVec 8 × BitVec 2 :=
  let w0 : BitVec 1 := (BitVec.extractLsb' 0 1 «code») ^^^ (BitVec.extractLsb' 1 1 «code»)
  let w1 : BitVec 1 := w0 ^^^ (BitVec.extractLsb' 2 1 «code»)
  let w2 : BitVec 1 := w1 ^^^ (BitVec.extractLsb' 3 1 «code»)
  let w3 : BitVec 1 := w2 ^^^ (BitVec.extractLsb' 4 1 «code»)
  let w4 : BitVec 1 := w3 ^^^ (BitVec.extractLsb' 5 1 «code»)
  let w5 : BitVec 1 := w4 ^^^ (BitVec.extractLsb' 6 1 «code»)
  let w6 : BitVec 1 := w5 ^^^ (BitVec.extractLsb' 7 1 «code»)
  let w7 : BitVec 1 := w6 ^^^ (BitVec.extractLsb' 8 1 «code»)
  let w8 : BitVec 1 := w7 ^^^ (BitVec.extractLsb' 9 1 «code»)
  let w9 : BitVec 1 := w8 ^^^ (BitVec.extractLsb' 10 1 «code»)
  let w10 : BitVec 1 := w9 ^^^ (BitVec.extractLsb' 11 1 «code»)
  let w11 : BitVec 1 := w10 ^^^ (BitVec.extractLsb' 12 1 «code»)
  let w12 : BitVec 1 := (BitVec.extractLsb' 7 1 «code») ^^^ (BitVec.extractLsb' 8 1 «code»)
  let w13 : BitVec 1 := w12 ^^^ (BitVec.extractLsb' 9 1 «code»)
  let w14 : BitVec 1 := w13 ^^^ (BitVec.extractLsb' 10 1 «code»)
  let w15 : BitVec 1 := w14 ^^^ (BitVec.extractLsb' 11 1 «code»)
  let w16 : BitVec 1 := (BitVec.extractLsb' 3 1 «code») ^^^ (BitVec.extractLsb' 4 1 «code»)
  let w17 : BitVec 1 := w16 ^^^ (BitVec.extractLsb' 5 1 «code»)
  let w18 : BitVec 1 := w17 ^^^ (BitVec.extractLsb' 6 1 «code»)
  let w19 : BitVec 1 := w18 ^^^ (BitVec.extractLsb' 11 1 «code»)
  let w20 : BitVec 1 := w15 &&& w19
  let w21 : BitVec 1 := (BitVec.extractLsb' 1 1 «code») ^^^ (BitVec.extractLsb' 2 1 «code»)
  let w22 : BitVec 1 := w21 ^^^ (BitVec.extractLsb' 5 1 «code»)
  let w23 : BitVec 1 := w22 ^^^ (BitVec.extractLsb' 6 1 «code»)
  let w24 : BitVec 1 := w23 ^^^ (BitVec.extractLsb' 9 1 «code»)
  let w25 : BitVec 1 := w24 ^^^ (BitVec.extractLsb' 10 1 «code»)
  let w26 : BitVec 1 := (BitVec.extractLsb' 0 1 «code») ^^^ (BitVec.extractLsb' 2 1 «code»)
  let w27 : BitVec 1 := w26 ^^^ (BitVec.extractLsb' 4 1 «code»)
  let w28 : BitVec 1 := w27 ^^^ (BitVec.extractLsb' 6 1 «code»)
  let w29 : BitVec 1 := w28 ^^^ (BitVec.extractLsb' 8 1 «code»)
  let w30 : BitVec 1 := w29 ^^^ (BitVec.extractLsb' 10 1 «code»)
  let w31 : BitVec 1 := w25 ||| w30
  let w32 : BitVec 1 := w20 &&& w31
  let w33 : BitVec 1 := BitVec.ofBool ((w15 ++ w19 ++ w25 ++ w30) != (0 : BitVec 4))
  let w34 : BitVec 1 := if w11 = 1 then w32 else w33
  let w35 : BitVec 1 := BitVec.ofBool ((w15 ++ w19 ++ w25 ++ w30) == (3 : BitVec 4))
  let w36 : BitVec 1 := BitVec.ofBool ((w15 ++ w19 ++ w25 ++ w30) == (5 : BitVec 4))
  let w37 : BitVec 1 := BitVec.ofBool ((w15 ++ w19 ++ w25 ++ w30) == (6 : BitVec 4))
  let w38 : BitVec 1 := BitVec.ofBool ((w15 ++ w19 ++ w25 ++ w30) == (7 : BitVec 4))
  let w39 : BitVec 1 := BitVec.ofBool ((w15 ++ w19 ++ w25 ++ w30) == (9 : BitVec 4))
  let w40 : BitVec 1 := BitVec.ofBool ((w15 ++ w19 ++ w25 ++ w30) == (10 : BitVec 4))
  let w41 : BitVec 1 := BitVec.ofBool ((w15 ++ w19 ++ w25 ++ w30) == (11 : BitVec 4))
  let w42 : BitVec 1 := BitVec.ofBool ((w15 ++ w19 ++ w25 ++ w30) == (12 : BitVec 4))
  let w43 : BitVec 8 := if w11 = 1 then (w42 ++ w41 ++ w40 ++ w39 ++ w38 ++ w37 ++ w36 ++ w35) else (0 : BitVec 8)
  let w44 : BitVec 8 := ((BitVec.extractLsb' 8 4 «code») ++ (BitVec.extractLsb' 4 3 «code») ++ (BitVec.extractLsb' 2 1 «code»)) ^^^ w43
  let w45 : BitVec 8 := if w34 = 1 then (0 : BitVec 8) else w44
  let w46 : BitVec 2 := if w11 = 1 then (1 : BitVec 2) else (0 : BitVec 2)
  let w47 : BitVec 2 := if w34 = 1 then (2 : BitVec 2) else w46
  (w45, w47)

def cal_eval («op» : BitVec 3) («depth» : BitVec 2) («alias_addr» : BitVec 1) («a_data» : BitVec 8) («a_stat» : BitVec 2) («b_data» : BitVec 8) («b_stat» : BitVec 2) («expect_a» : BitVec 8) («expect_b» : BitVec 8) : BitVec 3 × BitVec 2 × BitVec 11 :=
  let w0 : BitVec 1 := BitVec.ofBool («depth» == (3 : BitVec 2))
  let w1 : BitVec 1 := BitVec.ofBool («op» == (2 : BitVec 3))
  let w2 : BitVec 1 := BitVec.ofBool («depth» != (2 : BitVec 2))
  let w3 : BitVec 1 := BitVec.ofBool ((w1 != 0) && (w2 != 0))
  let w4 : BitVec 1 := BitVec.ofBool («op» == (3 : BitVec 3))
  let w5 : BitVec 1 := BitVec.ofBool («op» == (4 : BitVec 3))
  let w6 : BitVec 1 := BitVec.ofBool ((w4 != 0) || (w5 != 0))
  let w7 : BitVec 1 := BitVec.ofBool («depth» != (0 : BitVec 2))
  let w8 : BitVec 1 := BitVec.ofBool ((w6 != 0) && (w7 != 0))
  let w9 : BitVec 1 := BitVec.ofBool («op» == (3 : BitVec 3))
  let w10 : BitVec 3 := if w9 = 1 then (2 : BitVec 3) else (3 : BitVec 3)
  let w11 : BitVec 1 := BitVec.ofBool («op» == (5 : BitVec 3))
  let w12 : BitVec 1 := BitVec.ofBool («alias_addr» == (0 : BitVec 1))
  let w13 : BitVec 1 := BitVec.ofBool ((w11 != 0) && (w12 != 0))
  let w14 : BitVec 1 := BitVec.ofBool (((BitVec.extractLsb' 1 1 «a_stat») != 0) || ((BitVec.extractLsb' 1 1 «b_stat») != 0))
  let w15 : BitVec 1 := BitVec.ofBool (w14 == (0 : BitVec 1))
  let w16 : BitVec 1 := BitVec.ofBool ((w13 != 0) && (w15 != 0))
  let w17 : BitVec 1 := BitVec.ofBool («a_data» == «expect_a»)
  let w18 : BitVec 1 := BitVec.ofBool («b_data» == «expect_b»)
  let w19 : BitVec 1 := BitVec.ofBool ((w17 != 0) && (w18 != 0))
  let w20 : BitVec 1 := BitVec.ofBool ((w16 != 0) && (w19 != 0))
  let w21 : BitVec 1 := BitVec.ofBool («op» == (6 : BitVec 3))
  let w22 : BitVec 1 := BitVec.ofBool («op» == (7 : BitVec 3))
  let w23 : BitVec 1 := BitVec.ofBool («a_stat» == (1 : BitVec 2))
  let w24 : BitVec 1 := BitVec.ofBool ((w22 != 0) && (w23 != 0))
  let w25 : BitVec 3 := if w24 = 1 then (6 : BitVec 3) else (0 : BitVec 3)
  let w26 : BitVec 3 := if w21 = 1 then (5 : BitVec 3) else w25
  let w27 : BitVec 3 := if w20 = 1 then (4 : BitVec 3) else w26
  let w28 : BitVec 3 := if w8 = 1 then w10 else w27
  let w29 : BitVec 3 := if w3 = 1 then (1 : BitVec 3) else w28
  let w30 : BitVec 3 := if w0 = 1 then (0 : BitVec 3) else w29
  let w31 : BitVec 2 := «depth» + (1 : BitVec 2)
  let w32 : BitVec 2 := «depth» - (1 : BitVec 2)
  let w33 : BitVec 2 := if w8 = 1 then w32 else «depth»
  let w34 : BitVec 2 := if w3 = 1 then w31 else w33
  let w35 : BitVec 2 := if w0 = 1 then «depth» else w34
  let w36 : BitVec 1 := BitVec.ofBool (w0 == (0 : BitVec 1))
  let w37 : BitVec 1 := BitVec.ofBool («op» == (0 : BitVec 3))
  let w38 : BitVec 1 := BitVec.ofBool («op» == (1 : BitVec 3))
  let w39 : BitVec 1 := BitVec.ofBool ((w37 != 0) || (w38 != 0))
  let w40 : BitVec 1 := BitVec.ofBool («op» == (7 : BitVec 3))
  let w41 : BitVec 1 := BitVec.ofBool ((w39 != 0) || (w40 != 0))
  let w42 : BitVec 1 := BitVec.ofBool ((w36 != 0) && (w41 != 0))
  let w43 : BitVec 1 := BitVec.ofBool ((BitVec.extractLsb' 1 1 «a_stat») == (0 : BitVec 1))
  let w44 : BitVec 1 := BitVec.ofBool ((w42 != 0) && (w43 != 0))
  let w45 : BitVec 8 := if w44 = 1 then «a_data» else (0 : BitVec 8)
  let w46 : BitVec 1 := BitVec.ofBool («op» == (7 : BitVec 3))
  let w47 : BitVec 1 := BitVec.ofBool ((w39 != 0) || (w46 != 0))
  let w48 : BitVec 3 := if (BitVec.extractLsb' 0 1 «a_stat») = 1 then (1 : BitVec 3) else (0 : BitVec 3)
  let w49 : BitVec 3 := if (BitVec.extractLsb' 1 1 «a_stat») = 1 then (2 : BitVec 3) else w48
  let w50 : BitVec 1 := BitVec.ofBool («op» == (5 : BitVec 3))
  let w51 : BitVec 1 := BitVec.ofBool (((BitVec.extractLsb' 0 1 «a_stat») != 0) || ((BitVec.extractLsb' 0 1 «b_stat») != 0))
  let w52 : BitVec 3 := if w51 = 1 then (1 : BitVec 3) else (0 : BitVec 3)
  let w53 : BitVec 3 := if w19 = 1 then w52 else (3 : BitVec 3)
  let w54 : BitVec 3 := if w14 = 1 then (2 : BitVec 3) else w53
  let w55 : BitVec 3 := if «alias_addr» = 1 then (5 : BitVec 3) else w54
  let w56 : BitVec 1 := BitVec.ofBool («op» == (2 : BitVec 3))
  let w57 : BitVec 1 := BitVec.ofBool (w3 == (0 : BitVec 1))
  let w58 : BitVec 1 := BitVec.ofBool ((w56 != 0) && (w57 != 0))
  let w59 : BitVec 1 := BitVec.ofBool (w8 == (0 : BitVec 1))
  let w60 : BitVec 1 := BitVec.ofBool ((w6 != 0) && (w59 != 0))
  let w61 : BitVec 1 := BitVec.ofBool ((w58 != 0) || (w60 != 0))
  let w62 : BitVec 3 := if w61 = 1 then (4 : BitVec 3) else (0 : BitVec 3)
  let w63 : BitVec 3 := if w50 = 1 then w55 else w62
  let w64 : BitVec 3 := if w47 = 1 then w49 else w63
  let w65 : BitVec 3 := if w0 = 1 then (4 : BitVec 3) else w64
  (w30, w35, (w65 ++ w45))

def cal_queue («rst» : BitVec 1) («count» : BitVec 2) («head» : BitVec 11) («tail» : BitVec 11) («valid» : BitVec 1) («ready» : BitVec 1) («reply» : BitVec 11) : BitVec 1 × BitVec 1 × BitVec 11 × BitVec 2 × BitVec 11 × BitVec 11 × BitVec 1 :=
  let w0 : BitVec 1 := BitVec.ofBool («count» == (3 : BitVec 2))
  let w1 : BitVec 1 := BitVec.ofBool ((«rst» != 0) || (w0 != 0))
  let w2 : BitVec 1 := BitVec.ofBool (w1 == (0 : BitVec 1))
  let w3 : BitVec 1 := BitVec.ofBool («count» == (2 : BitVec 2))
  let w4 : BitVec 1 := BitVec.ofBool (w3 == (0 : BitVec 1))
  let w5 : BitVec 1 := BitVec.ofBool (w1 == (0 : BitVec 1))
  let w6 : BitVec 1 := BitVec.ofBool («count» != (0 : BitVec 2))
  let w7 : BitVec 1 := BitVec.ofBool ((w5 != 0) && (w6 != 0))
  let w8 : BitVec 1 := BitVec.ofBool ((w7 != 0) && («ready» != 0))
  let w9 : BitVec 1 := BitVec.ofBool ((w4 != 0) || (w8 != 0))
  let w10 : BitVec 1 := BitVec.ofBool ((w2 != 0) && (w9 != 0))
  let w11 : BitVec 1 := BitVec.ofBool ((«valid» != 0) && (w10 != 0))
  let w12 : BitVec 11 := if w7 = 1 then «head» else (0 : BitVec 11)
  let w13 : BitVec 1 := BitVec.ofBool (w8 == (0 : BitVec 1))
  let w14 : BitVec 1 := BitVec.ofBool ((w11 != 0) && (w13 != 0))
  let w15 : BitVec 2 := «count» + (1 : BitVec 2)
  let w16 : BitVec 1 := BitVec.ofBool (w11 == (0 : BitVec 1))
  let w17 : BitVec 1 := BitVec.ofBool ((w16 != 0) && (w8 != 0))
  let w18 : BitVec 2 := «count» - (1 : BitVec 2)
  let w19 : BitVec 2 := if w17 = 1 then w18 else «count»
  let w20 : BitVec 2 := if w14 = 1 then w15 else w19
  let w21 : BitVec 2 := if w1 = 1 then (0 : BitVec 2) else w20
  let w22 : BitVec 1 := BitVec.ofBool (w8 == (0 : BitVec 1))
  let w23 : BitVec 1 := BitVec.ofBool ((w7 != 0) && (w22 != 0))
  let w24 : BitVec 1 := BitVec.ofBool ((w3 != 0) && (w8 != 0))
  let w25 : BitVec 11 := if w11 = 1 then «reply» else (0 : BitVec 11)
  let w26 : BitVec 11 := if w24 = 1 then «tail» else w25
  let w27 : BitVec 11 := if w23 = 1 then «head» else w26
  let w28 : BitVec 11 := if w1 = 1 then (0 : BitVec 11) else w27
  let w29 : BitVec 1 := BitVec.ofBool (w8 == (0 : BitVec 1))
  let w30 : BitVec 1 := BitVec.ofBool ((w3 != 0) && (w29 != 0))
  let w31 : BitVec 1 := BitVec.ofBool ((w11 != 0) && (w7 != 0))
  let w32 : BitVec 1 := BitVec.ofBool (w8 == (0 : BitVec 1))
  let w33 : BitVec 1 := BitVec.ofBool ((w3 != 0) || (w32 != 0))
  let w34 : BitVec 1 := BitVec.ofBool ((w31 != 0) && (w33 != 0))
  let w35 : BitVec 11 := if w34 = 1 then «reply» else (0 : BitVec 11)
  let w36 : BitVec 11 := if w30 = 1 then «tail» else w35
  let w37 : BitVec 11 := if w1 = 1 then (0 : BitVec 11) else w36
  (w11, w7, w12, w21, w28, w37, w10)

def cal_row («base» : BitVec 13) («outer» : BitVec 13) («inner» : BitVec 13) («depth» : BitVec 2) («act» : BitVec 3) («hit_a» : BitVec 1) («hit_b» : BitVec 1) («new_a» : BitVec 13) («new_b» : BitVec 13) («flip_mask» : BitVec 13) («repair» : BitVec 13) : BitVec 13 × BitVec 13 × BitVec 13 :=
  let w0 : BitVec 1 := BitVec.ofBool («depth» == (1 : BitVec 2))
  let w1 : BitVec 1 := BitVec.ofBool («act» == (2 : BitVec 3))
  let w2 : BitVec 1 := BitVec.ofBool ((w0 != 0) && (w1 != 0))
  let w3 : BitVec 1 := BitVec.ofBool («depth» == (0 : BitVec 2))
  let w4 : BitVec 1 := BitVec.ofBool («act» == (4 : BitVec 3))
  let w5 : BitVec 1 := BitVec.ofBool ((«hit_a» != 0) || («hit_b» != 0))
  let w6 : BitVec 1 := BitVec.ofBool ((w4 != 0) && (w5 != 0))
  let w7 : BitVec 1 := BitVec.ofBool («act» == (5 : BitVec 3))
  let w8 : BitVec 1 := BitVec.ofBool ((w7 != 0) && («hit_a» != 0))
  let w9 : BitVec 1 := BitVec.ofBool ((w6 != 0) || (w8 != 0))
  let w10 : BitVec 1 := BitVec.ofBool («act» == (6 : BitVec 3))
  let w11 : BitVec 1 := BitVec.ofBool ((w10 != 0) && («hit_a» != 0))
  let w12 : BitVec 1 := BitVec.ofBool ((w9 != 0) || (w11 != 0))
  let w13 : BitVec 1 := BitVec.ofBool ((w3 != 0) && (w12 != 0))
  let w14 : BitVec 13 := if «hit_a» = 1 then «new_a» else «new_b»
  let w15 : BitVec 1 := BitVec.ofBool («depth» == (2 : BitVec 2))
  let w16 : BitVec 13 := if w15 = 1 then «inner» else «base»
  let w17 : BitVec 13 := if w0 = 1 then «outer» else w16
  let w18 : BitVec 13 := w17 ^^^ «flip_mask»
  let w19 : BitVec 13 := if w8 = 1 then w18 else «repair»
  let w20 : BitVec 13 := if w6 = 1 then w14 else w19
  let w21 : BitVec 13 := if w13 = 1 then w20 else «base»
  let w22 : BitVec 13 := if w2 = 1 then «outer» else w21
  let w23 : BitVec 1 := BitVec.ofBool («act» == (1 : BitVec 3))
  let w24 : BitVec 1 := BitVec.ofBool ((w3 != 0) && (w23 != 0))
  let w25 : BitVec 1 := BitVec.ofBool («act» == (3 : BitVec 3))
  let w26 : BitVec 1 := BitVec.ofBool ((w1 != 0) || (w25 != 0))
  let w27 : BitVec 1 := BitVec.ofBool ((w0 != 0) && (w26 != 0))
  let w28 : BitVec 1 := BitVec.ofBool ((w15 != 0) && (w1 != 0))
  let w29 : BitVec 1 := BitVec.ofBool ((w0 != 0) && (w12 != 0))
  let w30 : BitVec 13 := if w29 = 1 then w20 else «outer»
  let w31 : BitVec 13 := if w28 = 1 then «inner» else w30
  let w32 : BitVec 13 := if w27 = 1 then (0 : BitVec 13) else w31
  let w33 : BitVec 13 := if w24 = 1 then «base» else w32
  let w34 : BitVec 1 := BitVec.ofBool ((w0 != 0) && (w23 != 0))
  let w35 : BitVec 1 := BitVec.ofBool ((w15 != 0) && (w26 != 0))
  let w36 : BitVec 1 := BitVec.ofBool ((w15 != 0) && (w12 != 0))
  let w37 : BitVec 13 := if w36 = 1 then w20 else «inner»
  let w38 : BitVec 13 := if w35 = 1 then (0 : BitVec 13) else w37
  let w39 : BitVec 13 := if w34 = 1 then «outer» else w38
  (w22, w33, w39)

def link
    (cal_encode : BitVec 8 → BitVec 13)
    (cal_decode : BitVec 13 → BitVec 8 × BitVec 2)
    (cal_eval : BitVec 3 → BitVec 2 → BitVec 1 → BitVec 8 → BitVec 2 → BitVec 8 → BitVec 2 → BitVec 8 → BitVec 8 → BitVec 3 × BitVec 2 × BitVec 11)
    (cal_queue : BitVec 1 → BitVec 2 → BitVec 11 → BitVec 11 → BitVec 1 → BitVec 1 → BitVec 11 → BitVec 1 × BitVec 1 × BitVec 11 × BitVec 2 × BitVec 11 × BitVec 11 × BitVec 1)
    (cal_row : BitVec 13 → BitVec 13 → BitVec 13 → BitVec 2 → BitVec 3 → BitVec 1 → BitVec 1 → BitVec 13 → BitVec 13 → BitVec 13 → BitVec 13 → BitVec 13 × BitVec 13 × BitVec 13)
    (s : State) (i : Inputs) : State × Pins :=
  let w0 : BitVec 1 := BitVec.ofBool (i.addr_a == i.addr_b)
  let w1 : BitVec 1 := BitVec.ofBool (i.op == (1 : BitVec 3))
  let w2 : BitVec 1 := BitVec.ofBool (s.depth_q == (1 : BitVec 2))
  let w3 : BitVec 1 := BitVec.ofBool (s.depth_q == (2 : BitVec 2))
  let w4 : BitVec 208 := if w3 = 1 then s.inner_q else s.base_q
  let w5 : BitVec 208 := if w2 = 1 then s.outer_q else w4
  let w6 : BitVec 208 := if w1 = 1 then s.base_q else w5
  let w7 : BitVec 104 := if (BitVec.extractLsb' 3 1 i.addr_a) = 1 then (BitVec.extractLsb' 104 104 w6) else (BitVec.extractLsb' 0 104 w6)
  let w8 : BitVec 52 := if (BitVec.extractLsb' 2 1 i.addr_a) = 1 then (BitVec.extractLsb' 52 52 w7) else (BitVec.extractLsb' 0 52 w7)
  let w9 : BitVec 26 := if (BitVec.extractLsb' 1 1 i.addr_a) = 1 then (BitVec.extractLsb' 26 26 w8) else (BitVec.extractLsb' 0 26 w8)
  let w10 : BitVec 13 := if (BitVec.extractLsb' 0 1 i.addr_a) = 1 then (BitVec.extractLsb' 13 13 w9) else (BitVec.extractLsb' 0 13 w9)
  let w11 : BitVec 8 × BitVec 2 := cal_decode w10
  let w12 : BitVec 104 := if (BitVec.extractLsb' 3 1 i.addr_b) = 1 then (BitVec.extractLsb' 104 104 w5) else (BitVec.extractLsb' 0 104 w5)
  let w13 : BitVec 52 := if (BitVec.extractLsb' 2 1 i.addr_b) = 1 then (BitVec.extractLsb' 52 52 w12) else (BitVec.extractLsb' 0 52 w12)
  let w14 : BitVec 26 := if (BitVec.extractLsb' 1 1 i.addr_b) = 1 then (BitVec.extractLsb' 26 26 w13) else (BitVec.extractLsb' 0 26 w13)
  let w15 : BitVec 13 := if (BitVec.extractLsb' 0 1 i.addr_b) = 1 then (BitVec.extractLsb' 13 13 w14) else (BitVec.extractLsb' 0 13 w14)
  let w16 : BitVec 8 × BitVec 2 := cal_decode w15
  let w17 : BitVec 3 × BitVec 2 × BitVec 11 := cal_eval i.op s.depth_q w0 w11.1 w11.2 w16.1 w16.2 i.expect_a i.expect_b
  let w18 : BitVec 1 × BitVec 1 × BitVec 11 × BitVec 2 × BitVec 11 × BitVec 11 × BitVec 1 := cal_queue i.rst s.count_q s.head_q s.tail_q i.cmd_valid i.rsp_ready w17.2.2
  let w19 : BitVec 3 := if w18.1 = 1 then w17.1 else (0 : BitVec 3)
  let w20 : BitVec 1 := BitVec.ofBool (i.addr_a == (0 : BitVec 4))
  let w21 : BitVec 1 := BitVec.ofBool (i.addr_b == (0 : BitVec 4))
  let w22 : BitVec 13 := cal_encode i.value_a
  let w23 : BitVec 13 := cal_encode i.value_b
  let w24 : BitVec 13 := cal_encode w11.1
  let w25 : BitVec 13 × BitVec 13 × BitVec 13 := cal_row (BitVec.extractLsb' 0 13 s.base_q) (BitVec.extractLsb' 0 13 s.outer_q) (BitVec.extractLsb' 0 13 s.inner_q) s.depth_q w19 w20 w21 w22 w23 i.flip_mask w24
  let w26 : BitVec 1 := BitVec.ofBool (i.addr_a == (1 : BitVec 4))
  let w27 : BitVec 1 := BitVec.ofBool (i.addr_b == (1 : BitVec 4))
  let w28 : BitVec 13 × BitVec 13 × BitVec 13 := cal_row (BitVec.extractLsb' 13 13 s.base_q) (BitVec.extractLsb' 13 13 s.outer_q) (BitVec.extractLsb' 13 13 s.inner_q) s.depth_q w19 w26 w27 w22 w23 i.flip_mask w24
  let w29 : BitVec 1 := BitVec.ofBool (i.addr_a == (2 : BitVec 4))
  let w30 : BitVec 1 := BitVec.ofBool (i.addr_b == (2 : BitVec 4))
  let w31 : BitVec 13 × BitVec 13 × BitVec 13 := cal_row (BitVec.extractLsb' 26 13 s.base_q) (BitVec.extractLsb' 26 13 s.outer_q) (BitVec.extractLsb' 26 13 s.inner_q) s.depth_q w19 w29 w30 w22 w23 i.flip_mask w24
  let w32 : BitVec 1 := BitVec.ofBool (i.addr_a == (3 : BitVec 4))
  let w33 : BitVec 1 := BitVec.ofBool (i.addr_b == (3 : BitVec 4))
  let w34 : BitVec 13 × BitVec 13 × BitVec 13 := cal_row (BitVec.extractLsb' 39 13 s.base_q) (BitVec.extractLsb' 39 13 s.outer_q) (BitVec.extractLsb' 39 13 s.inner_q) s.depth_q w19 w32 w33 w22 w23 i.flip_mask w24
  let w35 : BitVec 1 := BitVec.ofBool (i.addr_a == (4 : BitVec 4))
  let w36 : BitVec 1 := BitVec.ofBool (i.addr_b == (4 : BitVec 4))
  let w37 : BitVec 13 × BitVec 13 × BitVec 13 := cal_row (BitVec.extractLsb' 52 13 s.base_q) (BitVec.extractLsb' 52 13 s.outer_q) (BitVec.extractLsb' 52 13 s.inner_q) s.depth_q w19 w35 w36 w22 w23 i.flip_mask w24
  let w38 : BitVec 1 := BitVec.ofBool (i.addr_a == (5 : BitVec 4))
  let w39 : BitVec 1 := BitVec.ofBool (i.addr_b == (5 : BitVec 4))
  let w40 : BitVec 13 × BitVec 13 × BitVec 13 := cal_row (BitVec.extractLsb' 65 13 s.base_q) (BitVec.extractLsb' 65 13 s.outer_q) (BitVec.extractLsb' 65 13 s.inner_q) s.depth_q w19 w38 w39 w22 w23 i.flip_mask w24
  let w41 : BitVec 1 := BitVec.ofBool (i.addr_a == (6 : BitVec 4))
  let w42 : BitVec 1 := BitVec.ofBool (i.addr_b == (6 : BitVec 4))
  let w43 : BitVec 13 × BitVec 13 × BitVec 13 := cal_row (BitVec.extractLsb' 78 13 s.base_q) (BitVec.extractLsb' 78 13 s.outer_q) (BitVec.extractLsb' 78 13 s.inner_q) s.depth_q w19 w41 w42 w22 w23 i.flip_mask w24
  let w44 : BitVec 1 := BitVec.ofBool (i.addr_a == (7 : BitVec 4))
  let w45 : BitVec 1 := BitVec.ofBool (i.addr_b == (7 : BitVec 4))
  let w46 : BitVec 13 × BitVec 13 × BitVec 13 := cal_row (BitVec.extractLsb' 91 13 s.base_q) (BitVec.extractLsb' 91 13 s.outer_q) (BitVec.extractLsb' 91 13 s.inner_q) s.depth_q w19 w44 w45 w22 w23 i.flip_mask w24
  let w47 : BitVec 1 := BitVec.ofBool (i.addr_a == (8 : BitVec 4))
  let w48 : BitVec 1 := BitVec.ofBool (i.addr_b == (8 : BitVec 4))
  let w49 : BitVec 13 × BitVec 13 × BitVec 13 := cal_row (BitVec.extractLsb' 104 13 s.base_q) (BitVec.extractLsb' 104 13 s.outer_q) (BitVec.extractLsb' 104 13 s.inner_q) s.depth_q w19 w47 w48 w22 w23 i.flip_mask w24
  let w50 : BitVec 1 := BitVec.ofBool (i.addr_a == (9 : BitVec 4))
  let w51 : BitVec 1 := BitVec.ofBool (i.addr_b == (9 : BitVec 4))
  let w52 : BitVec 13 × BitVec 13 × BitVec 13 := cal_row (BitVec.extractLsb' 117 13 s.base_q) (BitVec.extractLsb' 117 13 s.outer_q) (BitVec.extractLsb' 117 13 s.inner_q) s.depth_q w19 w50 w51 w22 w23 i.flip_mask w24
  let w53 : BitVec 1 := BitVec.ofBool (i.addr_a == (10 : BitVec 4))
  let w54 : BitVec 1 := BitVec.ofBool (i.addr_b == (10 : BitVec 4))
  let w55 : BitVec 13 × BitVec 13 × BitVec 13 := cal_row (BitVec.extractLsb' 130 13 s.base_q) (BitVec.extractLsb' 130 13 s.outer_q) (BitVec.extractLsb' 130 13 s.inner_q) s.depth_q w19 w53 w54 w22 w23 i.flip_mask w24
  let w56 : BitVec 1 := BitVec.ofBool (i.addr_a == (11 : BitVec 4))
  let w57 : BitVec 1 := BitVec.ofBool (i.addr_b == (11 : BitVec 4))
  let w58 : BitVec 13 × BitVec 13 × BitVec 13 := cal_row (BitVec.extractLsb' 143 13 s.base_q) (BitVec.extractLsb' 143 13 s.outer_q) (BitVec.extractLsb' 143 13 s.inner_q) s.depth_q w19 w56 w57 w22 w23 i.flip_mask w24
  let w59 : BitVec 1 := BitVec.ofBool (i.addr_a == (12 : BitVec 4))
  let w60 : BitVec 1 := BitVec.ofBool (i.addr_b == (12 : BitVec 4))
  let w61 : BitVec 13 × BitVec 13 × BitVec 13 := cal_row (BitVec.extractLsb' 156 13 s.base_q) (BitVec.extractLsb' 156 13 s.outer_q) (BitVec.extractLsb' 156 13 s.inner_q) s.depth_q w19 w59 w60 w22 w23 i.flip_mask w24
  let w62 : BitVec 1 := BitVec.ofBool (i.addr_a == (13 : BitVec 4))
  let w63 : BitVec 1 := BitVec.ofBool (i.addr_b == (13 : BitVec 4))
  let w64 : BitVec 13 × BitVec 13 × BitVec 13 := cal_row (BitVec.extractLsb' 169 13 s.base_q) (BitVec.extractLsb' 169 13 s.outer_q) (BitVec.extractLsb' 169 13 s.inner_q) s.depth_q w19 w62 w63 w22 w23 i.flip_mask w24
  let w65 : BitVec 1 := BitVec.ofBool (i.addr_a == (14 : BitVec 4))
  let w66 : BitVec 1 := BitVec.ofBool (i.addr_b == (14 : BitVec 4))
  let w67 : BitVec 13 × BitVec 13 × BitVec 13 := cal_row (BitVec.extractLsb' 182 13 s.base_q) (BitVec.extractLsb' 182 13 s.outer_q) (BitVec.extractLsb' 182 13 s.inner_q) s.depth_q w19 w65 w66 w22 w23 i.flip_mask w24
  let w68 : BitVec 1 := BitVec.ofBool (i.addr_a == (15 : BitVec 4))
  let w69 : BitVec 1 := BitVec.ofBool (i.addr_b == (15 : BitVec 4))
  let w70 : BitVec 13 × BitVec 13 × BitVec 13 := cal_row (BitVec.extractLsb' 195 13 s.base_q) (BitVec.extractLsb' 195 13 s.outer_q) (BitVec.extractLsb' 195 13 s.inner_q) s.depth_q w19 w68 w69 w22 w23 i.flip_mask w24
  let w71 : BitVec 208 := if i.rst = 1 then (0 : BitVec 208) else (w70.1 ++ w67.1 ++ w64.1 ++ w61.1 ++ w58.1 ++ w55.1 ++ w52.1 ++ w49.1 ++ w46.1 ++ w43.1 ++ w40.1 ++ w37.1 ++ w34.1 ++ w31.1 ++ w28.1 ++ w25.1)
  let w72 : BitVec 208 := if i.rst = 1 then (0 : BitVec 208) else (w70.2.1 ++ w67.2.1 ++ w64.2.1 ++ w61.2.1 ++ w58.2.1 ++ w55.2.1 ++ w52.2.1 ++ w49.2.1 ++ w46.2.1 ++ w43.2.1 ++ w40.2.1 ++ w37.2.1 ++ w34.2.1 ++ w31.2.1 ++ w28.2.1 ++ w25.2.1)
  let w73 : BitVec 208 := if i.rst = 1 then (0 : BitVec 208) else (w70.2.2 ++ w67.2.2 ++ w64.2.2 ++ w61.2.2 ++ w58.2.2 ++ w55.2.2 ++ w52.2.2 ++ w49.2.2 ++ w46.2.2 ++ w43.2.2 ++ w40.2.2 ++ w37.2.2 ++ w34.2.2 ++ w31.2.2 ++ w28.2.2 ++ w25.2.2)
  let w74 : BitVec 2 := if w18.1 = 1 then w17.2.1 else s.depth_q
  let w75 : BitVec 2 := if i.rst = 1 then (0 : BitVec 2) else w74
  ({base_q := w71, outer_q := w72, inner_q := w73, depth_q := w75, count_q := w18.2.2.2.1, head_q := w18.2.2.2.2.1, tail_q := w18.2.2.2.2.2.1}, {cmd_ready := w18.2.2.2.2.2.2, rsp_valid := w18.2.1, rsp_data := w18.2.2.1})

def calibration_vault := link cal_encode cal_decode cal_eval cal_queue cal_row

end Vault.Net
