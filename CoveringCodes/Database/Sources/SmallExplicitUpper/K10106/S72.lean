import Mathlib.Tactic.Sat.FromLRAT
import CoveringCodes.Database.ExplicitCode
import CoveringCodes.Database.Source
import CoveringCodes.Database.Sources.Trivial
import CoveringCodes.Database.Sources.SmallExplicitUpper.K10106.Base

/-!
# Slice 72 (fixed prefix (7, 2)) of the partitioned K_10(10,6) proof

Coordinate-partitioning prototype (scaling idea #1, docs/SCALING_IDEAS.md),
K=2 fixed positions (0..1). Codewords are grouped by how many of
those 2 positions they match the fixed prefix `(7, 2)` (m = 0..2);
group m's "far from c" constraint needs a pigeonhole subset size of
`(n-r)-m` over the remaining 8 positions. `group{m}Words` are
*filters* of the shared `K10106Base.fullCode`, not separate literal
lists, so "this slice's codeword came from the full list" is a one-line
`List.mem_filter` fact.
-/

namespace CoveringCodes
namespace Database
namespace K10106S72

open K10106Base

def matchCount (c : List Nat) : Nat :=
  (List.range 2).countP (fun p => c.getD p 0 == ([7, 2]).getD p 0)

def group0Words : List (List Nat) :=
  fullCode.filter (fun c => decide (matchCount c = 0))

theorem group0_mem_fullCode : ∀ c ∈ group0Words, c ∈ fullCode :=
  fun c hc => (List.mem_filter.mp hc).1

theorem group0_matchCount : ∀ c ∈ group0Words, matchCount c = 0 :=
  fun c hc => of_decide_eq_true (List.mem_filter.mp hc).2

def group1Words : List (List Nat) :=
  fullCode.filter (fun c => decide (matchCount c = 1))

theorem group1_mem_fullCode : ∀ c ∈ group1Words, c ∈ fullCode :=
  fun c hc => (List.mem_filter.mp hc).1

theorem group1_matchCount : ∀ c ∈ group1Words, matchCount c = 1 :=
  fun c hc => of_decide_eq_true (List.mem_filter.mp hc).2

def group2Words : List (List Nat) :=
  fullCode.filter (fun c => decide (matchCount c = 2))

theorem group2_mem_fullCode : ∀ c ∈ group2Words, c ∈ fullCode :=
  fun c hc => (List.mem_filter.mp hc).1

theorem group2_matchCount : ∀ c ∈ group2Words, matchCount c = 2 :=
  fun c hc => of_decide_eq_true (List.mem_filter.mp hc).2

open Lean Elab Term
open Mathlib.Tactic.Sat
open Std.Internal

private def readSourceRelativeFile (path : String) : TermElabM String := do
  let ctx ← readThe Lean.Core.Context
  let srcPath := System.FilePath.mk ctx.fileName
  let some srcDir := srcPath.parent
    | throwError "cannot compute parent directory of `{srcPath}`"
  IO.FS.readFile (srcDir / System.FilePath.mk path)

private def readLRATStringTermCore (stx : Term) : TermElabM String := do
  match stx with
  | `($s:str) => pure s.getString
  | `(include_str $path:term) =>
      match path with
      | `($s:str) => readSourceRelativeFile s.getString
      | _ => throwError "expected a string literal path in `include_str`"
  | _ => throwError "expected a string literal or `(include_str \"path\")`"

private def readLRATStringTerm (stx : Term) : TermElabM String := do
  match stx with
  | `(($inner:term)) => readLRATStringTermCore inner
  | _ => readLRATStringTermCore stx

private def addLRATCNFProof
    (formulaName proofName : Name)
    (cnf lrat : String) : TermElabM Unit := do
  let Parsec.ParseResult.success _ (_nvars, clauses) :=
      Parser.parseDimacs ⟨cnf, cnf.startPos⟩
    | throwError "parse CNF failed"
  if clauses.isEmpty then
    throwError "empty CNF"
  let formulaValue := buildConj clauses 0 clauses.size
  addDecl <| Declaration.defnDecl {
    name := formulaName
    levelParams := []
    type := Lean.mkConst ``Sat.Fmla
    value := formulaValue
    hints := ReducibilityHints.regular 0
    safety := DefinitionSafety.safe
  }
  let formula := Lean.mkConst formulaName
  let Parsec.ParseResult.success _ steps := Parser.parseLRAT ⟨lrat, lrat.startPos⟩
    | throwError "parse LRAT failed"
  let proof ← buildProof clauses formula formulaValue steps
  addDecl <| Declaration.thmDecl {
    name := proofName
    levelParams := []
    type := mkApp2 (Lean.mkConst ``Sat.Fmla.proof) formula (buildClause #[])
    value := proof
  }

elab "lrat_cnf_proof " fName:ident ppSpace pName:ident
    ppSpace cnf:term:max ppSpace lrat:term:max : command => do
  let formulaName := (← getCurrNamespace) ++ fName.1.getId
  let proofName := (← getCurrNamespace) ++ pName.1.getId
  Lean.Elab.Command.liftTermElabM do
    let cnf ← readLRATStringTerm cnf
    let lrat ← readLRATStringTerm lrat
    addLRATCNFProof formulaName proofName cnf lrat

set_option maxHeartbeats 0 in
lrat_cnf_proof coverFormula coverProof
  (include_str "../../../../../data/K10106/S72/cover.cnf")
  (include_str "../../../../../data/K10106/S72/cover.lrat")

open Mathlib.Tactic.Sat (buildConj buildClause)

/-- 0-indexed SAT variable for "free (sub-)position `j` has symbol `v`". -/
def satVar (j v : Nat) : Nat := j * 10 + v

def atLeastClause (j : Nat) : Sat.Clause :=
  (List.range 10).map (fun v => Sat.Literal.pos (satVar j v))

def atMostClauses (j : Nat) : Sat.Fmla :=
  (List.range 10).flatMap (fun v1 =>
    ((List.range 10).filter (v1 < ·)).map (fun v2 =>
      ([Sat.Literal.neg (satVar j v1), Sat.Literal.neg (satVar j v2)] : Sat.Clause)))

def oneHotClauses : Sat.Fmla :=
  (List.range 8).flatMap (fun j => atLeastClause j :: atMostClauses j)

/-- `combinations l k` = all size-`k` sublists of `l`, in the same
lexicographic order as Python's `itertools.combinations`. -/
def combinations : List Nat → Nat → List (List Nat)
  | _, 0 => [[]]
  | [], _ + 1 => []
  | x :: xs, k + 1 => (combinations xs k).map (x :: ·) ++ combinations xs (k + 1)

def group0FarClauses (c : List Nat) : Sat.Fmla :=
  (combinations (List.range 8) 4).map (fun T =>
    (T.map (fun j => Sat.Literal.neg (satVar j (c.getD (j + 2) 0))) : Sat.Clause))

def group0CodeClauses : Sat.Fmla := group0Words.flatMap group0FarClauses

def group1FarClauses (c : List Nat) : Sat.Fmla :=
  (combinations (List.range 8) 3).map (fun T =>
    (T.map (fun j => Sat.Literal.neg (satVar j (c.getD (j + 2) 0))) : Sat.Clause))

def group1CodeClauses : Sat.Fmla := group1Words.flatMap group1FarClauses

def group2FarClauses (c : List Nat) : Sat.Fmla :=
  (combinations (List.range 8) 2).map (fun T =>
    (T.map (fun j => Sat.Literal.neg (satVar j (c.getD (j + 2) 0))) : Sat.Clause))

def group2CodeClauses : Sat.Fmla := group2Words.flatMap group2FarClauses

def directFormula : Sat.Fmla := oneHotClauses ++ group0CodeClauses ++ group1CodeClauses ++ group2CodeClauses

set_option maxHeartbeats 0 in
set_option maxRecDepth 1000000 in
theorem coverFormula_eq_direct :
    coverFormula = directFormula := by
  have h0 : coverFormula.take 368 = oneHotClauses := by rfl
  have h1 : (coverFormula.drop 368).take 45640 = group0CodeClauses := by rfl
  have h2 : ((coverFormula.drop 368).drop 45640).take 7840 = group1CodeClauses := by rfl
  have hlast : (((coverFormula.drop 368).drop 45640).drop 7840) = group2CodeClauses := by rfl
  have htd2 := List.take_append_drop 7840 ((coverFormula.drop 368).drop 45640)
  rw [h2, hlast] at htd2
  have hc2 : ((coverFormula.drop 368).drop 45640) = group1CodeClauses ++ group2CodeClauses := htd2.symm
  have htd1 := List.take_append_drop 45640 (coverFormula.drop 368)
  rw [h1, hc2] at htd1
  have hc1 : (coverFormula.drop 368) = group0CodeClauses ++ group1CodeClauses ++ group2CodeClauses := htd1.symm
  have htd0 := List.take_append_drop 368 coverFormula
  rw [h0, hc1] at htd0
  have hc0 : coverFormula = oneHotClauses ++ group0CodeClauses ++ group1CodeClauses ++ group2CodeClauses := htd0.symm
  exact hc0

/-- Total Nat-valued accessor for a `QaryWord`'s symbol at global position
`j` (`0` out of range). -/
def xVal (x : QaryWord 10 10) (j : Nat) : Nat :=
  if h : j < 10 then (x ⟨j, h⟩).val else 0

theorem xVal_lt (x : QaryWord 10 10) (j : Nat) (hj : j < 10) : xVal x j < 10 := by
  unfold xVal
  split
  · exact (x _).isLt
  · omega

/-- The natural `Sat.Valuation` for this slice: SAT variable `idx` is "on"
iff the *global* position `idx / 10 % 8 + 2` of `x` carries
symbol `idx % 10`. -/
def qaryWordValuation (x : QaryWord 10 10) : Sat.Valuation :=
  fun idx => xVal x (idx / 10 % 8 + 2) = idx % 10

theorem qaryWordValuation_satVar (x : QaryWord 10 10) (j v : Nat)
    (hj : j < 8) (hv : v < 10) :
    qaryWordValuation x (satVar j v) ↔ xVal x (j + 2) = v := by
  have hj' : (j * 10 + v) / 10 % 8 = j := by omega
  have hv' : (j * 10 + v) % 10 = v := by omega
  show xVal x ((j * 10 + v) / 10 % 8 + 2) = (j * 10 + v) % 10 ↔
      xVal x (j + 2) = v
  rw [hj', hv']

theorem satisfies_atLeastClause (x : QaryWord 10 10) (j : Nat) (hj : j < 8) :
    (qaryWordValuation x).satisfies (atLeastClause j) := by
  have hlt : xVal x (j + 2) < 10 := xVal_lt x (j + 2) (by omega)
  show (qaryWordValuation x).neg (Sat.Literal.pos (satVar j 0)) →
       (qaryWordValuation x).neg (Sat.Literal.pos (satVar j 1)) →
       (qaryWordValuation x).neg (Sat.Literal.pos (satVar j 2)) →
       (qaryWordValuation x).neg (Sat.Literal.pos (satVar j 3)) →
       (qaryWordValuation x).neg (Sat.Literal.pos (satVar j 4)) →
       (qaryWordValuation x).neg (Sat.Literal.pos (satVar j 5)) →
       (qaryWordValuation x).neg (Sat.Literal.pos (satVar j 6)) →
       (qaryWordValuation x).neg (Sat.Literal.pos (satVar j 7)) →
       (qaryWordValuation x).neg (Sat.Literal.pos (satVar j 8)) →
       (qaryWordValuation x).neg (Sat.Literal.pos (satVar j 9)) →
       False
  simp only [Sat.Valuation.neg, qaryWordValuation_satVar x j 0 hj (by omega),
    qaryWordValuation_satVar x j 1 hj (by omega),
    qaryWordValuation_satVar x j 2 hj (by omega),
    qaryWordValuation_satVar x j 3 hj (by omega),
    qaryWordValuation_satVar x j 4 hj (by omega),
    qaryWordValuation_satVar x j 5 hj (by omega),
    qaryWordValuation_satVar x j 6 hj (by omega),
    qaryWordValuation_satVar x j 7 hj (by omega),
    qaryWordValuation_satVar x j 8 hj (by omega),
    qaryWordValuation_satVar x j 9 hj (by omega)]
  omega

theorem satisfies_atMostPair (x : QaryWord 10 10) (j v1 v2 : Nat) (hj : j < 8)
    (hv1 : v1 < 10) (hv2 : v2 < 10) (hne : v1 ≠ v2) :
    (qaryWordValuation x).satisfies
      ([Sat.Literal.neg (satVar j v1), Sat.Literal.neg (satVar j v2)] : Sat.Clause) := by
  show (qaryWordValuation x).neg (Sat.Literal.neg (satVar j v1)) →
       (qaryWordValuation x).neg (Sat.Literal.neg (satVar j v2)) → False
  simp only [Sat.Valuation.neg, qaryWordValuation_satVar x j v1 hj hv1,
    qaryWordValuation_satVar x j v2 hj hv2]
  omega

theorem satisfies_atMostClauses (x : QaryWord 10 10) (j : Nat) (hj : j < 8)
    (clause : Sat.Clause) (hmem : clause ∈ atMostClauses j) :
    (qaryWordValuation x).satisfies clause := by
  unfold atMostClauses at hmem
  obtain ⟨v1, hv1r, hclause⟩ := List.mem_flatMap.mp hmem
  obtain ⟨v2, hv2f, rfl⟩ := List.mem_map.mp hclause
  obtain ⟨hv2r, hlt⟩ := List.mem_filter.mp hv2f
  have hv1 : v1 < 10 := List.mem_range.mp hv1r
  have hv2 : v2 < 10 := List.mem_range.mp hv2r
  have hlt' : v1 < v2 := by simpa using hlt
  exact satisfies_atMostPair x j v1 v2 hj hv1 hv2 hlt'.ne

theorem satisfies_oneHotClauses (x : QaryWord 10 10) (clause : Sat.Clause)
    (hmem : clause ∈ oneHotClauses) :
    (qaryWordValuation x).satisfies clause := by
  unfold oneHotClauses at hmem
  obtain ⟨j, hjr, hclause⟩ := List.mem_flatMap.mp hmem
  have hj : j < 8 := List.mem_range.mp hjr
  rcases List.mem_cons.mp hclause with rfl | hclause'
  · exact satisfies_atLeastClause x j hj
  · exact satisfies_atMostClauses x j hj clause hclause'

theorem combinations_sublist :
    ∀ (l : List Nat) (k : Nat) (T : List Nat), T ∈ combinations l k →
      List.Sublist T l ∧ T.length = k := by
  intro l
  induction l with
  | nil =>
      intro k T hT
      cases k with
      | zero => simp only [combinations, List.mem_singleton] at hT; subst hT; exact ⟨.slnil, rfl⟩
      | succ k => simp [combinations] at hT
  | cons a as ih =>
      intro k T hT
      cases k with
      | zero => simp only [combinations, List.mem_singleton] at hT; subst hT
                exact ⟨List.nil_sublist _, rfl⟩
      | succ k =>
        rw [combinations] at hT
        rcases List.mem_append.mp hT with h1 | h2
        · obtain ⟨T', hT', rfl⟩ := List.mem_map.mp h1
          obtain ⟨hsub, hlen⟩ := ih k T' hT'
          exact ⟨(List.Sublist.cons_cons a hsub), by simpa using hlen⟩
        · obtain ⟨hsub, hlen⟩ := ih (k + 1) T h2
          exact ⟨(List.Sublist.cons a hsub), hlen⟩

theorem length_filter_add_filter_not (p : Nat → Bool) (l : List Nat) :
    (l.filter p).length + (l.filter (fun x => !p x)).length = l.length := by
  induction l with
  | nil => rfl
  | cons a l ih =>
      simp only [List.filter_cons, List.length_cons]
      by_cases h : p a = true <;> simp [h, ← ih] <;> omega

/-- Pigeonhole: if `f` and `g` disagree in at least `threshold` of the
`8` free positions, every size-`size` subset of positions contains a
disagreement -- *provided* `size` is large enough that `threshold` many
disagreements can't all miss a `size`-subset (`8 - size < threshold`,
checked at each call site via `omega` on concrete literals). -/
theorem exists_disagree_of_far (f g : Nat → Nat) (threshold size : Nat)
    (hfar : threshold ≤ ((List.range 8).filter (fun j => decide (f j ≠ g j))).length)
    (hthreshold : 8 - size < threshold) :
    ∀ T ∈ combinations (List.range 8) size, ∃ j ∈ T, f j ≠ g j := by
  intro T hT
  by_contra hno
  push_neg at hno
  obtain ⟨hsub, hlen⟩ := combinations_sublist (List.range 8) size T hT
  set p : Nat → Bool := fun j => decide (f j ≠ g j) with hp
  have hTfilter : T.filter (fun j => !p j) = T := by
    apply List.filter_eq_self.mpr
    intro j hj
    simp only [hp, Bool.not_eq_true', decide_eq_false_iff_not, not_not]
    exact hno j hj
  have hTsub' : List.Sublist (T.filter (fun j => !p j)) ((List.range 8).filter (fun j => !p j)) :=
    List.Sublist.filter _ hsub
  rw [hTfilter] at hTsub'
  have hlen' : T.length ≤ ((List.range 8).filter (fun j => !p j)).length := hTsub'.length_le
  have hpart := length_filter_add_filter_not p (List.range 8)
  simp only [List.length_range] at hpart
  omega

theorem satisfies_of_neg_mem {v : Sat.Valuation} :
    ∀ (c : List Sat.Literal) {i}, Sat.Literal.neg i ∈ c → ¬ v i → v.satisfies c
  | l :: c, i, hmem, hv => by
      rcases List.mem_cons.mp hmem with rfl | hmem'
      · exact fun hVi => absurd hVi hv
      · exact fun _ => satisfies_of_neg_mem c hmem' hv

theorem satisfies_farClauseOne (x : QaryWord 10 10) (c : List Nat) (T : List Nat)
    (hTN : ∀ j ∈ T, j < 8) (hcQ : ∀ j, c.getD (j + 2) 0 < 10)
    (hex : ∃ j ∈ T, xVal x (j + 2) ≠ c.getD (j + 2) 0) :
    (qaryWordValuation x).satisfies
      (T.map (fun j => Sat.Literal.neg (satVar j (c.getD (j + 2) 0))) : Sat.Clause) := by
  obtain ⟨j, hjT, hne⟩ := hex
  refine satisfies_of_neg_mem _ (List.mem_map.mpr ⟨j, hjT, rfl⟩) ?_
  rw [qaryWordValuation_satVar x j (c.getD (j + 2) 0) (hTN j hjT) (hcQ j)]
  exact hne

theorem satisfies_farClauses (x : QaryWord 10 10) (threshold size : Nat)
    (hthreshold : 8 - size < threshold)
    (c : List Nat) (hcQ : ∀ j, c.getD (j + 2) 0 < 10)
    (hfar : threshold ≤ ((List.range 8).filter
      (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length)
    (clause : Sat.Clause)
    (hmem : clause ∈ (combinations (List.range 8) size).map (fun T =>
      (T.map (fun j => Sat.Literal.neg (satVar j (c.getD (j + 2) 0))) : Sat.Clause))) :
    (qaryWordValuation x).satisfies clause := by
  obtain ⟨T, hT, rfl⟩ := List.mem_map.mp hmem
  have hTN : ∀ j ∈ T, j < 8 := fun j hj =>
    List.mem_range.mp ((combinations_sublist _ _ _ hT).1.subset hj)
  exact satisfies_farClauseOne x c T hTN hcQ
    (exists_disagree_of_far (fun j => xVal x (j + 2)) (fun j => c.getD (j + 2) 0)
      threshold size hfar hthreshold T hT)

theorem satisfies_group0CodeClauses (x : QaryWord 10 10)
    (hcQ : ∀ c ∈ group0Words, ∀ j, c.getD j 0 < 10)
    (hfar : ∀ c ∈ group0Words,
      5 ≤ ((List.range 8).filter
        (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length)
    (clause : Sat.Clause) (hmem : clause ∈ group0CodeClauses) :
    (qaryWordValuation x).satisfies clause := by
  unfold group0CodeClauses group0FarClauses at hmem
  obtain ⟨c, hcMem, hclause⟩ := List.mem_flatMap.mp hmem
  exact satisfies_farClauses x 5 4 (by omega) c (fun j => hcQ c hcMem (j + 2)) (hfar c hcMem) clause hclause

theorem satisfies_group1CodeClauses (x : QaryWord 10 10)
    (hcQ : ∀ c ∈ group1Words, ∀ j, c.getD j 0 < 10)
    (hfar : ∀ c ∈ group1Words,
      6 ≤ ((List.range 8).filter
        (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length)
    (clause : Sat.Clause) (hmem : clause ∈ group1CodeClauses) :
    (qaryWordValuation x).satisfies clause := by
  unfold group1CodeClauses group1FarClauses at hmem
  obtain ⟨c, hcMem, hclause⟩ := List.mem_flatMap.mp hmem
  exact satisfies_farClauses x 6 3 (by omega) c (fun j => hcQ c hcMem (j + 2)) (hfar c hcMem) clause hclause

theorem satisfies_group2CodeClauses (x : QaryWord 10 10)
    (hcQ : ∀ c ∈ group2Words, ∀ j, c.getD j 0 < 10)
    (hfar : ∀ c ∈ group2Words,
      7 ≤ ((List.range 8).filter
        (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length)
    (clause : Sat.Clause) (hmem : clause ∈ group2CodeClauses) :
    (qaryWordValuation x).satisfies clause := by
  unfold group2CodeClauses group2FarClauses at hmem
  obtain ⟨c, hcMem, hclause⟩ := List.mem_flatMap.mp hmem
  exact satisfies_farClauses x 7 2 (by omega) c (fun j => hcQ c hcMem (j + 2)) (hfar c hcMem) clause hclause

/-- The (K+1)-way disjunction this slice's LRAT certificate rules out the
negation of: for fixed prefix `(7, 2)`, some codeword in one of the active
match-count groups is within the group's Hamming-distance threshold. -/
theorem covers_slice
    (hcQ0 : ∀ c ∈ group0Words, ∀ j, c.getD j 0 < 10)
    (hcQ1 : ∀ c ∈ group1Words, ∀ j, c.getD j 0 < 10)
    (hcQ2 : ∀ c ∈ group2Words, ∀ j, c.getD j 0 < 10)
    (x : QaryWord 10 10) (hx0 : xVal x 0 = 7) (hx1 : xVal x 1 = 2) :
    (∃ c ∈ group0Words, ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 4) ∨
    (∃ c ∈ group1Words, ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 5) ∨
    (∃ c ∈ group2Words, ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 6) := by
  by_contra hno
  push_neg at hno
  obtain ⟨hno0, hno1, hno2⟩ := hno
  have hsat : (qaryWordValuation x).satisfies_fmla directFormula := by
    refine ⟨fun clause hmem => ?_⟩
    simp only [directFormula, List.mem_append, or_assoc] at hmem
    rcases hmem with h1 | hg0 | hg1 | hg2
    · exact satisfies_oneHotClauses x clause h1
    · exact satisfies_group0CodeClauses x hcQ0 (fun c hc => by have := hno0 c hc; omega) clause hg0
    · exact satisfies_group1CodeClauses x hcQ1 (fun c hc => by have := hno1 c hc; omega) clause hg1
    · exact satisfies_group2CodeClauses x hcQ2 (fun c hc => by have := hno2 c hc; omega) clause hg2
  rw [← coverFormula_eq_direct] at hsat
  exact coverProof (qaryWordValuation x) hsat

end K10106S72
end Database
end CoveringCodes
