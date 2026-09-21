#!/usr/bin/env python3
"""
Generalized SAT-UNSAT+LRAT "coordinate partitioning" generator for large
covering-code cells (scaling idea #1, docs/SCALING_IDEAS.md).

Instead of one monolithic SAT-UNSAT+LRAT proof over the whole q^n space,
this fixes the first K coordinates to every possible combination of values
(q^K slices total) and proves each slice independently. Within a slice, a
codeword's guaranteed disagreement count from the K fixed positions is
`K - m`, where `m` is how many of the K fixed positions the codeword
matches (m = 0..K); the remaining "far" constraint on the other n-K
positions needs a pigeonhole subset size of `(n - r) - m`.

K=1 reduces exactly to the K_10(9,5) prototype (agree/disagree groups).
K=2 (or higher) is the same construction with more groups.

NOTE: this generator currently assumes every group m = 0..K has subset size
`(n - r) - m >= 1` ("active"). None of the four cells this was built for
(K_6(10,4), K_9(10,5), K_8(10,5), K_10(10,6), all at their chosen K) hit a
"vacuous" group (size <= 0), so that case is deliberately unimplemented --
gen_slice_cnf/gen_slice_lean/gen_combine raise if it comes up, rather than
silently emitting a wrong proof.

Usage (see bottom of file / run with --help):
    python3 partition_gen.py \
        --q 9 --n 10 --r 5 --M 3393 --K 2 \
        --codefile /path/to/code.txt \
        --outdir /path/to/proto_clone \
        --prefix Partition9105

Produces, under outdir/CoveringCodes/Database/Sources/SmallExplicitUpper/:
    {prefix}Base.lean
    {prefix}S{idx}.lean       (one per slice, idx = 0 .. q^K - 1)
    {prefix}Combine.lean
and under outdir/data/{prefix}S{idx}/: cover.cnf, cover.lrat
"""
import argparse
import itertools
import os
import subprocess
import time

CADICAL = "/home/coder/.elan/toolchains/leanprover--lean4---v4.30.0-rc2/bin/cadical"


def load_code(codefile):
    return [tuple(int(c, 36) for c in line) for line in open(codefile).read().split()]


def slice_index(vs, q):
    idx = 0
    for v in vs:
        idx = idx * q + v
    return idx


def slice_tuple(idx, q, K):
    vs = []
    for _ in range(K):
        vs.append(idx % q)
        idx //= q
    return tuple(reversed(vs))


def match_count(c, vs, K):
    return sum(1 for p in range(K) if c[p] == vs[p])


def group_codewords(words, vs, K):
    """Group codewords by prefix match count against `vs`. Stored *stripped*
    (tail from position K onward) since that's all the CNF encoding below
    needs -- the Lean side re-derives its own grouping from `fullCode`
    (untouched, full-length codewords) via `matchCount`/`decide`, so the two
    representations never need to share the stripped/unstripped choice."""
    groups = {m: [] for m in range(K + 1)}
    for c in words:
        groups[match_count(c, vs, K)].append(c[K:])
    return groups


# ---------------------------------------------------------------------------
# 1) Per-slice CNF/LRAT (via cadical)
# ---------------------------------------------------------------------------

def gen_slice_cnf(q, n, r, words, K, vs, out_dir):
    os.makedirs(out_dir, exist_ok=True)
    nsub = n - K

    def var(j, v):
        return j * q + v + 1

    groups = group_codewords(words, vs, K)
    clauses = []
    onehot_count_start = len(clauses)
    for j in range(nsub):
        clauses.append([var(j, v) for v in range(q)])
        for v1, v2 in itertools.combinations(range(q), 2):
            clauses.append([-var(j, v1), -var(j, v2)])
    onehot_count = len(clauses) - onehot_count_start

    group_counts = {}
    for m in range(K + 1):
        size = (n - r) - m
        if size < 1:
            raise NotImplementedError(
                f"vacuous group m={m} (size={size}) -- not supported yet")
        start = len(clauses)
        for c in groups[m]:
            for T in itertools.combinations(range(nsub), size):
                clauses.append([-var(j, c[j]) for j in T])
        group_counts[m] = len(clauses) - start

    cnf_path = f"{out_dir}/cover.cnf"
    lrat_path = f"{out_dir}/cover.lrat"
    with open(cnf_path, "w") as f:
        f.write(f"p cnf {nsub*q} {len(clauses)}\n")
        for cl in clauses:
            f.write(" ".join(map(str, cl)) + " 0\n")
    t0 = time.time()
    proc = subprocess.run([CADICAL, "--lrat=true", "--no-binary", cnf_path, lrat_path],
                           capture_output=True, text=True, timeout=3600)
    dt = time.time() - t0
    unsat = "s UNSATISFIABLE" in proc.stdout
    lrat_lines = sum(1 for _ in open(lrat_path)) if os.path.exists(lrat_path) else -1
    return dict(nsub=nsub, onehot_count=onehot_count, group_counts=group_counts,
                group_sizes={m: (n - r) - m for m in range(K + 1)},
                total_clauses=len(clauses), unsat=unsat, time=dt, lrat_lines=lrat_lines,
                groups=groups)


