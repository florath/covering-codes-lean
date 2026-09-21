import CoveringCodes.Database.ExplicitCode
import CoveringCodes.Database.Source
import CoveringCodes.Database.Sources.Trivial
import CoveringCodes.Database.Sources.SmallExplicitUpper.K10106.Combine

/-!
# Explicit upper bound for `K_10(10,6)`, via coordinate-partitioned SAT-UNSAT + LRAT

`K_10(10,6) <= 802` is reformulated the same way as the other SAT-UNSAT+LRAT
cells (see `K_6_8_4.lean`), but the SAT/LRAT proof itself is split into 100
independent per-slice proofs (case-split on the first 2 coordinates,
`CoveringCodes.Database.Sources.SmallExplicitUpper.K10106.*`) rather than one
monolithic proof, since the monolithic instance was too large to
kernel-check in reasonable time/memory (scaling idea #1,
`docs/SCALING_IDEAS.md`). This file just wraps the combined `covers`
theorem from `K10106Combine` into the project's usual `ExplicitQaryUpper`/
`UpperBoundSource` shape.

The 802-word code is due to Mark Marosi, "New upper and lower bounds on
covering codes K_q(n,R) for alphabets of size 5 <= q <= 21" (arXiv:2608.19872,
`lit_marosi_2026`).
-/

namespace CoveringCodes
namespace Database

namespace Denary10106LRAT

open K10106Base (fullCode code_entries_ltQ code_length getD_lt_of_forall_mem_lt)

/-- Convert a length-10, digits-`<10` `List Nat` codeword into an actual
`QaryWord 10 10`. The `% 10` is a safety net (irrelevant for well-formed
codewords, where `c.getD j 0 < 10` already). -/
def toQaryWord (c : List Nat) : QaryWord 10 10 :=
  fun i => ⟨c.getD i.val 0 % 10, Nat.mod_lt _ (by decide)⟩

theorem hammingDist_le_of_count_le (x : QaryWord 10 10) (c : List Nat) (hcQ : ∀ j, c.getD j 0 < 10)
    (n : Nat) (hcount : ((List.range 10).filter
      (fun j => decide (K10106Combine.xVal x j ≠ c.getD j 0))).length ≤ n) :
    hammingDist x (toQaryWord c) ≤ n := by
  have hcard : (Finset.univ.filter (fun i : Fin 10 => x i ≠ toQaryWord c i)).card ≤ n := by
    have hinj : Set.InjOn Fin.val
        (Finset.univ.filter (fun i : Fin 10 => x i ≠ toQaryWord c i) : Set (Fin 10)) :=
      fun a _ b _ h => Fin.ext h
    have hmaps : ∀ i ∈ Finset.univ.filter (fun i : Fin 10 => x i ≠ toQaryWord c i),
        i.val ∈ ((List.range 10).filter
          (fun j => decide (K10106Combine.xVal x j ≠ c.getD j 0))).toFinset := by
      intro i hi
      simp only [Finset.mem_filter, Finset.mem_univ, true_and] at hi
      rw [List.mem_toFinset, List.mem_filter, List.mem_range, decide_eq_true_eq]
      refine ⟨i.isLt, ?_⟩
      intro heq
      apply hi
      have hxi : K10106Combine.xVal x i.val = (x i).val := by
        unfold K10106Combine.xVal; rw [dif_pos i.isLt]
      have hyi : (toQaryWord c) i = ⟨c.getD i.val 0 % 10, Nat.mod_lt _ (by decide)⟩ := rfl
      have hmod : c.getD i.val 0 % 10 = c.getD i.val 0 := Nat.mod_eq_of_lt (hcQ i.val)
      apply Fin.ext
      rw [hyi]
      simp only [hmod]
      rw [← hxi, heq]
    calc (Finset.univ.filter (fun i : Fin 10 => x i ≠ toQaryWord c i)).card
        ≤ ((List.range 10).filter
            (fun j => decide (K10106Combine.xVal x j ≠ c.getD j 0))).toFinset.card :=
          Finset.card_le_card_of_injOn Fin.val hmaps hinj
      _ ≤ ((List.range 10).filter
            (fun j => decide (K10106Combine.xVal x j ≠ c.getD j 0))).length :=
          List.toFinset_card_le _
      _ ≤ n := hcount
  exact hcard

def codeFinset : Finset (QaryWord 10 10) := (fullCode.map toQaryWord).toFinset

theorem codeFinset_card_le : codeFinset.card ≤ 802 := by
  calc codeFinset.card
      ≤ (fullCode.map toQaryWord).length := List.toFinset_card_le _
    _ = fullCode.length := by rw [List.length_map]
    _ = 802 := code_length

theorem codeFinset_covers : CoversFinset codeFinset 6 := by
  intro x
  obtain ⟨c, hc, hcount⟩ := K10106Combine.covers x
  refine ⟨toQaryWord c, ?_, ?_⟩
  · rw [codeFinset, List.mem_toFinset]
    exact List.mem_map_of_mem hc
  · exact hammingDist_le_of_count_le x c
      (getD_lt_of_forall_mem_lt (code_entries_ltQ c hc)) 6 hcount

def explicitUpper : ExplicitQaryUpper 10 10 6 802 :=
  { code := codeFinset
    card_le := codeFinset_card_le
    covers := codeFinset_covers }

def upperName : String := "lit_marosi_2026"

def upper (q n r : Nat) : Nat :=
  if q = 10 ∧ n = 10 ∧ r = 6 then 802 else trivialUpper q n r

theorem upper_valid (q n r : Nat) :
    QaryKUpper q n r (upper q n r) := by
  by_cases h : q = 10 ∧ n = 10 ∧ r = 6
  · rcases h with ⟨rfl, rfl, rfl⟩
    simpa [upper] using explicitUpper.toUpper
  · simpa [upper, h] using trivialUpper_valid q n r

def upperSource : UpperBoundSource where
  value := upper
  trace := fun q n r => .primitive upperName (upper_valid q n r)

end Denary10106LRAT
end Database
end CoveringCodes
