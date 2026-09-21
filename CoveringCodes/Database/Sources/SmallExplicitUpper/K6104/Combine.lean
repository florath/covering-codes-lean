import CoveringCodes.Database.ExplicitCode
import CoveringCodes.Database.Source
import CoveringCodes.Database.Sources.Trivial
import CoveringCodes.Database.Sources.SmallExplicitUpper.K6104.Base
import CoveringCodes.Database.Sources.SmallExplicitUpper.K6104.S0
import CoveringCodes.Database.Sources.SmallExplicitUpper.K6104.S1
import CoveringCodes.Database.Sources.SmallExplicitUpper.K6104.S2
import CoveringCodes.Database.Sources.SmallExplicitUpper.K6104.S3
import CoveringCodes.Database.Sources.SmallExplicitUpper.K6104.S4
import CoveringCodes.Database.Sources.SmallExplicitUpper.K6104.S5
import CoveringCodes.Database.Sources.SmallExplicitUpper.K6104.S6
import CoveringCodes.Database.Sources.SmallExplicitUpper.K6104.S7
import CoveringCodes.Database.Sources.SmallExplicitUpper.K6104.S8
import CoveringCodes.Database.Sources.SmallExplicitUpper.K6104.S9
import CoveringCodes.Database.Sources.SmallExplicitUpper.K6104.S10
import CoveringCodes.Database.Sources.SmallExplicitUpper.K6104.S11
import CoveringCodes.Database.Sources.SmallExplicitUpper.K6104.S12
import CoveringCodes.Database.Sources.SmallExplicitUpper.K6104.S13
import CoveringCodes.Database.Sources.SmallExplicitUpper.K6104.S14
import CoveringCodes.Database.Sources.SmallExplicitUpper.K6104.S15
import CoveringCodes.Database.Sources.SmallExplicitUpper.K6104.S16
import CoveringCodes.Database.Sources.SmallExplicitUpper.K6104.S17
import CoveringCodes.Database.Sources.SmallExplicitUpper.K6104.S18
import CoveringCodes.Database.Sources.SmallExplicitUpper.K6104.S19
import CoveringCodes.Database.Sources.SmallExplicitUpper.K6104.S20
import CoveringCodes.Database.Sources.SmallExplicitUpper.K6104.S21
import CoveringCodes.Database.Sources.SmallExplicitUpper.K6104.S22
import CoveringCodes.Database.Sources.SmallExplicitUpper.K6104.S23
import CoveringCodes.Database.Sources.SmallExplicitUpper.K6104.S24
import CoveringCodes.Database.Sources.SmallExplicitUpper.K6104.S25
import CoveringCodes.Database.Sources.SmallExplicitUpper.K6104.S26
import CoveringCodes.Database.Sources.SmallExplicitUpper.K6104.S27
import CoveringCodes.Database.Sources.SmallExplicitUpper.K6104.S28
import CoveringCodes.Database.Sources.SmallExplicitUpper.K6104.S29
import CoveringCodes.Database.Sources.SmallExplicitUpper.K6104.S30
import CoveringCodes.Database.Sources.SmallExplicitUpper.K6104.S31
import CoveringCodes.Database.Sources.SmallExplicitUpper.K6104.S32
import CoveringCodes.Database.Sources.SmallExplicitUpper.K6104.S33
import CoveringCodes.Database.Sources.SmallExplicitUpper.K6104.S34
import CoveringCodes.Database.Sources.SmallExplicitUpper.K6104.S35

/-!
# Combining the 36 partition slices into a full K_6(10,4) proof

Case-splits on `xVal x 0, ..., xVal x 1` (K=2 nested `interval_cases`,
q^K = 36 leaves) and dispatches each leaf to the slice module that
proved it, then converts each slice's "distance over the positions beyond
the fixed prefix" result back to the project's usual "distance over all
10 positions" statement via `filter_range_add_len` (peeling the K-prefix
off `List.range 10`) plus each group's `matchCount` fact.
-/

namespace CoveringCodes
namespace Database
namespace K6104Combine

def xVal (x : QaryWord 6 10) (j : Nat) : Nat :=
  if h : j < 10 then (x ⟨j, h⟩).val else 0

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