# ---------------------------------------------------------------------------
# 2) {prefix}Base.lean -- the shared full codeword list
# ---------------------------------------------------------------------------

BASE_TEMPLATE = r"""import CoveringCodes.Database.ExplicitCode
import CoveringCodes.Database.Source

/-!
# Shared codeword list for the partitioned K___Q__(__N__,__R__) proof (M=__M__)

Coordinate-partitioning prototype (scaling idea #1, docs/SCALING_IDEAS.md).
Every slice's `group{m}Words` are *filters* of `fullCode`, not separate
literal lists, so "this slice's codeword came from the full list" is a
one-line `List.mem_filter` fact, and every slice/leaf sees the exact same
codewords (no risk of divergent per-slice copies).
-/

set_option maxRecDepth 100000
set_option maxHeartbeats 0

namespace CoveringCodes
namespace Database
namespace __PREFIX__Base

def fullCode : List (List Nat) :=
  [__CODEROWS__]

theorem getD_lt_of_forall_mem_lt {c : List Nat} (h : ∀ d ∈ c, d < __Q__) :
    ∀ j, c.getD j 0 < __Q__ := by
  induction c with
  | nil => intro j; simp [List.getD]
  | cons a as ih =>
      intro j
      cases j with
      | zero => simpa using h a (List.mem_cons_self ..)
      | succ j =>
          rw [List.getD_cons_succ]
          exact ih (fun d hd => h d (List.mem_cons_of_mem _ hd)) j

set_option maxRecDepth 100000 in
set_option maxHeartbeats 0 in
theorem code_entries_ltQ : ∀ c ∈ fullCode, ∀ d ∈ c, d < __Q__ := by decide

set_option maxRecDepth 100000 in
set_option maxHeartbeats 0 in
theorem code_length : fullCode.length = __M__ := by decide

end __PREFIX__Base
end Database
end CoveringCodes
"""


def gen_base(q, n, r, M, words, prefix, out_path):
    rows = ",\n    ".join("[" + ", ".join(str(x) for x in w) + "]" for w in words)
    text = BASE_TEMPLATE
    for k, v in {"__Q__": str(q), "__N__": str(n), "__R__": str(r), "__M__": str(M),
                 "__PREFIX__": prefix, "__CODEROWS__": rows}.items():
        text = text.replace(k, v)
    with open(out_path, "w") as f:
        f.write(text)
    return len(text)


# ---------------------------------------------------------------------------
# 3) Per-slice Lean file (K+1 groups)
# ---------------------------------------------------------------------------

SLICE_TEMPLATE = r"""import Mathlib.Tactic.Sat.FromLRAT
import CoveringCodes.Database.ExplicitCode
import CoveringCodes.Database.Source
import CoveringCodes.Database.Sources.Trivial
import CoveringCodes.Database.Sources.SmallExplicitUpper.__PREFIX__.Base

/-!
# Slice __IDX__ (fixed prefix __VS__) of the partitioned K___Q__(__N__,__R__) proof

Coordinate-partitioning prototype (scaling idea #1, docs/SCALING_IDEAS.md),
K=__K__ fixed positions (0..__KM1__). Codewords are grouped by how many of
those __K__ positions they match the fixed prefix `__VS__` (m = 0..__K__);
group m's "far from c" constraint needs a pigeonhole subset size of
`(n-r)-m` over the remaining __NSUB__ positions. `group{m}Words` are
*filters* of the shared `__PREFIX__Base.fullCode`, not separate literal
lists, so "this slice's codeword came from the full list" is a one-line
`List.mem_filter` fact.
-/

namespace CoveringCodes
namespace Database
namespace __NS__

open __PREFIX__Base

def matchCount (c : List Nat) : Nat :=
  (List.range __K__).countP (fun p => c.getD p 0 == (__VSLIST__).getD p 0)

__GROUP_DEFS__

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
  (include_str "__DATADIR__/cover.cnf")
  (include_str "__DATADIR__/cover.lrat")

open Mathlib.Tactic.Sat (buildConj buildClause)

/-- 0-indexed SAT variable for "free (sub-)position `j` has symbol `v`". -/
def satVar (j v : Nat) : Nat := j * __Q__ + v

def atLeastClause (j : Nat) : Sat.Clause :=
  (List.range __Q__).map (fun v => Sat.Literal.pos (satVar j v))

def atMostClauses (j : Nat) : Sat.Fmla :=
  (List.range __Q__).flatMap (fun v1 =>
    ((List.range __Q__).filter (v1 < ·)).map (fun v2 =>
      ([Sat.Literal.neg (satVar j v1), Sat.Literal.neg (satVar j v2)] : Sat.Clause)))

def oneHotClauses : Sat.Fmla :=
  (List.range __NSUB__).flatMap (fun j => atLeastClause j :: atMostClauses j)

/-- `combinations l k` = all size-`k` sublists of `l`, in the same
lexicographic order as Python's `itertools.combinations`. -/
def combinations : List Nat → Nat → List (List Nat)
  | _, 0 => [[]]
  | [], _ + 1 => []
  | x :: xs, k + 1 => (combinations xs k).map (x :: ·) ++ combinations xs (k + 1)

__FAR_CLAUSES_DEFS__

def directFormula : Sat.Fmla := oneHotClauses ++ __APPEND_CHAIN__

set_option maxHeartbeats 0 in
set_option maxRecDepth 1000000 in
theorem coverFormula_eq_direct :
    coverFormula = directFormula := by
__EQ_PROOF__

/-- Total Nat-valued accessor for a `QaryWord`'s symbol at global position
`j` (`0` out of range). -/
def xVal (x : QaryWord __Q__ __N__) (j : Nat) : Nat :=
  if h : j < __N__ then (x ⟨j, h⟩).val else 0

theorem xVal_lt (x : QaryWord __Q__ __N__) (j : Nat) (hj : j < __N__) : xVal x j < __Q__ := by
  unfold xVal
  split
  · exact (x _).isLt
  · omega

/-- The natural `Sat.Valuation` for this slice: SAT variable `idx` is "on"
iff the *global* position `idx / __Q__ % __NSUB__ + __K__` of `x` carries
symbol `idx % __Q__`. -/
def qaryWordValuation (x : QaryWord __Q__ __N__) : Sat.Valuation :=
  fun idx => xVal x (idx / __Q__ % __NSUB__ + __K__) = idx % __Q__

theorem qaryWordValuation_satVar (x : QaryWord __Q__ __N__) (j v : Nat)
    (hj : j < __NSUB__) (hv : v < __Q__) :
    qaryWordValuation x (satVar j v) ↔ xVal x (j + __K__) = v := by
  have hj' : (j * __Q__ + v) / __Q__ % __NSUB__ = j := by omega
  have hv' : (j * __Q__ + v) % __Q__ = v := by omega
  show xVal x ((j * __Q__ + v) / __Q__ % __NSUB__ + __K__) = (j * __Q__ + v) % __Q__ ↔
      xVal x (j + __K__) = v
  rw [hj', hv']

theorem satisfies_atLeastClause (x : QaryWord __Q__ __N__) (j : Nat) (hj : j < __NSUB__) :
    (qaryWordValuation x).satisfies (atLeastClause j) := by
  have hlt : xVal x (j + __K__) < __Q__ := xVal_lt x (j + __K__) (by omega)
  show __ATLEAST_SHOW__
  simp only [Sat.Valuation.neg, __ATLEAST_SIMP__]
  omega

theorem satisfies_atMostPair (x : QaryWord __Q__ __N__) (j v1 v2 : Nat) (hj : j < __NSUB__)
    (hv1 : v1 < __Q__) (hv2 : v2 < __Q__) (hne : v1 ≠ v2) :
    (qaryWordValuation x).satisfies
      ([Sat.Literal.neg (satVar j v1), Sat.Literal.neg (satVar j v2)] : Sat.Clause) := by
  show (qaryWordValuation x).neg (Sat.Literal.neg (satVar j v1)) →
       (qaryWordValuation x).neg (Sat.Literal.neg (satVar j v2)) → False
  simp only [Sat.Valuation.neg, qaryWordValuation_satVar x j v1 hj hv1,
    qaryWordValuation_satVar x j v2 hj hv2]
  omega

theorem satisfies_atMostClauses (x : QaryWord __Q__ __N__) (j : Nat) (hj : j < __NSUB__)
    (clause : Sat.Clause) (hmem : clause ∈ atMostClauses j) :
    (qaryWordValuation x).satisfies clause := by
  unfold atMostClauses at hmem
  obtain ⟨v1, hv1r, hclause⟩ := List.mem_flatMap.mp hmem
  obtain ⟨v2, hv2f, rfl⟩ := List.mem_map.mp hclause
  obtain ⟨hv2r, hlt⟩ := List.mem_filter.mp hv2f
  have hv1 : v1 < __Q__ := List.mem_range.mp hv1r
  have hv2 : v2 < __Q__ := List.mem_range.mp hv2r
  have hlt' : v1 < v2 := by simpa using hlt
  exact satisfies_atMostPair x j v1 v2 hj hv1 hv2 hlt'.ne

theorem satisfies_oneHotClauses (x : QaryWord __Q__ __N__) (clause : Sat.Clause)
    (hmem : clause ∈ oneHotClauses) :
    (qaryWordValuation x).satisfies clause := by
  unfold oneHotClauses at hmem
  obtain ⟨j, hjr, hclause⟩ := List.mem_flatMap.mp hmem
  have hj : j < __NSUB__ := List.mem_range.mp hjr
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
`__NSUB__` free positions, every size-`size` subset of positions contains a
disagreement -- *provided* `size` is large enough that `threshold` many
disagreements can't all miss a `size`-subset (`__NSUB__ - size < threshold`,
checked at each call site via `omega` on concrete literals). -/
theorem exists_disagree_of_far (f g : Nat → Nat) (threshold size : Nat)
    (hfar : threshold ≤ ((List.range __NSUB__).filter (fun j => decide (f j ≠ g j))).length)
    (hthreshold : __NSUB__ - size < threshold) :
    ∀ T ∈ combinations (List.range __NSUB__) size, ∃ j ∈ T, f j ≠ g j := by
  intro T hT
  by_contra hno
  push_neg at hno
  obtain ⟨hsub, hlen⟩ := combinations_sublist (List.range __NSUB__) size T hT
  set p : Nat → Bool := fun j => decide (f j ≠ g j) with hp
  have hTfilter : T.filter (fun j => !p j) = T := by
    apply List.filter_eq_self.mpr
    intro j hj
    simp only [hp, Bool.not_eq_true', decide_eq_false_iff_not, not_not]
    exact hno j hj
  have hTsub' : List.Sublist (T.filter (fun j => !p j)) ((List.range __NSUB__).filter (fun j => !p j)) :=
    List.Sublist.filter _ hsub
  rw [hTfilter] at hTsub'
  have hlen' : T.length ≤ ((List.range __NSUB__).filter (fun j => !p j)).length := hTsub'.length_le
  have hpart := length_filter_add_filter_not p (List.range __NSUB__)
  simp only [List.length_range] at hpart
  omega

theorem satisfies_of_neg_mem {v : Sat.Valuation} :
    ∀ (c : List Sat.Literal) {i}, Sat.Literal.neg i ∈ c → ¬ v i → v.satisfies c
  | l :: c, i, hmem, hv => by
      rcases List.mem_cons.mp hmem with rfl | hmem'
      · exact fun hVi => absurd hVi hv
      · exact fun _ => satisfies_of_neg_mem c hmem' hv

theorem satisfies_farClauseOne (x : QaryWord __Q__ __N__) (c : List Nat) (T : List Nat)
    (hTN : ∀ j ∈ T, j < __NSUB__) (hcQ : ∀ j, c.getD (j + __K__) 0 < __Q__)
    (hex : ∃ j ∈ T, xVal x (j + __K__) ≠ c.getD (j + __K__) 0) :
    (qaryWordValuation x).satisfies
      (T.map (fun j => Sat.Literal.neg (satVar j (c.getD (j + __K__) 0))) : Sat.Clause) := by
  obtain ⟨j, hjT, hne⟩ := hex
  refine satisfies_of_neg_mem _ (List.mem_map.mpr ⟨j, hjT, rfl⟩) ?_
  rw [qaryWordValuation_satVar x j (c.getD (j + __K__) 0) (hTN j hjT) (hcQ j)]
  exact hne

theorem satisfies_farClauses (x : QaryWord __Q__ __N__) (threshold size : Nat)
    (hthreshold : __NSUB__ - size < threshold)
    (c : List Nat) (hcQ : ∀ j, c.getD (j + __K__) 0 < __Q__)
    (hfar : threshold ≤ ((List.range __NSUB__).filter
      (fun j => decide (xVal x (j + __K__) ≠ c.getD (j + __K__) 0))).length)
    (clause : Sat.Clause)
    (hmem : clause ∈ (combinations (List.range __NSUB__) size).map (fun T =>
      (T.map (fun j => Sat.Literal.neg (satVar j (c.getD (j + __K__) 0))) : Sat.Clause))) :
    (qaryWordValuation x).satisfies clause := by
  obtain ⟨T, hT, rfl⟩ := List.mem_map.mp hmem
  have hTN : ∀ j ∈ T, j < __NSUB__ := fun j hj =>
    List.mem_range.mp ((combinations_sublist _ _ _ hT).1.subset hj)
  exact satisfies_farClauseOne x c T hTN hcQ
    (exists_disagree_of_far (fun j => xVal x (j + __K__)) (fun j => c.getD (j + __K__) 0)
      threshold size hfar hthreshold T hT)

__GROUP_SATISFIES__

/-- The (K+1)-way disjunction this slice's LRAT certificate rules out the
negation of: for fixed prefix `__VS__`, some codeword in one of the active
match-count groups is within the group's Hamming-distance threshold. -/
theorem covers_slice
__COVERS_SLICE_HYPS__
    (x : QaryWord __Q__ __N__) __HX0_HYPS__ :
__COVERS_SLICE_GOAL__ := by
  by_contra hno
  push_neg at hno
__COVERS_SLICE_OBTAIN__
__COVERS_SLICE_DISPATCH__

end __NS__
end Database
end CoveringCodes
"""