theorem xVal_lt (x : QaryWord 6 10) (j : Nat) (hj : j < 10) : xVal x j < 6 := by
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
theorem prefix_mismatch_count (x : QaryWord 6 10) (c vs : List Nat)
    (hvs : ∀ j (hj : j < 2), xVal x j = vs.getD j 0) :
    ((List.range 2).filter (fun j => decide (xVal x j ≠ c.getD j 0))).length =
    2 - (List.range 2).countP (fun p => c.getD p 0 == vs.getD p 0) := by
  have heq : (List.range 2).filter (fun j => decide (xVal x j ≠ c.getD j 0)) =
      (List.range 2).filter (fun j => decide (vs.getD j 0 ≠ c.getD j 0)) := by
    apply List.filter_congr
    intro j hj
    rw [hvs j (List.mem_range.mp hj)]
  rw [heq]
  have hlen : (List.range 2).length = 2 := List.length_range
  have hsplit := length_filter_add_filter_not
    (fun j => decide (vs.getD j 0 ≠ c.getD j 0)) (List.range 2)
  simp only [hlen] at hsplit
  have hcp : (List.range 2).countP (fun p => c.getD p 0 == vs.getD p 0) =
      ((List.range 2).filter (fun j => !decide (vs.getD j 0 ≠ c.getD j 0))).length := by
    rw [List.countP_eq_length_filter]
    congr 1
    apply List.filter_congr
    intro j hj
    apply Bool.eq_iff_iff.mpr
    rw [beq_iff_eq]
    simp only [Bool.not_eq_true', decide_eq_false_iff_not, not_not]
    exact eq_comm
  omega

def covers_goal (x : QaryWord 6 10) : Prop :=
  ∃ c ∈ K6104Base.fullCode,
    ((List.range 10).filter (fun j => decide (xVal x j ≠ c.getD j 0))).length ≤ 4

set_option maxHeartbeats 1000000 in
theorem covers (x : QaryWord 6 10) : covers_goal x := by
  unfold covers_goal
  have hb0 := xVal_lt x 0 (by omega)
  have hb1 := xVal_lt x 1 (by omega)
  interval_cases hv0 : xVal x 0
  all_goals interval_cases hv1 : xVal x 1
  · -- leaf 0: vs=(0, 0)
    have hxeq : ∀ j, xVal x j = K6104S0.xVal x j := fun j => rfl
    rcases K6104S0.covers_slice (fun c hc j => K6104Base.getD_lt_of_forall_mem_lt (K6104Base.code_entries_ltQ c (K6104S0.group0_mem_fullCode c hc)) j) (fun c hc j => K6104Base.getD_lt_of_forall_mem_lt (K6104Base.code_entries_ltQ c (K6104S0.group1_mem_fullCode c hc)) j) (fun c hc j => K6104Base.getD_lt_of_forall_mem_lt (K6104Base.code_entries_ltQ c (K6104S0.group2_mem_fullCode c hc)) j) x ((hxeq 0).trans hv0) ((hxeq 1).trans hv1) with h0 | h1 | h2
    · obtain ⟨c, hc, hbound⟩ := h0
      refine ⟨c, K6104S0.group0_mem_fullCode c hc, ?_⟩
      have hmc := K6104S0.group0_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([0, 0]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([0, 0]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 2 := by
        have : ∀ j, xVal x (j + 2) = K6104S0.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K6104S0.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h1
      refine ⟨c, K6104S0.group1_mem_fullCode c hc, ?_⟩
      have hmc := K6104S0.group1_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([0, 0]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([0, 0]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 3 := by
        have : ∀ j, xVal x (j + 2) = K6104S0.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K6104S0.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h2
      refine ⟨c, K6104S0.group2_mem_fullCode c hc, ?_⟩
      have hmc := K6104S0.group2_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([0, 0]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([0, 0]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 4 := by
        have : ∀ j, xVal x (j + 2) = K6104S0.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K6104S0.matchCount] at hmc
      omega
  · -- leaf 1: vs=(0, 1)
    have hxeq : ∀ j, xVal x j = K6104S1.xVal x j := fun j => rfl
    rcases K6104S1.covers_slice (fun c hc j => K6104Base.getD_lt_of_forall_mem_lt (K6104Base.code_entries_ltQ c (K6104S1.group0_mem_fullCode c hc)) j) (fun c hc j => K6104Base.getD_lt_of_forall_mem_lt (K6104Base.code_entries_ltQ c (K6104S1.group1_mem_fullCode c hc)) j) (fun c hc j => K6104Base.getD_lt_of_forall_mem_lt (K6104Base.code_entries_ltQ c (K6104S1.group2_mem_fullCode c hc)) j) x ((hxeq 0).trans hv0) ((hxeq 1).trans hv1) with h0 | h1 | h2
    · obtain ⟨c, hc, hbound⟩ := h0
      refine ⟨c, K6104S1.group0_mem_fullCode c hc, ?_⟩
      have hmc := K6104S1.group0_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([0, 1]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([0, 1]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 2 := by
        have : ∀ j, xVal x (j + 2) = K6104S1.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K6104S1.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h1
      refine ⟨c, K6104S1.group1_mem_fullCode c hc, ?_⟩
      have hmc := K6104S1.group1_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([0, 1]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([0, 1]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 3 := by
        have : ∀ j, xVal x (j + 2) = K6104S1.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K6104S1.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h2
      refine ⟨c, K6104S1.group2_mem_fullCode c hc, ?_⟩
      have hmc := K6104S1.group2_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([0, 1]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([0, 1]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 4 := by
        have : ∀ j, xVal x (j + 2) = K6104S1.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K6104S1.matchCount] at hmc
      omega
  · -- leaf 2: vs=(0, 2)
    have hxeq : ∀ j, xVal x j = K6104S2.xVal x j := fun j => rfl
    rcases K6104S2.covers_slice (fun c hc j => K6104Base.getD_lt_of_forall_mem_lt (K6104Base.code_entries_ltQ c (K6104S2.group0_mem_fullCode c hc)) j) (fun c hc j => K6104Base.getD_lt_of_forall_mem_lt (K6104Base.code_entries_ltQ c (K6104S2.group1_mem_fullCode c hc)) j) (fun c hc j => K6104Base.getD_lt_of_forall_mem_lt (K6104Base.code_entries_ltQ c (K6104S2.group2_mem_fullCode c hc)) j) x ((hxeq 0).trans hv0) ((hxeq 1).trans hv1) with h0 | h1 | h2
    · obtain ⟨c, hc, hbound⟩ := h0
      refine ⟨c, K6104S2.group0_mem_fullCode c hc, ?_⟩
      have hmc := K6104S2.group0_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([0, 2]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([0, 2]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 2 := by
        have : ∀ j, xVal x (j + 2) = K6104S2.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K6104S2.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h1
      refine ⟨c, K6104S2.group1_mem_fullCode c hc, ?_⟩
      have hmc := K6104S2.group1_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([0, 2]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([0, 2]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 3 := by
        have : ∀ j, xVal x (j + 2) = K6104S2.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K6104S2.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h2
      refine ⟨c, K6104S2.group2_mem_fullCode c hc, ?_⟩
      have hmc := K6104S2.group2_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([0, 2]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([0, 2]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 4 := by
        have : ∀ j, xVal x (j + 2) = K6104S2.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K6104S2.matchCount] at hmc
      omega
  · -- leaf 3: vs=(0, 3)
    have hxeq : ∀ j, xVal x j = K6104S3.xVal x j := fun j => rfl
    rcases K6104S3.covers_slice (fun c hc j => K6104Base.getD_lt_of_forall_mem_lt (K6104Base.code_entries_ltQ c (K6104S3.group0_mem_fullCode c hc)) j) (fun c hc j => K6104Base.getD_lt_of_forall_mem_lt (K6104Base.code_entries_ltQ c (K6104S3.group1_mem_fullCode c hc)) j) (fun c hc j => K6104Base.getD_lt_of_forall_mem_lt (K6104Base.code_entries_ltQ c (K6104S3.group2_mem_fullCode c hc)) j) x ((hxeq 0).trans hv0) ((hxeq 1).trans hv1) with h0 | h1 | h2
    · obtain ⟨c, hc, hbound⟩ := h0
      refine ⟨c, K6104S3.group0_mem_fullCode c hc, ?_⟩
      have hmc := K6104S3.group0_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([0, 3]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([0, 3]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 2 := by
        have : ∀ j, xVal x (j + 2) = K6104S3.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K6104S3.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h1
      refine ⟨c, K6104S3.group1_mem_fullCode c hc, ?_⟩
      have hmc := K6104S3.group1_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([0, 3]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([0, 3]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 3 := by
        have : ∀ j, xVal x (j + 2) = K6104S3.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K6104S3.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h2
      refine ⟨c, K6104S3.group2_mem_fullCode c hc, ?_⟩
      have hmc := K6104S3.group2_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([0, 3]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([0, 3]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 4 := by
        have : ∀ j, xVal x (j + 2) = K6104S3.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K6104S3.matchCount] at hmc
      omega
  · -- leaf 4: vs=(0, 4)
    have hxeq : ∀ j, xVal x j = K6104S4.xVal x j := fun j => rfl
    rcases K6104S4.covers_slice (fun c hc j => K6104Base.getD_lt_of_forall_mem_lt (K6104Base.code_entries_ltQ c (K6104S4.group0_mem_fullCode c hc)) j) (fun c hc j => K6104Base.getD_lt_of_forall_mem_lt (K6104Base.code_entries_ltQ c (K6104S4.group1_mem_fullCode c hc)) j) (fun c hc j => K6104Base.getD_lt_of_forall_mem_lt (K6104Base.code_entries_ltQ c (K6104S4.group2_mem_fullCode c hc)) j) x ((hxeq 0).trans hv0) ((hxeq 1).trans hv1) with h0 | h1 | h2
    · obtain ⟨c, hc, hbound⟩ := h0
      refine ⟨c, K6104S4.group0_mem_fullCode c hc, ?_⟩
      have hmc := K6104S4.group0_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([0, 4]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([0, 4]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 2 := by
        have : ∀ j, xVal x (j + 2) = K6104S4.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K6104S4.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h1
      refine ⟨c, K6104S4.group1_mem_fullCode c hc, ?_⟩
      have hmc := K6104S4.group1_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([0, 4]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([0, 4]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 3 := by
        have : ∀ j, xVal x (j + 2) = K6104S4.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K6104S4.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h2
      refine ⟨c, K6104S4.group2_mem_fullCode c hc, ?_⟩
      have hmc := K6104S4.group2_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([0, 4]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([0, 4]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 4 := by
        have : ∀ j, xVal x (j + 2) = K6104S4.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K6104S4.matchCount] at hmc
      omega
  · -- leaf 5: vs=(0, 5)
    have hxeq : ∀ j, xVal x j = K6104S5.xVal x j := fun j => rfl
    rcases K6104S5.covers_slice (fun c hc j => K6104Base.getD_lt_of_forall_mem_lt (K6104Base.code_entries_ltQ c (K6104S5.group0_mem_fullCode c hc)) j) (fun c hc j => K6104Base.getD_lt_of_forall_mem_lt (K6104Base.code_entries_ltQ c (K6104S5.group1_mem_fullCode c hc)) j) (fun c hc j => K6104Base.getD_lt_of_forall_mem_lt (K6104Base.code_entries_ltQ c (K6104S5.group2_mem_fullCode c hc)) j) x ((hxeq 0).trans hv0) ((hxeq 1).trans hv1) with h0 | h1 | h2
    · obtain ⟨c, hc, hbound⟩ := h0
      refine ⟨c, K6104S5.group0_mem_fullCode c hc, ?_⟩
      have hmc := K6104S5.group0_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([0, 5]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([0, 5]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 2 := by
        have : ∀ j, xVal x (j + 2) = K6104S5.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K6104S5.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h1
      refine ⟨c, K6104S5.group1_mem_fullCode c hc, ?_⟩
      have hmc := K6104S5.group1_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([0, 5]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([0, 5]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 3 := by
        have : ∀ j, xVal x (j + 2) = K6104S5.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K6104S5.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h2
      refine ⟨c, K6104S5.group2_mem_fullCode c hc, ?_⟩
      have hmc := K6104S5.group2_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([0, 5]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([0, 5]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 4 := by
        have : ∀ j, xVal x (j + 2) = K6104S5.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K6104S5.matchCount] at hmc
      omega
  · -- leaf 6: vs=(1, 0)
    have hxeq : ∀ j, xVal x j = K6104S6.xVal x j := fun j => rfl
    rcases K6104S6.covers_slice (fun c hc j => K6104Base.getD_lt_of_forall_mem_lt (K6104Base.code_entries_ltQ c (K6104S6.group0_mem_fullCode c hc)) j) (fun c hc j => K6104Base.getD_lt_of_forall_mem_lt (K6104Base.code_entries_ltQ c (K6104S6.group1_mem_fullCode c hc)) j) (fun c hc j => K6104Base.getD_lt_of_forall_mem_lt (K6104Base.code_entries_ltQ c (K6104S6.group2_mem_fullCode c hc)) j) x ((hxeq 0).trans hv0) ((hxeq 1).trans hv1) with h0 | h1 | h2
    · obtain ⟨c, hc, hbound⟩ := h0
      refine ⟨c, K6104S6.group0_mem_fullCode c hc, ?_⟩
      have hmc := K6104S6.group0_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([1, 0]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([1, 0]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 2 := by
        have : ∀ j, xVal x (j + 2) = K6104S6.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K6104S6.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h1
      refine ⟨c, K6104S6.group1_mem_fullCode c hc, ?_⟩
      have hmc := K6104S6.group1_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([1, 0]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([1, 0]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 3 := by
        have : ∀ j, xVal x (j + 2) = K6104S6.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K6104S6.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h2
      refine ⟨c, K6104S6.group2_mem_fullCode c hc, ?_⟩
      have hmc := K6104S6.group2_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([1, 0]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([1, 0]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 4 := by
        have : ∀ j, xVal x (j + 2) = K6104S6.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K6104S6.matchCount] at hmc
      omega
  · -- leaf 7: vs=(1, 1)
    have hxeq : ∀ j, xVal x j = K6104S7.xVal x j := fun j => rfl
    rcases K6104S7.covers_slice (fun c hc j => K6104Base.getD_lt_of_forall_mem_lt (K6104Base.code_entries_ltQ c (K6104S7.group0_mem_fullCode c hc)) j) (fun c hc j => K6104Base.getD_lt_of_forall_mem_lt (K6104Base.code_entries_ltQ c (K6104S7.group1_mem_fullCode c hc)) j) (fun c hc j => K6104Base.getD_lt_of_forall_mem_lt (K6104Base.code_entries_ltQ c (K6104S7.group2_mem_fullCode c hc)) j) x ((hxeq 0).trans hv0) ((hxeq 1).trans hv1) with h0 | h1 | h2
    · obtain ⟨c, hc, hbound⟩ := h0
      refine ⟨c, K6104S7.group0_mem_fullCode c hc, ?_⟩
      have hmc := K6104S7.group0_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([1, 1]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([1, 1]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 2 := by
        have : ∀ j, xVal x (j + 2) = K6104S7.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K6104S7.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h1
      refine ⟨c, K6104S7.group1_mem_fullCode c hc, ?_⟩
      have hmc := K6104S7.group1_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([1, 1]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([1, 1]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 3 := by
        have : ∀ j, xVal x (j + 2) = K6104S7.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K6104S7.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h2
      refine ⟨c, K6104S7.group2_mem_fullCode c hc, ?_⟩
      have hmc := K6104S7.group2_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([1, 1]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([1, 1]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 4 := by
        have : ∀ j, xVal x (j + 2) = K6104S7.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K6104S7.matchCount] at hmc
      omega
  · -- leaf 8: vs=(1, 2)
    have hxeq : ∀ j, xVal x j = K6104S8.xVal x j := fun j => rfl
    rcases K6104S8.covers_slice (fun c hc j => K6104Base.getD_lt_of_forall_mem_lt (K6104Base.code_entries_ltQ c (K6104S8.group0_mem_fullCode c hc)) j) (fun c hc j => K6104Base.getD_lt_of_forall_mem_lt (K6104Base.code_entries_ltQ c (K6104S8.group1_mem_fullCode c hc)) j) (fun c hc j => K6104Base.getD_lt_of_forall_mem_lt (K6104Base.code_entries_ltQ c (K6104S8.group2_mem_fullCode c hc)) j) x ((hxeq 0).trans hv0) ((hxeq 1).trans hv1) with h0 | h1 | h2
    · obtain ⟨c, hc, hbound⟩ := h0
      refine ⟨c, K6104S8.group0_mem_fullCode c hc, ?_⟩
      have hmc := K6104S8.group0_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([1, 2]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([1, 2]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 2 := by
        have : ∀ j, xVal x (j + 2) = K6104S8.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K6104S8.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h1
      refine ⟨c, K6104S8.group1_mem_fullCode c hc, ?_⟩
      have hmc := K6104S8.group1_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([1, 2]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([1, 2]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 3 := by
        have : ∀ j, xVal x (j + 2) = K6104S8.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K6104S8.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h2
      refine ⟨c, K6104S8.group2_mem_fullCode c hc, ?_⟩
      have hmc := K6104S8.group2_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([1, 2]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([1, 2]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 4 := by
        have : ∀ j, xVal x (j + 2) = K6104S8.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K6104S8.matchCount] at hmc
      omega
  · -- leaf 9: vs=(1, 3)
    have hxeq : ∀ j, xVal x j = K6104S9.xVal x j := fun j => rfl
    rcases K6104S9.covers_slice (fun c hc j => K6104Base.getD_lt_of_forall_mem_lt (K6104Base.code_entries_ltQ c (K6104S9.group0_mem_fullCode c hc)) j) (fun c hc j => K6104Base.getD_lt_of_forall_mem_lt (K6104Base.code_entries_ltQ c (K6104S9.group1_mem_fullCode c hc)) j) (fun c hc j => K6104Base.getD_lt_of_forall_mem_lt (K6104Base.code_entries_ltQ c (K6104S9.group2_mem_fullCode c hc)) j) x ((hxeq 0).trans hv0) ((hxeq 1).trans hv1) with h0 | h1 | h2
    · obtain ⟨c, hc, hbound⟩ := h0
      refine ⟨c, K6104S9.group0_mem_fullCode c hc, ?_⟩
      have hmc := K6104S9.group0_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([1, 3]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([1, 3]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 2 := by
        have : ∀ j, xVal x (j + 2) = K6104S9.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K6104S9.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h1
      refine ⟨c, K6104S9.group1_mem_fullCode c hc, ?_⟩
      have hmc := K6104S9.group1_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([1, 3]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([1, 3]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 3 := by
        have : ∀ j, xVal x (j + 2) = K6104S9.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K6104S9.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h2
      refine ⟨c, K6104S9.group2_mem_fullCode c hc, ?_⟩
      have hmc := K6104S9.group2_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([1, 3]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([1, 3]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 4 := by
        have : ∀ j, xVal x (j + 2) = K6104S9.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K6104S9.matchCount] at hmc
      omega
  · -- leaf 10: vs=(1, 4)
    have hxeq : ∀ j, xVal x j = K6104S10.xVal x j := fun j => rfl
    rcases K6104S10.covers_slice (fun c hc j => K6104Base.getD_lt_of_forall_mem_lt (K6104Base.code_entries_ltQ c (K6104S10.group0_mem_fullCode c hc)) j) (fun c hc j => K6104Base.getD_lt_of_forall_mem_lt (K6104Base.code_entries_ltQ c (K6104S10.group1_mem_fullCode c hc)) j) (fun c hc j => K6104Base.getD_lt_of_forall_mem_lt (K6104Base.code_entries_ltQ c (K6104S10.group2_mem_fullCode c hc)) j) x ((hxeq 0).trans hv0) ((hxeq 1).trans hv1) with h0 | h1 | h2
    · obtain ⟨c, hc, hbound⟩ := h0
      refine ⟨c, K6104S10.group0_mem_fullCode c hc, ?_⟩
      have hmc := K6104S10.group0_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([1, 4]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([1, 4]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 2 := by
        have : ∀ j, xVal x (j + 2) = K6104S10.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K6104S10.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h1
      refine ⟨c, K6104S10.group1_mem_fullCode c hc, ?_⟩
      have hmc := K6104S10.group1_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([1, 4]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([1, 4]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 3 := by
        have : ∀ j, xVal x (j + 2) = K6104S10.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K6104S10.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h2
      refine ⟨c, K6104S10.group2_mem_fullCode c hc, ?_⟩
      have hmc := K6104S10.group2_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([1, 4]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([1, 4]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 4 := by
        have : ∀ j, xVal x (j + 2) = K6104S10.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K6104S10.matchCount] at hmc
      omega
  · -- leaf 11: vs=(1, 5)
    have hxeq : ∀ j, xVal x j = K6104S11.xVal x j := fun j => rfl
    rcases K6104S11.covers_slice (fun c hc j => K6104Base.getD_lt_of_forall_mem_lt (K6104Base.code_entries_ltQ c (K6104S11.group0_mem_fullCode c hc)) j) (fun c hc j => K6104Base.getD_lt_of_forall_mem_lt (K6104Base.code_entries_ltQ c (K6104S11.group1_mem_fullCode c hc)) j) (fun c hc j => K6104Base.getD_lt_of_forall_mem_lt (K6104Base.code_entries_ltQ c (K6104S11.group2_mem_fullCode c hc)) j) x ((hxeq 0).trans hv0) ((hxeq 1).trans hv1) with h0 | h1 | h2
    · obtain ⟨c, hc, hbound⟩ := h0
      refine ⟨c, K6104S11.group0_mem_fullCode c hc, ?_⟩
      have hmc := K6104S11.group0_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([1, 5]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([1, 5]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 2 := by
        have : ∀ j, xVal x (j + 2) = K6104S11.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K6104S11.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h1
      refine ⟨c, K6104S11.group1_mem_fullCode c hc, ?_⟩
      have hmc := K6104S11.group1_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([1, 5]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([1, 5]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 3 := by
        have : ∀ j, xVal x (j + 2) = K6104S11.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K6104S11.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h2
      refine ⟨c, K6104S11.group2_mem_fullCode c hc, ?_⟩
      have hmc := K6104S11.group2_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([1, 5]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([1, 5]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 4 := by
        have : ∀ j, xVal x (j + 2) = K6104S11.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K6104S11.matchCount] at hmc
      omega
  · -- leaf 12: vs=(2, 0)
    have hxeq : ∀ j, xVal x j = K6104S12.xVal x j := fun j => rfl
    rcases K6104S12.covers_slice (fun c hc j => K6104Base.getD_lt_of_forall_mem_lt (K6104Base.code_entries_ltQ c (K6104S12.group0_mem_fullCode c hc)) j) (fun c hc j => K6104Base.getD_lt_of_forall_mem_lt (K6104Base.code_entries_ltQ c (K6104S12.group1_mem_fullCode c hc)) j) (fun c hc j => K6104Base.getD_lt_of_forall_mem_lt (K6104Base.code_entries_ltQ c (K6104S12.group2_mem_fullCode c hc)) j) x ((hxeq 0).trans hv0) ((hxeq 1).trans hv1) with h0 | h1 | h2
    · obtain ⟨c, hc, hbound⟩ := h0
      refine ⟨c, K6104S12.group0_mem_fullCode c hc, ?_⟩
      have hmc := K6104S12.group0_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([2, 0]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([2, 0]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 2 := by
        have : ∀ j, xVal x (j + 2) = K6104S12.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K6104S12.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h1
      refine ⟨c, K6104S12.group1_mem_fullCode c hc, ?_⟩
      have hmc := K6104S12.group1_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([2, 0]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([2, 0]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 3 := by
        have : ∀ j, xVal x (j + 2) = K6104S12.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K6104S12.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h2
      refine ⟨c, K6104S12.group2_mem_fullCode c hc, ?_⟩
      have hmc := K6104S12.group2_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([2, 0]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([2, 0]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 4 := by
        have : ∀ j, xVal x (j + 2) = K6104S12.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K6104S12.matchCount] at hmc
      omega
  · -- leaf 13: vs=(2, 1)
    have hxeq : ∀ j, xVal x j = K6104S13.xVal x j := fun j => rfl
    rcases K6104S13.covers_slice (fun c hc j => K6104Base.getD_lt_of_forall_mem_lt (K6104Base.code_entries_ltQ c (K6104S13.group0_mem_fullCode c hc)) j) (fun c hc j => K6104Base.getD_lt_of_forall_mem_lt (K6104Base.code_entries_ltQ c (K6104S13.group1_mem_fullCode c hc)) j) (fun c hc j => K6104Base.getD_lt_of_forall_mem_lt (K6104Base.code_entries_ltQ c (K6104S13.group2_mem_fullCode c hc)) j) x ((hxeq 0).trans hv0) ((hxeq 1).trans hv1) with h0 | h1 | h2
    · obtain ⟨c, hc, hbound⟩ := h0
      refine ⟨c, K6104S13.group0_mem_fullCode c hc, ?_⟩
      have hmc := K6104S13.group0_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([2, 1]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([2, 1]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 2 := by
        have : ∀ j, xVal x (j + 2) = K6104S13.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K6104S13.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h1
      refine ⟨c, K6104S13.group1_mem_fullCode c hc, ?_⟩
      have hmc := K6104S13.group1_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([2, 1]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([2, 1]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 3 := by
        have : ∀ j, xVal x (j + 2) = K6104S13.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K6104S13.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h2
      refine ⟨c, K6104S13.group2_mem_fullCode c hc, ?_⟩
      have hmc := K6104S13.group2_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([2, 1]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([2, 1]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 4 := by
        have : ∀ j, xVal x (j + 2) = K6104S13.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K6104S13.matchCount] at hmc
      omega
  · -- leaf 14: vs=(2, 2)
    have hxeq : ∀ j, xVal x j = K6104S14.xVal x j := fun j => rfl
    rcases K6104S14.covers_slice (fun c hc j => K6104Base.getD_lt_of_forall_mem_lt (K6104Base.code_entries_ltQ c (K6104S14.group0_mem_fullCode c hc)) j) (fun c hc j => K6104Base.getD_lt_of_forall_mem_lt (K6104Base.code_entries_ltQ c (K6104S14.group1_mem_fullCode c hc)) j) (fun c hc j => K6104Base.getD_lt_of_forall_mem_lt (K6104Base.code_entries_ltQ c (K6104S14.group2_mem_fullCode c hc)) j) x ((hxeq 0).trans hv0) ((hxeq 1).trans hv1) with h0 | h1 | h2
    · obtain ⟨c, hc, hbound⟩ := h0
      refine ⟨c, K6104S14.group0_mem_fullCode c hc, ?_⟩
      have hmc := K6104S14.group0_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([2, 2]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([2, 2]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 2 := by
        have : ∀ j, xVal x (j + 2) = K6104S14.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K6104S14.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h1
      refine ⟨c, K6104S14.group1_mem_fullCode c hc, ?_⟩
      have hmc := K6104S14.group1_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([2, 2]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([2, 2]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 3 := by
        have : ∀ j, xVal x (j + 2) = K6104S14.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K6104S14.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h2
      refine ⟨c, K6104S14.group2_mem_fullCode c hc, ?_⟩
      have hmc := K6104S14.group2_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([2, 2]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([2, 2]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 4 := by
        have : ∀ j, xVal x (j + 2) = K6104S14.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K6104S14.matchCount] at hmc
      omega
  · -- leaf 15: vs=(2, 3)
    have hxeq : ∀ j, xVal x j = K6104S15.xVal x j := fun j => rfl
    rcases K6104S15.covers_slice (fun c hc j => K6104Base.getD_lt_of_forall_mem_lt (K6104Base.code_entries_ltQ c (K6104S15.group0_mem_fullCode c hc)) j) (fun c hc j => K6104Base.getD_lt_of_forall_mem_lt (K6104Base.code_entries_ltQ c (K6104S15.group1_mem_fullCode c hc)) j) (fun c hc j => K6104Base.getD_lt_of_forall_mem_lt (K6104Base.code_entries_ltQ c (K6104S15.group2_mem_fullCode c hc)) j) x ((hxeq 0).trans hv0) ((hxeq 1).trans hv1) with h0 | h1 | h2
    · obtain ⟨c, hc, hbound⟩ := h0
      refine ⟨c, K6104S15.group0_mem_fullCode c hc, ?_⟩
      have hmc := K6104S15.group0_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([2, 3]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([2, 3]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 2 := by
        have : ∀ j, xVal x (j + 2) = K6104S15.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K6104S15.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h1
      refine ⟨c, K6104S15.group1_mem_fullCode c hc, ?_⟩
      have hmc := K6104S15.group1_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([2, 3]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([2, 3]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 3 := by
        have : ∀ j, xVal x (j + 2) = K6104S15.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K6104S15.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h2
      refine ⟨c, K6104S15.group2_mem_fullCode c hc, ?_⟩
      have hmc := K6104S15.group2_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([2, 3]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([2, 3]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 4 := by
        have : ∀ j, xVal x (j + 2) = K6104S15.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K6104S15.matchCount] at hmc
      omega
  · -- leaf 16: vs=(2, 4)
    have hxeq : ∀ j, xVal x j = K6104S16.xVal x j := fun j => rfl
    rcases K6104S16.covers_slice (fun c hc j => K6104Base.getD_lt_of_forall_mem_lt (K6104Base.code_entries_ltQ c (K6104S16.group0_mem_fullCode c hc)) j) (fun c hc j => K6104Base.getD_lt_of_forall_mem_lt (K6104Base.code_entries_ltQ c (K6104S16.group1_mem_fullCode c hc)) j) (fun c hc j => K6104Base.getD_lt_of_forall_mem_lt (K6104Base.code_entries_ltQ c (K6104S16.group2_mem_fullCode c hc)) j) x ((hxeq 0).trans hv0) ((hxeq 1).trans hv1) with h0 | h1 | h2
    · obtain ⟨c, hc, hbound⟩ := h0
      refine ⟨c, K6104S16.group0_mem_fullCode c hc, ?_⟩
      have hmc := K6104S16.group0_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([2, 4]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([2, 4]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 2 := by
        have : ∀ j, xVal x (j + 2) = K6104S16.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K6104S16.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h1
      refine ⟨c, K6104S16.group1_mem_fullCode c hc, ?_⟩
      have hmc := K6104S16.group1_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([2, 4]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([2, 4]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 3 := by
        have : ∀ j, xVal x (j + 2) = K6104S16.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K6104S16.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h2
      refine ⟨c, K6104S16.group2_mem_fullCode c hc, ?_⟩
      have hmc := K6104S16.group2_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([2, 4]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([2, 4]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 4 := by
        have : ∀ j, xVal x (j + 2) = K6104S16.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K6104S16.matchCount] at hmc
      omega
  · -- leaf 17: vs=(2, 5)
    have hxeq : ∀ j, xVal x j = K6104S17.xVal x j := fun j => rfl
    rcases K6104S17.covers_slice (fun c hc j => K6104Base.getD_lt_of_forall_mem_lt (K6104Base.code_entries_ltQ c (K6104S17.group0_mem_fullCode c hc)) j) (fun c hc j => K6104Base.getD_lt_of_forall_mem_lt (K6104Base.code_entries_ltQ c (K6104S17.group1_mem_fullCode c hc)) j) (fun c hc j => K6104Base.getD_lt_of_forall_mem_lt (K6104Base.code_entries_ltQ c (K6104S17.group2_mem_fullCode c hc)) j) x ((hxeq 0).trans hv0) ((hxeq 1).trans hv1) with h0 | h1 | h2
    · obtain ⟨c, hc, hbound⟩ := h0
      refine ⟨c, K6104S17.group0_mem_fullCode c hc, ?_⟩
      have hmc := K6104S17.group0_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([2, 5]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([2, 5]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 2 := by
        have : ∀ j, xVal x (j + 2) = K6104S17.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K6104S17.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h1
      refine ⟨c, K6104S17.group1_mem_fullCode c hc, ?_⟩
      have hmc := K6104S17.group1_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([2, 5]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([2, 5]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 3 := by
        have : ∀ j, xVal x (j + 2) = K6104S17.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K6104S17.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h2
      refine ⟨c, K6104S17.group2_mem_fullCode c hc, ?_⟩
      have hmc := K6104S17.group2_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([2, 5]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([2, 5]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 4 := by
        have : ∀ j, xVal x (j + 2) = K6104S17.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K6104S17.matchCount] at hmc
      omega
  · -- leaf 18: vs=(3, 0)
    have hxeq : ∀ j, xVal x j = K6104S18.xVal x j := fun j => rfl
    rcases K6104S18.covers_slice (fun c hc j => K6104Base.getD_lt_of_forall_mem_lt (K6104Base.code_entries_ltQ c (K6104S18.group0_mem_fullCode c hc)) j) (fun c hc j => K6104Base.getD_lt_of_forall_mem_lt (K6104Base.code_entries_ltQ c (K6104S18.group1_mem_fullCode c hc)) j) (fun c hc j => K6104Base.getD_lt_of_forall_mem_lt (K6104Base.code_entries_ltQ c (K6104S18.group2_mem_fullCode c hc)) j) x ((hxeq 0).trans hv0) ((hxeq 1).trans hv1) with h0 | h1 | h2
    · obtain ⟨c, hc, hbound⟩ := h0
      refine ⟨c, K6104S18.group0_mem_fullCode c hc, ?_⟩
      have hmc := K6104S18.group0_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([3, 0]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([3, 0]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 2 := by
        have : ∀ j, xVal x (j + 2) = K6104S18.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K6104S18.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h1
      refine ⟨c, K6104S18.group1_mem_fullCode c hc, ?_⟩
      have hmc := K6104S18.group1_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([3, 0]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([3, 0]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 3 := by
        have : ∀ j, xVal x (j + 2) = K6104S18.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K6104S18.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h2
      refine ⟨c, K6104S18.group2_mem_fullCode c hc, ?_⟩
      have hmc := K6104S18.group2_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([3, 0]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([3, 0]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 4 := by
        have : ∀ j, xVal x (j + 2) = K6104S18.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K6104S18.matchCount] at hmc
      omega
  · -- leaf 19: vs=(3, 1)
    have hxeq : ∀ j, xVal x j = K6104S19.xVal x j := fun j => rfl
    rcases K6104S19.covers_slice (fun c hc j => K6104Base.getD_lt_of_forall_mem_lt (K6104Base.code_entries_ltQ c (K6104S19.group0_mem_fullCode c hc)) j) (fun c hc j => K6104Base.getD_lt_of_forall_mem_lt (K6104Base.code_entries_ltQ c (K6104S19.group1_mem_fullCode c hc)) j) (fun c hc j => K6104Base.getD_lt_of_forall_mem_lt (K6104Base.code_entries_ltQ c (K6104S19.group2_mem_fullCode c hc)) j) x ((hxeq 0).trans hv0) ((hxeq 1).trans hv1) with h0 | h1 | h2
    · obtain ⟨c, hc, hbound⟩ := h0
      refine ⟨c, K6104S19.group0_mem_fullCode c hc, ?_⟩
      have hmc := K6104S19.group0_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([3, 1]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([3, 1]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 2 := by
        have : ∀ j, xVal x (j + 2) = K6104S19.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K6104S19.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h1
      refine ⟨c, K6104S19.group1_mem_fullCode c hc, ?_⟩
      have hmc := K6104S19.group1_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([3, 1]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([3, 1]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 3 := by
        have : ∀ j, xVal x (j + 2) = K6104S19.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K6104S19.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h2
      refine ⟨c, K6104S19.group2_mem_fullCode c hc, ?_⟩
      have hmc := K6104S19.group2_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([3, 1]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([3, 1]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 4 := by
        have : ∀ j, xVal x (j + 2) = K6104S19.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K6104S19.matchCount] at hmc
      omega
  · -- leaf 20: vs=(3, 2)
    have hxeq : ∀ j, xVal x j = K6104S20.xVal x j := fun j => rfl
    rcases K6104S20.covers_slice (fun c hc j => K6104Base.getD_lt_of_forall_mem_lt (K6104Base.code_entries_ltQ c (K6104S20.group0_mem_fullCode c hc)) j) (fun c hc j => K6104Base.getD_lt_of_forall_mem_lt (K6104Base.code_entries_ltQ c (K6104S20.group1_mem_fullCode c hc)) j) (fun c hc j => K6104Base.getD_lt_of_forall_mem_lt (K6104Base.code_entries_ltQ c (K6104S20.group2_mem_fullCode c hc)) j) x ((hxeq 0).trans hv0) ((hxeq 1).trans hv1) with h0 | h1 | h2
    · obtain ⟨c, hc, hbound⟩ := h0
      refine ⟨c, K6104S20.group0_mem_fullCode c hc, ?_⟩
      have hmc := K6104S20.group0_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([3, 2]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([3, 2]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 2 := by
        have : ∀ j, xVal x (j + 2) = K6104S20.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K6104S20.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h1
      refine ⟨c, K6104S20.group1_mem_fullCode c hc, ?_⟩
      have hmc := K6104S20.group1_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([3, 2]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([3, 2]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 3 := by
        have : ∀ j, xVal x (j + 2) = K6104S20.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K6104S20.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h2
      refine ⟨c, K6104S20.group2_mem_fullCode c hc, ?_⟩
      have hmc := K6104S20.group2_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([3, 2]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([3, 2]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 4 := by
        have : ∀ j, xVal x (j + 2) = K6104S20.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K6104S20.matchCount] at hmc
      omega
  · -- leaf 21: vs=(3, 3)
    have hxeq : ∀ j, xVal x j = K6104S21.xVal x j := fun j => rfl
    rcases K6104S21.covers_slice (fun c hc j => K6104Base.getD_lt_of_forall_mem_lt (K6104Base.code_entries_ltQ c (K6104S21.group0_mem_fullCode c hc)) j) (fun c hc j => K6104Base.getD_lt_of_forall_mem_lt (K6104Base.code_entries_ltQ c (K6104S21.group1_mem_fullCode c hc)) j) (fun c hc j => K6104Base.getD_lt_of_forall_mem_lt (K6104Base.code_entries_ltQ c (K6104S21.group2_mem_fullCode c hc)) j) x ((hxeq 0).trans hv0) ((hxeq 1).trans hv1) with h0 | h1 | h2
    · obtain ⟨c, hc, hbound⟩ := h0
      refine ⟨c, K6104S21.group0_mem_fullCode c hc, ?_⟩
      have hmc := K6104S21.group0_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([3, 3]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([3, 3]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 2 := by
        have : ∀ j, xVal x (j + 2) = K6104S21.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K6104S21.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h1
      refine ⟨c, K6104S21.group1_mem_fullCode c hc, ?_⟩
      have hmc := K6104S21.group1_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([3, 3]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([3, 3]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 3 := by
        have : ∀ j, xVal x (j + 2) = K6104S21.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K6104S21.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h2
      refine ⟨c, K6104S21.group2_mem_fullCode c hc, ?_⟩
      have hmc := K6104S21.group2_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([3, 3]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([3, 3]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 4 := by
        have : ∀ j, xVal x (j + 2) = K6104S21.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K6104S21.matchCount] at hmc
      omega
  · -- leaf 22: vs=(3, 4)
    have hxeq : ∀ j, xVal x j = K6104S22.xVal x j := fun j => rfl
    rcases K6104S22.covers_slice (fun c hc j => K6104Base.getD_lt_of_forall_mem_lt (K6104Base.code_entries_ltQ c (K6104S22.group0_mem_fullCode c hc)) j) (fun c hc j => K6104Base.getD_lt_of_forall_mem_lt (K6104Base.code_entries_ltQ c (K6104S22.group1_mem_fullCode c hc)) j) (fun c hc j => K6104Base.getD_lt_of_forall_mem_lt (K6104Base.code_entries_ltQ c (K6104S22.group2_mem_fullCode c hc)) j) x ((hxeq 0).trans hv0) ((hxeq 1).trans hv1) with h0 | h1 | h2
    · obtain ⟨c, hc, hbound⟩ := h0
      refine ⟨c, K6104S22.group0_mem_fullCode c hc, ?_⟩
      have hmc := K6104S22.group0_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([3, 4]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([3, 4]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 2 := by
        have : ∀ j, xVal x (j + 2) = K6104S22.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K6104S22.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h1
      refine ⟨c, K6104S22.group1_mem_fullCode c hc, ?_⟩
      have hmc := K6104S22.group1_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([3, 4]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([3, 4]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 3 := by
        have : ∀ j, xVal x (j + 2) = K6104S22.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K6104S22.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h2
      refine ⟨c, K6104S22.group2_mem_fullCode c hc, ?_⟩
      have hmc := K6104S22.group2_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([3, 4]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([3, 4]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 4 := by
        have : ∀ j, xVal x (j + 2) = K6104S22.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K6104S22.matchCount] at hmc
      omega
  · -- leaf 23: vs=(3, 5)
    have hxeq : ∀ j, xVal x j = K6104S23.xVal x j := fun j => rfl
    rcases K6104S23.covers_slice (fun c hc j => K6104Base.getD_lt_of_forall_mem_lt (K6104Base.code_entries_ltQ c (K6104S23.group0_mem_fullCode c hc)) j) (fun c hc j => K6104Base.getD_lt_of_forall_mem_lt (K6104Base.code_entries_ltQ c (K6104S23.group1_mem_fullCode c hc)) j) (fun c hc j => K6104Base.getD_lt_of_forall_mem_lt (K6104Base.code_entries_ltQ c (K6104S23.group2_mem_fullCode c hc)) j) x ((hxeq 0).trans hv0) ((hxeq 1).trans hv1) with h0 | h1 | h2
    · obtain ⟨c, hc, hbound⟩ := h0
      refine ⟨c, K6104S23.group0_mem_fullCode c hc, ?_⟩
      have hmc := K6104S23.group0_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([3, 5]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([3, 5]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 2 := by
        have : ∀ j, xVal x (j + 2) = K6104S23.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K6104S23.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h1
      refine ⟨c, K6104S23.group1_mem_fullCode c hc, ?_⟩
      have hmc := K6104S23.group1_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([3, 5]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([3, 5]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 3 := by
        have : ∀ j, xVal x (j + 2) = K6104S23.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K6104S23.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h2
      refine ⟨c, K6104S23.group2_mem_fullCode c hc, ?_⟩
      have hmc := K6104S23.group2_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([3, 5]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([3, 5]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 4 := by
        have : ∀ j, xVal x (j + 2) = K6104S23.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K6104S23.matchCount] at hmc
      omega
  · -- leaf 24: vs=(4, 0)
    have hxeq : ∀ j, xVal x j = K6104S24.xVal x j := fun j => rfl
    rcases K6104S24.covers_slice (fun c hc j => K6104Base.getD_lt_of_forall_mem_lt (K6104Base.code_entries_ltQ c (K6104S24.group0_mem_fullCode c hc)) j) (fun c hc j => K6104Base.getD_lt_of_forall_mem_lt (K6104Base.code_entries_ltQ c (K6104S24.group1_mem_fullCode c hc)) j) (fun c hc j => K6104Base.getD_lt_of_forall_mem_lt (K6104Base.code_entries_ltQ c (K6104S24.group2_mem_fullCode c hc)) j) x ((hxeq 0).trans hv0) ((hxeq 1).trans hv1) with h0 | h1 | h2
    · obtain ⟨c, hc, hbound⟩ := h0
      refine ⟨c, K6104S24.group0_mem_fullCode c hc, ?_⟩
      have hmc := K6104S24.group0_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([4, 0]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([4, 0]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 2 := by
        have : ∀ j, xVal x (j + 2) = K6104S24.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K6104S24.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h1
      refine ⟨c, K6104S24.group1_mem_fullCode c hc, ?_⟩
      have hmc := K6104S24.group1_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([4, 0]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([4, 0]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 3 := by
        have : ∀ j, xVal x (j + 2) = K6104S24.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K6104S24.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h2
      refine ⟨c, K6104S24.group2_mem_fullCode c hc, ?_⟩
      have hmc := K6104S24.group2_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([4, 0]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([4, 0]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 4 := by
        have : ∀ j, xVal x (j + 2) = K6104S24.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K6104S24.matchCount] at hmc
      omega
  · -- leaf 25: vs=(4, 1)
    have hxeq : ∀ j, xVal x j = K6104S25.xVal x j := fun j => rfl
    rcases K6104S25.covers_slice (fun c hc j => K6104Base.getD_lt_of_forall_mem_lt (K6104Base.code_entries_ltQ c (K6104S25.group0_mem_fullCode c hc)) j) (fun c hc j => K6104Base.getD_lt_of_forall_mem_lt (K6104Base.code_entries_ltQ c (K6104S25.group1_mem_fullCode c hc)) j) (fun c hc j => K6104Base.getD_lt_of_forall_mem_lt (K6104Base.code_entries_ltQ c (K6104S25.group2_mem_fullCode c hc)) j) x ((hxeq 0).trans hv0) ((hxeq 1).trans hv1) with h0 | h1 | h2
    · obtain ⟨c, hc, hbound⟩ := h0
      refine ⟨c, K6104S25.group0_mem_fullCode c hc, ?_⟩
      have hmc := K6104S25.group0_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([4, 1]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([4, 1]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 2 := by
        have : ∀ j, xVal x (j + 2) = K6104S25.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K6104S25.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h1
      refine ⟨c, K6104S25.group1_mem_fullCode c hc, ?_⟩
      have hmc := K6104S25.group1_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([4, 1]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([4, 1]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 3 := by
        have : ∀ j, xVal x (j + 2) = K6104S25.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K6104S25.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h2
      refine ⟨c, K6104S25.group2_mem_fullCode c hc, ?_⟩
      have hmc := K6104S25.group2_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([4, 1]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([4, 1]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 4 := by
        have : ∀ j, xVal x (j + 2) = K6104S25.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K6104S25.matchCount] at hmc
      omega
  · -- leaf 26: vs=(4, 2)
    have hxeq : ∀ j, xVal x j = K6104S26.xVal x j := fun j => rfl
    rcases K6104S26.covers_slice (fun c hc j => K6104Base.getD_lt_of_forall_mem_lt (K6104Base.code_entries_ltQ c (K6104S26.group0_mem_fullCode c hc)) j) (fun c hc j => K6104Base.getD_lt_of_forall_mem_lt (K6104Base.code_entries_ltQ c (K6104S26.group1_mem_fullCode c hc)) j) (fun c hc j => K6104Base.getD_lt_of_forall_mem_lt (K6104Base.code_entries_ltQ c (K6104S26.group2_mem_fullCode c hc)) j) x ((hxeq 0).trans hv0) ((hxeq 1).trans hv1) with h0 | h1 | h2
    · obtain ⟨c, hc, hbound⟩ := h0
      refine ⟨c, K6104S26.group0_mem_fullCode c hc, ?_⟩
      have hmc := K6104S26.group0_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([4, 2]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([4, 2]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 2 := by
        have : ∀ j, xVal x (j + 2) = K6104S26.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K6104S26.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h1
      refine ⟨c, K6104S26.group1_mem_fullCode c hc, ?_⟩
      have hmc := K6104S26.group1_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([4, 2]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([4, 2]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 3 := by
        have : ∀ j, xVal x (j + 2) = K6104S26.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K6104S26.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h2
      refine ⟨c, K6104S26.group2_mem_fullCode c hc, ?_⟩
      have hmc := K6104S26.group2_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([4, 2]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([4, 2]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 4 := by
        have : ∀ j, xVal x (j + 2) = K6104S26.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K6104S26.matchCount] at hmc
      omega
  · -- leaf 27: vs=(4, 3)
    have hxeq : ∀ j, xVal x j = K6104S27.xVal x j := fun j => rfl
    rcases K6104S27.covers_slice (fun c hc j => K6104Base.getD_lt_of_forall_mem_lt (K6104Base.code_entries_ltQ c (K6104S27.group0_mem_fullCode c hc)) j) (fun c hc j => K6104Base.getD_lt_of_forall_mem_lt (K6104Base.code_entries_ltQ c (K6104S27.group1_mem_fullCode c hc)) j) (fun c hc j => K6104Base.getD_lt_of_forall_mem_lt (K6104Base.code_entries_ltQ c (K6104S27.group2_mem_fullCode c hc)) j) x ((hxeq 0).trans hv0) ((hxeq 1).trans hv1) with h0 | h1 | h2
    · obtain ⟨c, hc, hbound⟩ := h0
      refine ⟨c, K6104S27.group0_mem_fullCode c hc, ?_⟩
      have hmc := K6104S27.group0_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([4, 3]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([4, 3]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 2 := by
        have : ∀ j, xVal x (j + 2) = K6104S27.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K6104S27.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h1
      refine ⟨c, K6104S27.group1_mem_fullCode c hc, ?_⟩
      have hmc := K6104S27.group1_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([4, 3]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([4, 3]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 3 := by
        have : ∀ j, xVal x (j + 2) = K6104S27.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K6104S27.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h2
      refine ⟨c, K6104S27.group2_mem_fullCode c hc, ?_⟩
      have hmc := K6104S27.group2_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([4, 3]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([4, 3]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 4 := by
        have : ∀ j, xVal x (j + 2) = K6104S27.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K6104S27.matchCount] at hmc
      omega
  · -- leaf 28: vs=(4, 4)
    have hxeq : ∀ j, xVal x j = K6104S28.xVal x j := fun j => rfl
    rcases K6104S28.covers_slice (fun c hc j => K6104Base.getD_lt_of_forall_mem_lt (K6104Base.code_entries_ltQ c (K6104S28.group0_mem_fullCode c hc)) j) (fun c hc j => K6104Base.getD_lt_of_forall_mem_lt (K6104Base.code_entries_ltQ c (K6104S28.group1_mem_fullCode c hc)) j) (fun c hc j => K6104Base.getD_lt_of_forall_mem_lt (K6104Base.code_entries_ltQ c (K6104S28.group2_mem_fullCode c hc)) j) x ((hxeq 0).trans hv0) ((hxeq 1).trans hv1) with h0 | h1 | h2
    · obtain ⟨c, hc, hbound⟩ := h0
      refine ⟨c, K6104S28.group0_mem_fullCode c hc, ?_⟩
      have hmc := K6104S28.group0_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([4, 4]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([4, 4]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 2 := by
        have : ∀ j, xVal x (j + 2) = K6104S28.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K6104S28.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h1
      refine ⟨c, K6104S28.group1_mem_fullCode c hc, ?_⟩
      have hmc := K6104S28.group1_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([4, 4]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([4, 4]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 3 := by
        have : ∀ j, xVal x (j + 2) = K6104S28.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K6104S28.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h2
      refine ⟨c, K6104S28.group2_mem_fullCode c hc, ?_⟩
      have hmc := K6104S28.group2_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([4, 4]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([4, 4]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 4 := by
        have : ∀ j, xVal x (j + 2) = K6104S28.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K6104S28.matchCount] at hmc
      omega
  · -- leaf 29: vs=(4, 5)
    have hxeq : ∀ j, xVal x j = K6104S29.xVal x j := fun j => rfl
    rcases K6104S29.covers_slice (fun c hc j => K6104Base.getD_lt_of_forall_mem_lt (K6104Base.code_entries_ltQ c (K6104S29.group0_mem_fullCode c hc)) j) (fun c hc j => K6104Base.getD_lt_of_forall_mem_lt (K6104Base.code_entries_ltQ c (K6104S29.group1_mem_fullCode c hc)) j) (fun c hc j => K6104Base.getD_lt_of_forall_mem_lt (K6104Base.code_entries_ltQ c (K6104S29.group2_mem_fullCode c hc)) j) x ((hxeq 0).trans hv0) ((hxeq 1).trans hv1) with h0 | h1 | h2
    · obtain ⟨c, hc, hbound⟩ := h0
      refine ⟨c, K6104S29.group0_mem_fullCode c hc, ?_⟩
      have hmc := K6104S29.group0_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([4, 5]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([4, 5]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 2 := by
        have : ∀ j, xVal x (j + 2) = K6104S29.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K6104S29.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h1
      refine ⟨c, K6104S29.group1_mem_fullCode c hc, ?_⟩
      have hmc := K6104S29.group1_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([4, 5]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([4, 5]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 3 := by
        have : ∀ j, xVal x (j + 2) = K6104S29.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K6104S29.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h2
      refine ⟨c, K6104S29.group2_mem_fullCode c hc, ?_⟩
      have hmc := K6104S29.group2_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([4, 5]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([4, 5]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 4 := by
        have : ∀ j, xVal x (j + 2) = K6104S29.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K6104S29.matchCount] at hmc
      omega
  · -- leaf 30: vs=(5, 0)
    have hxeq : ∀ j, xVal x j = K6104S30.xVal x j := fun j => rfl
    rcases K6104S30.covers_slice (fun c hc j => K6104Base.getD_lt_of_forall_mem_lt (K6104Base.code_entries_ltQ c (K6104S30.group0_mem_fullCode c hc)) j) (fun c hc j => K6104Base.getD_lt_of_forall_mem_lt (K6104Base.code_entries_ltQ c (K6104S30.group1_mem_fullCode c hc)) j) (fun c hc j => K6104Base.getD_lt_of_forall_mem_lt (K6104Base.code_entries_ltQ c (K6104S30.group2_mem_fullCode c hc)) j) x ((hxeq 0).trans hv0) ((hxeq 1).trans hv1) with h0 | h1 | h2
    · obtain ⟨c, hc, hbound⟩ := h0
      refine ⟨c, K6104S30.group0_mem_fullCode c hc, ?_⟩
      have hmc := K6104S30.group0_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([5, 0]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([5, 0]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 2 := by
        have : ∀ j, xVal x (j + 2) = K6104S30.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K6104S30.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h1
      refine ⟨c, K6104S30.group1_mem_fullCode c hc, ?_⟩
      have hmc := K6104S30.group1_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([5, 0]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([5, 0]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 3 := by
        have : ∀ j, xVal x (j + 2) = K6104S30.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K6104S30.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h2
      refine ⟨c, K6104S30.group2_mem_fullCode c hc, ?_⟩
      have hmc := K6104S30.group2_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([5, 0]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([5, 0]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 4 := by
        have : ∀ j, xVal x (j + 2) = K6104S30.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K6104S30.matchCount] at hmc
      omega
  · -- leaf 31: vs=(5, 1)
    have hxeq : ∀ j, xVal x j = K6104S31.xVal x j := fun j => rfl
    rcases K6104S31.covers_slice (fun c hc j => K6104Base.getD_lt_of_forall_mem_lt (K6104Base.code_entries_ltQ c (K6104S31.group0_mem_fullCode c hc)) j) (fun c hc j => K6104Base.getD_lt_of_forall_mem_lt (K6104Base.code_entries_ltQ c (K6104S31.group1_mem_fullCode c hc)) j) (fun c hc j => K6104Base.getD_lt_of_forall_mem_lt (K6104Base.code_entries_ltQ c (K6104S31.group2_mem_fullCode c hc)) j) x ((hxeq 0).trans hv0) ((hxeq 1).trans hv1) with h0 | h1 | h2
    · obtain ⟨c, hc, hbound⟩ := h0
      refine ⟨c, K6104S31.group0_mem_fullCode c hc, ?_⟩
      have hmc := K6104S31.group0_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([5, 1]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([5, 1]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 2 := by
        have : ∀ j, xVal x (j + 2) = K6104S31.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K6104S31.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h1
      refine ⟨c, K6104S31.group1_mem_fullCode c hc, ?_⟩
      have hmc := K6104S31.group1_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([5, 1]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([5, 1]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 3 := by
        have : ∀ j, xVal x (j + 2) = K6104S31.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K6104S31.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h2
      refine ⟨c, K6104S31.group2_mem_fullCode c hc, ?_⟩
      have hmc := K6104S31.group2_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([5, 1]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([5, 1]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 4 := by
        have : ∀ j, xVal x (j + 2) = K6104S31.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K6104S31.matchCount] at hmc
      omega
  · -- leaf 32: vs=(5, 2)
    have hxeq : ∀ j, xVal x j = K6104S32.xVal x j := fun j => rfl
    rcases K6104S32.covers_slice (fun c hc j => K6104Base.getD_lt_of_forall_mem_lt (K6104Base.code_entries_ltQ c (K6104S32.group0_mem_fullCode c hc)) j) (fun c hc j => K6104Base.getD_lt_of_forall_mem_lt (K6104Base.code_entries_ltQ c (K6104S32.group1_mem_fullCode c hc)) j) (fun c hc j => K6104Base.getD_lt_of_forall_mem_lt (K6104Base.code_entries_ltQ c (K6104S32.group2_mem_fullCode c hc)) j) x ((hxeq 0).trans hv0) ((hxeq 1).trans hv1) with h0 | h1 | h2
    · obtain ⟨c, hc, hbound⟩ := h0
      refine ⟨c, K6104S32.group0_mem_fullCode c hc, ?_⟩
      have hmc := K6104S32.group0_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([5, 2]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([5, 2]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 2 := by
        have : ∀ j, xVal x (j + 2) = K6104S32.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K6104S32.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h1
      refine ⟨c, K6104S32.group1_mem_fullCode c hc, ?_⟩
      have hmc := K6104S32.group1_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([5, 2]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([5, 2]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 3 := by
        have : ∀ j, xVal x (j + 2) = K6104S32.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K6104S32.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h2
      refine ⟨c, K6104S32.group2_mem_fullCode c hc, ?_⟩
      have hmc := K6104S32.group2_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([5, 2]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([5, 2]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 4 := by
        have : ∀ j, xVal x (j + 2) = K6104S32.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K6104S32.matchCount] at hmc
      omega
  · -- leaf 33: vs=(5, 3)
    have hxeq : ∀ j, xVal x j = K6104S33.xVal x j := fun j => rfl
    rcases K6104S33.covers_slice (fun c hc j => K6104Base.getD_lt_of_forall_mem_lt (K6104Base.code_entries_ltQ c (K6104S33.group0_mem_fullCode c hc)) j) (fun c hc j => K6104Base.getD_lt_of_forall_mem_lt (K6104Base.code_entries_ltQ c (K6104S33.group1_mem_fullCode c hc)) j) (fun c hc j => K6104Base.getD_lt_of_forall_mem_lt (K6104Base.code_entries_ltQ c (K6104S33.group2_mem_fullCode c hc)) j) x ((hxeq 0).trans hv0) ((hxeq 1).trans hv1) with h0 | h1 | h2
    · obtain ⟨c, hc, hbound⟩ := h0
      refine ⟨c, K6104S33.group0_mem_fullCode c hc, ?_⟩
      have hmc := K6104S33.group0_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([5, 3]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([5, 3]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 2 := by
        have : ∀ j, xVal x (j + 2) = K6104S33.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K6104S33.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h1
      refine ⟨c, K6104S33.group1_mem_fullCode c hc, ?_⟩
      have hmc := K6104S33.group1_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([5, 3]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([5, 3]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 3 := by
        have : ∀ j, xVal x (j + 2) = K6104S33.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K6104S33.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h2
      refine ⟨c, K6104S33.group2_mem_fullCode c hc, ?_⟩
      have hmc := K6104S33.group2_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([5, 3]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([5, 3]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 4 := by
        have : ∀ j, xVal x (j + 2) = K6104S33.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K6104S33.matchCount] at hmc
      omega
  · -- leaf 34: vs=(5, 4)
    have hxeq : ∀ j, xVal x j = K6104S34.xVal x j := fun j => rfl
    rcases K6104S34.covers_slice (fun c hc j => K6104Base.getD_lt_of_forall_mem_lt (K6104Base.code_entries_ltQ c (K6104S34.group0_mem_fullCode c hc)) j) (fun c hc j => K6104Base.getD_lt_of_forall_mem_lt (K6104Base.code_entries_ltQ c (K6104S34.group1_mem_fullCode c hc)) j) (fun c hc j => K6104Base.getD_lt_of_forall_mem_lt (K6104Base.code_entries_ltQ c (K6104S34.group2_mem_fullCode c hc)) j) x ((hxeq 0).trans hv0) ((hxeq 1).trans hv1) with h0 | h1 | h2
    · obtain ⟨c, hc, hbound⟩ := h0
      refine ⟨c, K6104S34.group0_mem_fullCode c hc, ?_⟩
      have hmc := K6104S34.group0_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([5, 4]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([5, 4]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 2 := by
        have : ∀ j, xVal x (j + 2) = K6104S34.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K6104S34.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h1
      refine ⟨c, K6104S34.group1_mem_fullCode c hc, ?_⟩
      have hmc := K6104S34.group1_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([5, 4]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([5, 4]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 3 := by
        have : ∀ j, xVal x (j + 2) = K6104S34.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K6104S34.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h2
      refine ⟨c, K6104S34.group2_mem_fullCode c hc, ?_⟩
      have hmc := K6104S34.group2_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([5, 4]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([5, 4]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 4 := by
        have : ∀ j, xVal x (j + 2) = K6104S34.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K6104S34.matchCount] at hmc
      omega
  · -- leaf 35: vs=(5, 5)
    have hxeq : ∀ j, xVal x j = K6104S35.xVal x j := fun j => rfl
    rcases K6104S35.covers_slice (fun c hc j => K6104Base.getD_lt_of_forall_mem_lt (K6104Base.code_entries_ltQ c (K6104S35.group0_mem_fullCode c hc)) j) (fun c hc j => K6104Base.getD_lt_of_forall_mem_lt (K6104Base.code_entries_ltQ c (K6104S35.group1_mem_fullCode c hc)) j) (fun c hc j => K6104Base.getD_lt_of_forall_mem_lt (K6104Base.code_entries_ltQ c (K6104S35.group2_mem_fullCode c hc)) j) x ((hxeq 0).trans hv0) ((hxeq 1).trans hv1) with h0 | h1 | h2
    · obtain ⟨c, hc, hbound⟩ := h0
      refine ⟨c, K6104S35.group0_mem_fullCode c hc, ?_⟩
      have hmc := K6104S35.group0_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([5, 5]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([5, 5]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 2 := by
        have : ∀ j, xVal x (j + 2) = K6104S35.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K6104S35.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h1
      refine ⟨c, K6104S35.group1_mem_fullCode c hc, ?_⟩
      have hmc := K6104S35.group1_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([5, 5]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([5, 5]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 3 := by
        have : ∀ j, xVal x (j + 2) = K6104S35.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K6104S35.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h2
      refine ⟨c, K6104S35.group2_mem_fullCode c hc, ?_⟩
      have hmc := K6104S35.group2_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([5, 5]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([5, 5]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 4 := by
        have : ∀ j, xVal x (j + 2) = K6104S35.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K6104S35.matchCount] at hmc
      omega

end K6104Combine
end Database
end CoveringCodes