def gen_slice_lean(q, n, r, K, vs, prefix, namespace, out_path, data_reldir, slice_data):
    nsub = n - K
    onehot_count = slice_data["onehot_count"]
    group_counts = slice_data["group_counts"]
    group_sizes = slice_data["group_sizes"]

    group_defs = []
    far_clauses_defs = []
    group_satisfies = []
    append_parts = []
    covers_hyps = []
    covers_goal_parts = []

    for m in range(K + 1):
        size = group_sizes[m]
        if size < 1:
            raise NotImplementedError(f"vacuous group m={m} (size={size}) -- not supported yet")
        threshold = r - (K - m) + 1

        group_defs.append(f"def group{m}Words : List (List Nat) :=\n"
                           f"  fullCode.filter (fun c => decide (matchCount c = {m}))\n\n"
                           f"theorem group{m}_mem_fullCode : ∀ c ∈ group{m}Words, c ∈ fullCode :=\n"
                           f"  fun c hc => (List.mem_filter.mp hc).1\n\n"
                           f"theorem group{m}_matchCount : ∀ c ∈ group{m}Words, matchCount c = {m} :=\n"
                           f"  fun c hc => of_decide_eq_true (List.mem_filter.mp hc).2")

        far_clauses_defs.append(
            f"def group{m}FarClauses (c : List Nat) : Sat.Fmla :=\n"
            f"  (combinations (List.range {nsub}) {size}).map (fun T =>\n"
            f"    (T.map (fun j => Sat.Literal.neg (satVar j (c.getD (j + {K}) 0))) : Sat.Clause))\n\n"
            f"def group{m}CodeClauses : Sat.Fmla := group{m}Words.flatMap group{m}FarClauses")
        append_parts.append(f"group{m}CodeClauses")

        group_satisfies.append(
            f"theorem satisfies_group{m}CodeClauses (x : QaryWord {q} {n})\n"
            f"    (hcQ : ∀ c ∈ group{m}Words, ∀ j, c.getD j 0 < {q})\n"
            f"    (hfar : ∀ c ∈ group{m}Words,\n"
            f"      {threshold} ≤ ((List.range {nsub}).filter\n"
            f"        (fun j => decide (xVal x (j + {K}) ≠ c.getD (j + {K}) 0))).length)\n"
            f"    (clause : Sat.Clause) (hmem : clause ∈ group{m}CodeClauses) :\n"
            f"    (qaryWordValuation x).satisfies clause := by\n"
            f"  unfold group{m}CodeClauses group{m}FarClauses at hmem\n"
            f"  obtain ⟨c, hcMem, hclause⟩ := List.mem_flatMap.mp hmem\n"
            f"  exact satisfies_farClauses x {threshold} {size} (by omega) c "
            f"(fun j => hcQ c hcMem (j + {K})) (hfar c hcMem) clause hclause")

        covers_hyps.append(f"    (hcQ{m} : ∀ c ∈ group{m}Words, ∀ j, c.getD j 0 < {q})")
        covers_goal_parts.append(
            f"(∃ c ∈ group{m}Words, ((List.range {nsub}).filter "
            f"(fun j => decide (xVal x (j + {K}) ≠ c.getD (j + {K}) 0))).length ≤ {r - (K - m)})")

    active_groups = list(range(K + 1))  # all groups are "active" (size >= 1 enforced above)

    hx0_hyps = " ".join(f"(hx{p} : xVal x {p} = {vs[p]})" for p in range(K))
    goal = " ∨\n    ".join(covers_goal_parts)

    if len(active_groups) == 1:
        obtain_line = f"  have hno{active_groups[0]} := hno"
    else:
        obtain_line = "  obtain ⟨" + ", ".join(f"hno{m}" for m in active_groups) + "⟩ := hno"

    covers_dispatch = _build_dispatch_final(active_groups)
    eq_proof = _build_eq_proof(onehot_count, active_groups, group_counts)

    text = SLICE_TEMPLATE
    subs = {
        "__PREFIX__": prefix,
        "__IDX__": str(slice_index(vs, q)),
        "__VS__": str(vs),
        "__VSLIST__": "[" + ", ".join(str(v) for v in vs) + "]",
        "__K__": str(K),
        "__KM1__": str(K - 1),
        "__Q__": str(q),
        "__N__": str(n),
        "__R__": str(r),
        "__NSUB__": str(nsub),
        "__NS__": namespace,
        "__DATADIR__": data_reldir,
        "__GROUP_DEFS__": "\n\n".join(group_defs),
        "__FAR_CLAUSES_DEFS__": "\n\n".join(far_clauses_defs),
        "__APPEND_CHAIN__": " ++ ".join(append_parts) if append_parts else "[]",
        "__EQ_PROOF__": eq_proof,
        "__GROUP_SATISFIES__": "\n\n".join(group_satisfies),
        "__COVERS_SLICE_HYPS__": "\n".join(covers_hyps[m] for m in active_groups),
        "__HX0_HYPS__": hx0_hyps,
        "__COVERS_SLICE_GOAL__": "    " + goal,
        "__COVERS_SLICE_OBTAIN__": obtain_line,
        "__COVERS_SLICE_DISPATCH__": covers_dispatch,
    }

    atleast_show = " →\n       ".join(
        f"(qaryWordValuation x).neg (Sat.Literal.pos (satVar j {vv}))" for vv in range(q)
    ) + " →\n       False"
    atleast_simp = ",\n    ".join(
        f"qaryWordValuation_satVar x j {vv} hj (by omega)" for vv in range(q)
    )
    subs["__ATLEAST_SHOW__"] = atleast_show
    subs["__ATLEAST_SIMP__"] = atleast_simp

    for k, v in subs.items():
        text = text.replace(k, v)
    with open(out_path, "w") as f:
        f.write(text)
    return len(text)


def _build_eq_proof(onehot_count, active_groups, group_counts):
    """Build the take/drop-split rfl proof for coverFormula = directFormula,
    generalizing the proven 2-piece (oneHot / code) split to N = 1 + len(active_groups)
    pieces. Each boundary is stated relative to the *nested* remainder expression
    (never a flattened absolute offset)."""
    pieces = [("oneHotClauses", onehot_count)] + \
        [(f"group{m}CodeClauses", group_counts[m]) for m in active_groups]
    n_pieces = len(pieces)

    if n_pieces == 1:
        return f"  have h0 : coverFormula = {pieces[0][0]} := by rfl\n  exact h0"

    lines = []
    remainder_expr = "coverFormula"
    have_names = []
    for i, (name, length) in enumerate(pieces):
        is_last = (i == n_pieces - 1)
        if is_last:
            hname = f"hlast"
            lines.append(f"  have {hname} : {remainder_expr} = {name} := by rfl")
        else:
            hname = f"h{i}"
            lines.append(f"  have {hname} : {remainder_expr}.take {length} = {name} := by rfl")
            remainder_expr = f"({remainder_expr}.drop {length})"
        have_names.append(hname)

    # Fold outward: combine the last two pieces first via `List.take_append_drop`,
    # then fold that combined fact into the previous remainder, etc.
    # ha holds "remainder_before_last_take = directFormula_suffix_from_here"
    lines.append(f"  have ha := {have_names[-2]}")
    # ha : remainder_{n-2}.take len_{n-2} = piece_{n-2}
    # combine with hlast via take_append_drop on remainder_{n-2}
    remainders = []
    r = "coverFormula"
    for i in range(n_pieces - 1):
        remainders.append(r)
        r = f"({r}.drop {pieces[i][1]})"
    # remainders[i] is the remainder expression `h{i}`/`hlast` was stated about
    # Fold from the innermost (last) outward.
    lines = lines[:-1]  # drop the placeholder "have ha" line above; rebuild cleanly below

    fold_lines = []
    # hcomb accumulates "remainders[i] = piece_i ++ piece_{i+1} ++ ... ++ piece_last"
    hcomb = have_names[-1]  # hlast : remainders[-1] = piece_last
    combined_suffix = pieces[-1][0]
    for i in range(n_pieces - 2, -1, -1):
        take_h = have_names[i]  # h_i : remainders[i].take len_i = piece_i
        rem_i = remainders[i]
        len_i = pieces[i][1]
        fold_lines.append(f"  have htd{i} := List.take_append_drop {len_i} {rem_i}")
        fold_lines.append(f"  rw [{take_h}, {hcomb}] at htd{i}")
        new_h = f"hc{i}"
        fold_lines.append(f"  have {new_h} : {rem_i} = {pieces[i][0]} ++ {combined_suffix} := htd{i}.symm")
        hcomb = new_h
        combined_suffix = f"{pieces[i][0]} ++ {combined_suffix}"

    all_lines = lines + fold_lines + [f"  exact {hcomb}"]
    return "\n".join(all_lines)


def _build_dispatch_final(active_groups):
    lines = []
    lines.append("  have hsat : (qaryWordValuation x).satisfies_fmla directFormula := by")
    lines.append("    refine ⟨fun clause hmem => ?_⟩")
    lines.append("    simp only [directFormula, List.mem_append, or_assoc] at hmem")
    pat = " | ".join(["h1"] + [f"hg{m}" for m in active_groups])
    lines.append(f"    rcases hmem with {pat}")
    lines.append("    · exact satisfies_oneHotClauses x clause h1")
    for m in active_groups:
        lines.append(f"    · exact satisfies_group{m}CodeClauses x hcQ{m} "
                     f"(fun c hc => by have := hno{m} c hc; omega) clause hg{m}")
    lines.append("  rw [← coverFormula_eq_direct] at hsat")
    lines.append("  exact coverProof (qaryWordValuation x) hsat")
    return "\n".join(lines)


# ---------------------------------------------------------------------------
# 4) {prefix}Combine.lean -- case-split on the K fixed positions
# ---------------------------------------------------------------------------

COMBINE_TEMPLATE = r"""import CoveringCodes.Database.ExplicitCode
import CoveringCodes.Database.Source
import CoveringCodes.Database.Sources.Trivial
import CoveringCodes.Database.Sources.SmallExplicitUpper.__PREFIX__.Base
__SLICE_IMPORTS__

/-!
# Combining the __NSLICES__ partition slices into a full K___Q__(__N__,__R__) proof

Case-splits on `xVal x 0, ..., xVal x __KM1__` (K=__K__ nested `interval_cases`,
q^K = __NSLICES__ leaves) and dispatches each leaf to the slice module that
proved it, then converts each slice's "distance over the positions beyond
the fixed prefix" result back to the project's usual "distance over all
__N__ positions" statement via `filter_range_add_len` (peeling the K-prefix
off `List.range __N__`) plus each group's `matchCount` fact.
-/

namespace CoveringCodes
namespace Database
namespace __PREFIX__Combine

def xVal (x : QaryWord __Q__ __N__) (j : Nat) : Nat :=
  if h : j < __N__ then (x ⟨j, h⟩).val else 0

theorem filter_range_succ_len (p : Nat → Prop) [DecidablePred p] (n : Nat) :
    ((List.range (n+1)).filter (fun j => decide (p j))).length =
    ((List.range n).filter (fun j => decide (p j))).length + (if p n then 1 else 0) := by
  rw [List.range_succ, List.filter_append]
  by_cases h : p n <;> simp [h]

/-- Peel the first K positions off `List.range (K+n)`: additive split into
the K-prefix's filtered length and the remaining n's (shifted by K). -/
theorem filter_range_add_len (p : Nat → Prop) [DecidablePred p] (K n : Nat) :
    ((List.range (K + n)).filter (fun j => decide (p j))).length =
    ((List.range K).filter (fun j => decide (p j))).length +
    ((List.range n).filter (fun j => decide (p (j + K)))).length := by
  induction n with
  | zero => simp
  | succ n ih =>
      have h1 := filter_range_succ_len p (K + n)
      have h2 := filter_range_succ_len (fun j => p (j + K)) n
      rw [show K + (n + 1) = (K + n) + 1 from by omega]
      rw [h1, ih, h2]
      have hcomm : p (K + n) = p (n + K) := by rw [Nat.add_comm]
      simp only [hcomm]
      omega

theorem xVal_lt (x : QaryWord __Q__ __N__) (j : Nat) (hj : j < __N__) : xVal x j < __Q__ := by
  unfold xVal
  split
  · exact (x _).isLt
  · omega

theorem length_filter_add_filter_not (p : Nat → Bool) (l : List Nat) :
    (l.filter p).length + (l.filter (fun x => !p x)).length = l.length := by
  induction l with
  | nil => rfl
  | cons a l ih =>
      simp only [List.filter_cons, List.length_cons]
      by_cases h : p a = true <;> simp [h, ← ih] <;> omega

/-- Given the K fixing hypotheses, the K-prefix's mismatch count is exactly
`K - matchCount c` (mismatches = K minus matches). `vs` is the specific
slice's fixed-prefix value list (length K); different slices/leaves pass
different `vs`, so this stays a single reusable lemma. -/
theorem prefix_mismatch_count (x : QaryWord __Q__ __N__) (c vs : List Nat)
    (hvs : ∀ j (hj : j < __K__), xVal x j = vs.getD j 0) :
    ((List.range __K__).filter (fun j => decide (xVal x j ≠ c.getD j 0))).length =
    __K__ - (List.range __K__).countP (fun p => c.getD p 0 == vs.getD p 0) := by
  have heq : (List.range __K__).filter (fun j => decide (xVal x j ≠ c.getD j 0)) =
      (List.range __K__).filter (fun j => decide (vs.getD j 0 ≠ c.getD j 0)) := by
    apply List.filter_congr
    intro j hj
    rw [hvs j (List.mem_range.mp hj)]
  rw [heq]
  have hlen : (List.range __K__).length = __K__ := List.length_range
  have hsplit := length_filter_add_filter_not
    (fun j => decide (vs.getD j 0 ≠ c.getD j 0)) (List.range __K__)
  simp only [hlen] at hsplit
  have hcp : (List.range __K__).countP (fun p => c.getD p 0 == vs.getD p 0) =
      ((List.range __K__).filter (fun j => !decide (vs.getD j 0 ≠ c.getD j 0))).length := by
    rw [List.countP_eq_length_filter]
    congr 1
    apply List.filter_congr
    intro j hj
    apply Bool.eq_iff_iff.mpr
    rw [beq_iff_eq]
    simp only [Bool.not_eq_true', decide_eq_false_iff_not, not_not]
    exact eq_comm
  omega

def covers_goal (x : QaryWord __Q__ __N__) : Prop :=
  ∃ c ∈ __PREFIX__Base.fullCode,
    ((List.range __N__).filter (fun j => decide (xVal x j ≠ c.getD j 0))).length ≤ __R__

set_option maxHeartbeats 1000000 in
theorem covers (x : QaryWord __Q__ __N__) : covers_goal x := by
  unfold covers_goal
__HV_HAVES__
__INTERVAL_CASES__
__LEAF_CASES__

end __PREFIX__Combine
end Database
end CoveringCodes
"""


def _leaf_case(q, n, r, K, idx, vs, slice_ns, base_ns):
    nsub = n - K
    lines = [f"  · -- leaf {idx}: vs={vs}"]
    lines.append(f"    have hxeq : ∀ j, xVal x j = {slice_ns}.xVal x j := fun j => rfl")
    hcq_args = " ".join(
        f"(fun c hc j => {base_ns}.getD_lt_of_forall_mem_lt ({base_ns}.code_entries_ltQ c ({slice_ns}.group{m}_mem_fullCode c hc)) j)"
        for m in range(K + 1)
    )
    hx_call_args = " ".join(f"((hxeq {p}).trans hv{p})" for p in range(K))
    lines.append(f"    rcases {slice_ns}.covers_slice {hcq_args} x {hx_call_args} with " +
                 " | ".join(f"h{m}" for m in range(K + 1)))
    for m in range(K + 1):
        lines.append(f"    · obtain ⟨c, hc, hbound⟩ := h{m}")
        lines.append(f"      refine ⟨c, {slice_ns}.group{m}_mem_fullCode c hc, ?_⟩")
        lines.append(f"      have hmc := {slice_ns}.group{m}_matchCount c hc")
        lines.append(f"      have hvs : ∀ j (hj : j < {K}), xVal x j = ({vs_list_str(vs)}).getD j 0 := by")
        lines.append(f"        intro j hj")
        lines.append(f"        interval_cases j <;> simp_all")
        lines.append(f"      have hpre := prefix_mismatch_count x c ({vs_list_str(vs)}) hvs")
        lines.append(f"      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) {K} {nsub}")
        lines.append(f"      rw [show {K} + {nsub} = {n} from by omega] at hsplit")
        lines.append(f"      have hbound' : ((List.range {nsub}).filter "
                     f"(fun j => decide (xVal x (j + {K}) ≠ c.getD (j + {K}) 0))).length ≤ {r - (K - m)} := by")
        lines.append(f"        have : ∀ j, xVal x (j + {K}) = {slice_ns}.xVal x (j + {K}) := fun j => hxeq (j + {K})")
        lines.append(f"        simp only [this]")
        lines.append(f"        exact hbound")
        lines.append(f"      rw [hsplit, hpre]")
        lines.append(f"      simp only [{slice_ns}.matchCount] at hmc")
        lines.append(f"      omega")
    return "\n".join(lines)


def vs_list_str(vs):
    return "[" + ", ".join(str(v) for v in vs) + "]"


def gen_combine(q, n, r, K, prefix, out_path):
    n_slices = q ** K
    slice_imports = "\n".join(
        f"import CoveringCodes.Database.Sources.SmallExplicitUpper.{prefix}.S{idx}"
        for idx in range(n_slices)
    )
    # NB: `hb{p}` (the outer bound `xVal x p < q`) and `hv{p}` (the
    # per-branch equality `xVal x p = value` produced by `interval_cases`)
    # must be *different* names -- reusing the same name for both causes
    # `interval_cases` to substitute into the existing (shadowed) hypothesis
    # instead of introducing a fresh equality.
    hv_haves = "\n".join(f"  have hb{p} := xVal_lt x {p} (by omega)" for p in range(K))
    interval_lines = [f"  interval_cases hv0 : xVal x 0"]
    for p in range(1, K):
        interval_lines.append(f"  all_goals interval_cases hv{p} : xVal x {p}")
    leaf_cases = []
    for idx in range(n_slices):
        vs = slice_tuple(idx, q, K)
        leaf_cases.append(_leaf_case(q, n, r, K, idx, vs, f"{prefix}S{idx}", f"{prefix}Base"))
    text = COMBINE_TEMPLATE
    subs = {
        "__PREFIX__": prefix,
        "__Q__": str(q),
        "__N__": str(n),
        "__R__": str(r),
        "__K__": str(K),
        "__KM1__": str(K - 1),
        "__NSLICES__": str(n_slices),
        "__SLICE_IMPORTS__": slice_imports,
        "__HV_HAVES__": hv_haves,
        "__INTERVAL_CASES__": "\n".join(interval_lines),
        "__LEAF_CASES__": "\n".join(leaf_cases),
    }
    for k, v in subs.items():
        text = text.replace(k, v)
    with open(out_path, "w") as f:
        f.write(text)
    return len(text)


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("--q", type=int, required=True)
    parser.add_argument("--n", type=int, required=True)
    parser.add_argument("--r", type=int, required=True)
    parser.add_argument("--M", type=int, required=True)
    parser.add_argument("--K", type=int, default=1)
    parser.add_argument("--codefile", required=True)
    parser.add_argument("--outdir", required=True)
    parser.add_argument("--prefix", required=True)
    parser.add_argument("--slices-only", action="store_true", help="only run the SAT-level experiment, no Lean")
    args = parser.parse_args()

    words = load_code(args.codefile)
    assert len(words) == args.M

    src_dir = f"{args.outdir}/CoveringCodes/Database/Sources/SmallExplicitUpper/{args.prefix}"
    os.makedirs(src_dir, exist_ok=True)

    if not args.slices_only:
        gen_base(args.q, args.n, args.r, args.M, words, args.prefix, f"{src_dir}/Base.lean")

    total_lrat = 0
    max_lrat = 0
    for idx in range(args.q ** args.K):
        vs = slice_tuple(idx, args.q, args.K)
        out_dir = f"{args.outdir}/data/{args.prefix}/S{idx}"
        sd = gen_slice_cnf(args.q, args.n, args.r, words, args.K, vs, out_dir)
        total_lrat += sd["lrat_lines"]
        max_lrat = max(max_lrat, sd["lrat_lines"])
        print(f"slice {idx} vs={vs}: unsat={sd['unsat']} time={sd['time']:.2f}s "
              f"clauses={sd['total_clauses']} lrat_lines={sd['lrat_lines']} "
              f"group_counts={sd['group_counts']}")
        if not sd["unsat"]:
            print("  !!! NOT UNSAT, aborting")
            break
        if not args.slices_only:
            gen_slice_lean(args.q, args.n, args.r, args.K, vs, args.prefix, f"{args.prefix}S{idx}",
                            f"{src_dir}/S{idx}.lean",
                            f"../../../../../data/{args.prefix}/S{idx}", sd)
    print(f"TOTAL lrat lines summed: {total_lrat}, MAX single slice: {max_lrat}")

    if not args.slices_only:
        gen_combine(args.q, args.n, args.r, args.K, args.prefix, f"{src_dir}/Combine.lean")
        print("wrote Base + slices + Combine")
