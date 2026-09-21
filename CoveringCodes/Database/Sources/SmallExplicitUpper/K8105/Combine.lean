import CoveringCodes.Database.ExplicitCode
import CoveringCodes.Database.Source
import CoveringCodes.Database.Sources.Trivial
import CoveringCodes.Database.Sources.SmallExplicitUpper.K8105.Base
import CoveringCodes.Database.Sources.SmallExplicitUpper.K8105.S0
import CoveringCodes.Database.Sources.SmallExplicitUpper.K8105.S1
import CoveringCodes.Database.Sources.SmallExplicitUpper.K8105.S2
import CoveringCodes.Database.Sources.SmallExplicitUpper.K8105.S3
import CoveringCodes.Database.Sources.SmallExplicitUpper.K8105.S4
import CoveringCodes.Database.Sources.SmallExplicitUpper.K8105.S5
import CoveringCodes.Database.Sources.SmallExplicitUpper.K8105.S6
import CoveringCodes.Database.Sources.SmallExplicitUpper.K8105.S7
import CoveringCodes.Database.Sources.SmallExplicitUpper.K8105.S8
import CoveringCodes.Database.Sources.SmallExplicitUpper.K8105.S9
import CoveringCodes.Database.Sources.SmallExplicitUpper.K8105.S10
import CoveringCodes.Database.Sources.SmallExplicitUpper.K8105.S11
import CoveringCodes.Database.Sources.SmallExplicitUpper.K8105.S12
import CoveringCodes.Database.Sources.SmallExplicitUpper.K8105.S13
import CoveringCodes.Database.Sources.SmallExplicitUpper.K8105.S14
import CoveringCodes.Database.Sources.SmallExplicitUpper.K8105.S15
import CoveringCodes.Database.Sources.SmallExplicitUpper.K8105.S16
import CoveringCodes.Database.Sources.SmallExplicitUpper.K8105.S17
import CoveringCodes.Database.Sources.SmallExplicitUpper.K8105.S18
import CoveringCodes.Database.Sources.SmallExplicitUpper.K8105.S19
import CoveringCodes.Database.Sources.SmallExplicitUpper.K8105.S20
import CoveringCodes.Database.Sources.SmallExplicitUpper.K8105.S21
import CoveringCodes.Database.Sources.SmallExplicitUpper.K8105.S22
import CoveringCodes.Database.Sources.SmallExplicitUpper.K8105.S23
import CoveringCodes.Database.Sources.SmallExplicitUpper.K8105.S24
import CoveringCodes.Database.Sources.SmallExplicitUpper.K8105.S25
import CoveringCodes.Database.Sources.SmallExplicitUpper.K8105.S26
import CoveringCodes.Database.Sources.SmallExplicitUpper.K8105.S27
import CoveringCodes.Database.Sources.SmallExplicitUpper.K8105.S28
import CoveringCodes.Database.Sources.SmallExplicitUpper.K8105.S29
import CoveringCodes.Database.Sources.SmallExplicitUpper.K8105.S30
import CoveringCodes.Database.Sources.SmallExplicitUpper.K8105.S31
import CoveringCodes.Database.Sources.SmallExplicitUpper.K8105.S32
import CoveringCodes.Database.Sources.SmallExplicitUpper.K8105.S33
import CoveringCodes.Database.Sources.SmallExplicitUpper.K8105.S34
import CoveringCodes.Database.Sources.SmallExplicitUpper.K8105.S35
import CoveringCodes.Database.Sources.SmallExplicitUpper.K8105.S36
import CoveringCodes.Database.Sources.SmallExplicitUpper.K8105.S37
import CoveringCodes.Database.Sources.SmallExplicitUpper.K8105.S38
import CoveringCodes.Database.Sources.SmallExplicitUpper.K8105.S39
import CoveringCodes.Database.Sources.SmallExplicitUpper.K8105.S40
import CoveringCodes.Database.Sources.SmallExplicitUpper.K8105.S41
import CoveringCodes.Database.Sources.SmallExplicitUpper.K8105.S42
import CoveringCodes.Database.Sources.SmallExplicitUpper.K8105.S43
import CoveringCodes.Database.Sources.SmallExplicitUpper.K8105.S44
import CoveringCodes.Database.Sources.SmallExplicitUpper.K8105.S45
import CoveringCodes.Database.Sources.SmallExplicitUpper.K8105.S46
import CoveringCodes.Database.Sources.SmallExplicitUpper.K8105.S47
import CoveringCodes.Database.Sources.SmallExplicitUpper.K8105.S48
import CoveringCodes.Database.Sources.SmallExplicitUpper.K8105.S49
import CoveringCodes.Database.Sources.SmallExplicitUpper.K8105.S50
import CoveringCodes.Database.Sources.SmallExplicitUpper.K8105.S51
import CoveringCodes.Database.Sources.SmallExplicitUpper.K8105.S52
import CoveringCodes.Database.Sources.SmallExplicitUpper.K8105.S53
import CoveringCodes.Database.Sources.SmallExplicitUpper.K8105.S54
import CoveringCodes.Database.Sources.SmallExplicitUpper.K8105.S55
import CoveringCodes.Database.Sources.SmallExplicitUpper.K8105.S56
import CoveringCodes.Database.Sources.SmallExplicitUpper.K8105.S57
import CoveringCodes.Database.Sources.SmallExplicitUpper.K8105.S58
import CoveringCodes.Database.Sources.SmallExplicitUpper.K8105.S59
import CoveringCodes.Database.Sources.SmallExplicitUpper.K8105.S60
import CoveringCodes.Database.Sources.SmallExplicitUpper.K8105.S61
import CoveringCodes.Database.Sources.SmallExplicitUpper.K8105.S62
import CoveringCodes.Database.Sources.SmallExplicitUpper.K8105.S63

/-!
# Combining the 64 partition slices into a full K_8(10,5) proof

Case-splits on `xVal x 0, ..., xVal x 1` (K=2 nested `interval_cases`,
q^K = 64 leaves) and dispatches each leaf to the slice module that
proved it, then converts each slice's "distance over the positions beyond
the fixed prefix" result back to the project's usual "distance over all
10 positions" statement via `filter_range_add_len` (peeling the K-prefix
off `List.range 10`) plus each group's `matchCount` fact.
-/

namespace CoveringCodes
namespace Database
namespace K8105Combine

def xVal (x : QaryWord 8 10) (j : Nat) : Nat :=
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

theorem xVal_lt (x : QaryWord 8 10) (j : Nat) (hj : j < 10) : xVal x j < 8 := by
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
theorem prefix_mismatch_count (x : QaryWord 8 10) (c vs : List Nat)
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

def covers_goal (x : QaryWord 8 10) : Prop :=
  ∃ c ∈ K8105Base.fullCode,
    ((List.range 10).filter (fun j => decide (xVal x j ≠ c.getD j 0))).length ≤ 5

set_option maxHeartbeats 1000000 in
theorem covers (x : QaryWord 8 10) : covers_goal x := by
  unfold covers_goal
  have hb0 := xVal_lt x 0 (by omega)
  have hb1 := xVal_lt x 1 (by omega)
  interval_cases hv0 : xVal x 0
  all_goals interval_cases hv1 : xVal x 1
  · -- leaf 0: vs=(0, 0)
    have hxeq : ∀ j, xVal x j = K8105S0.xVal x j := fun j => rfl
    rcases K8105S0.covers_slice (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S0.group0_mem_fullCode c hc)) j) (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S0.group1_mem_fullCode c hc)) j) (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S0.group2_mem_fullCode c hc)) j) x ((hxeq 0).trans hv0) ((hxeq 1).trans hv1) with h0 | h1 | h2
    · obtain ⟨c, hc, hbound⟩ := h0
      refine ⟨c, K8105S0.group0_mem_fullCode c hc, ?_⟩
      have hmc := K8105S0.group0_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([0, 0]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([0, 0]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 3 := by
        have : ∀ j, xVal x (j + 2) = K8105S0.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S0.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h1
      refine ⟨c, K8105S0.group1_mem_fullCode c hc, ?_⟩
      have hmc := K8105S0.group1_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([0, 0]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([0, 0]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 4 := by
        have : ∀ j, xVal x (j + 2) = K8105S0.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S0.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h2
      refine ⟨c, K8105S0.group2_mem_fullCode c hc, ?_⟩
      have hmc := K8105S0.group2_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([0, 0]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([0, 0]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 5 := by
        have : ∀ j, xVal x (j + 2) = K8105S0.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S0.matchCount] at hmc
      omega
  · -- leaf 1: vs=(0, 1)
    have hxeq : ∀ j, xVal x j = K8105S1.xVal x j := fun j => rfl
    rcases K8105S1.covers_slice (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S1.group0_mem_fullCode c hc)) j) (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S1.group1_mem_fullCode c hc)) j) (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S1.group2_mem_fullCode c hc)) j) x ((hxeq 0).trans hv0) ((hxeq 1).trans hv1) with h0 | h1 | h2
    · obtain ⟨c, hc, hbound⟩ := h0
      refine ⟨c, K8105S1.group0_mem_fullCode c hc, ?_⟩
      have hmc := K8105S1.group0_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([0, 1]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([0, 1]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 3 := by
        have : ∀ j, xVal x (j + 2) = K8105S1.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S1.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h1
      refine ⟨c, K8105S1.group1_mem_fullCode c hc, ?_⟩
      have hmc := K8105S1.group1_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([0, 1]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([0, 1]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 4 := by
        have : ∀ j, xVal x (j + 2) = K8105S1.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S1.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h2
      refine ⟨c, K8105S1.group2_mem_fullCode c hc, ?_⟩
      have hmc := K8105S1.group2_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([0, 1]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([0, 1]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 5 := by
        have : ∀ j, xVal x (j + 2) = K8105S1.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S1.matchCount] at hmc
      omega
  · -- leaf 2: vs=(0, 2)
    have hxeq : ∀ j, xVal x j = K8105S2.xVal x j := fun j => rfl
    rcases K8105S2.covers_slice (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S2.group0_mem_fullCode c hc)) j) (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S2.group1_mem_fullCode c hc)) j) (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S2.group2_mem_fullCode c hc)) j) x ((hxeq 0).trans hv0) ((hxeq 1).trans hv1) with h0 | h1 | h2
    · obtain ⟨c, hc, hbound⟩ := h0
      refine ⟨c, K8105S2.group0_mem_fullCode c hc, ?_⟩
      have hmc := K8105S2.group0_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([0, 2]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([0, 2]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 3 := by
        have : ∀ j, xVal x (j + 2) = K8105S2.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S2.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h1
      refine ⟨c, K8105S2.group1_mem_fullCode c hc, ?_⟩
      have hmc := K8105S2.group1_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([0, 2]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([0, 2]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 4 := by
        have : ∀ j, xVal x (j + 2) = K8105S2.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S2.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h2
      refine ⟨c, K8105S2.group2_mem_fullCode c hc, ?_⟩
      have hmc := K8105S2.group2_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([0, 2]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([0, 2]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 5 := by
        have : ∀ j, xVal x (j + 2) = K8105S2.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S2.matchCount] at hmc
      omega
  · -- leaf 3: vs=(0, 3)
    have hxeq : ∀ j, xVal x j = K8105S3.xVal x j := fun j => rfl
    rcases K8105S3.covers_slice (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S3.group0_mem_fullCode c hc)) j) (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S3.group1_mem_fullCode c hc)) j) (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S3.group2_mem_fullCode c hc)) j) x ((hxeq 0).trans hv0) ((hxeq 1).trans hv1) with h0 | h1 | h2
    · obtain ⟨c, hc, hbound⟩ := h0
      refine ⟨c, K8105S3.group0_mem_fullCode c hc, ?_⟩
      have hmc := K8105S3.group0_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([0, 3]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([0, 3]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 3 := by
        have : ∀ j, xVal x (j + 2) = K8105S3.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S3.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h1
      refine ⟨c, K8105S3.group1_mem_fullCode c hc, ?_⟩
      have hmc := K8105S3.group1_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([0, 3]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([0, 3]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 4 := by
        have : ∀ j, xVal x (j + 2) = K8105S3.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S3.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h2
      refine ⟨c, K8105S3.group2_mem_fullCode c hc, ?_⟩
      have hmc := K8105S3.group2_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([0, 3]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([0, 3]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 5 := by
        have : ∀ j, xVal x (j + 2) = K8105S3.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S3.matchCount] at hmc
      omega
  · -- leaf 4: vs=(0, 4)
    have hxeq : ∀ j, xVal x j = K8105S4.xVal x j := fun j => rfl
    rcases K8105S4.covers_slice (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S4.group0_mem_fullCode c hc)) j) (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S4.group1_mem_fullCode c hc)) j) (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S4.group2_mem_fullCode c hc)) j) x ((hxeq 0).trans hv0) ((hxeq 1).trans hv1) with h0 | h1 | h2
    · obtain ⟨c, hc, hbound⟩ := h0
      refine ⟨c, K8105S4.group0_mem_fullCode c hc, ?_⟩
      have hmc := K8105S4.group0_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([0, 4]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([0, 4]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 3 := by
        have : ∀ j, xVal x (j + 2) = K8105S4.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S4.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h1
      refine ⟨c, K8105S4.group1_mem_fullCode c hc, ?_⟩
      have hmc := K8105S4.group1_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([0, 4]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([0, 4]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 4 := by
        have : ∀ j, xVal x (j + 2) = K8105S4.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S4.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h2
      refine ⟨c, K8105S4.group2_mem_fullCode c hc, ?_⟩
      have hmc := K8105S4.group2_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([0, 4]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([0, 4]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 5 := by
        have : ∀ j, xVal x (j + 2) = K8105S4.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S4.matchCount] at hmc
      omega
  · -- leaf 5: vs=(0, 5)
    have hxeq : ∀ j, xVal x j = K8105S5.xVal x j := fun j => rfl
    rcases K8105S5.covers_slice (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S5.group0_mem_fullCode c hc)) j) (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S5.group1_mem_fullCode c hc)) j) (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S5.group2_mem_fullCode c hc)) j) x ((hxeq 0).trans hv0) ((hxeq 1).trans hv1) with h0 | h1 | h2
    · obtain ⟨c, hc, hbound⟩ := h0
      refine ⟨c, K8105S5.group0_mem_fullCode c hc, ?_⟩
      have hmc := K8105S5.group0_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([0, 5]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([0, 5]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 3 := by
        have : ∀ j, xVal x (j + 2) = K8105S5.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S5.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h1
      refine ⟨c, K8105S5.group1_mem_fullCode c hc, ?_⟩
      have hmc := K8105S5.group1_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([0, 5]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([0, 5]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 4 := by
        have : ∀ j, xVal x (j + 2) = K8105S5.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S5.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h2
      refine ⟨c, K8105S5.group2_mem_fullCode c hc, ?_⟩
      have hmc := K8105S5.group2_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([0, 5]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([0, 5]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 5 := by
        have : ∀ j, xVal x (j + 2) = K8105S5.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S5.matchCount] at hmc
      omega
  · -- leaf 6: vs=(0, 6)
    have hxeq : ∀ j, xVal x j = K8105S6.xVal x j := fun j => rfl
    rcases K8105S6.covers_slice (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S6.group0_mem_fullCode c hc)) j) (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S6.group1_mem_fullCode c hc)) j) (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S6.group2_mem_fullCode c hc)) j) x ((hxeq 0).trans hv0) ((hxeq 1).trans hv1) with h0 | h1 | h2
    · obtain ⟨c, hc, hbound⟩ := h0
      refine ⟨c, K8105S6.group0_mem_fullCode c hc, ?_⟩
      have hmc := K8105S6.group0_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([0, 6]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([0, 6]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 3 := by
        have : ∀ j, xVal x (j + 2) = K8105S6.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S6.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h1
      refine ⟨c, K8105S6.group1_mem_fullCode c hc, ?_⟩
      have hmc := K8105S6.group1_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([0, 6]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([0, 6]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 4 := by
        have : ∀ j, xVal x (j + 2) = K8105S6.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S6.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h2
      refine ⟨c, K8105S6.group2_mem_fullCode c hc, ?_⟩
      have hmc := K8105S6.group2_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([0, 6]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([0, 6]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 5 := by
        have : ∀ j, xVal x (j + 2) = K8105S6.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S6.matchCount] at hmc
      omega
  · -- leaf 7: vs=(0, 7)
    have hxeq : ∀ j, xVal x j = K8105S7.xVal x j := fun j => rfl
    rcases K8105S7.covers_slice (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S7.group0_mem_fullCode c hc)) j) (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S7.group1_mem_fullCode c hc)) j) (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S7.group2_mem_fullCode c hc)) j) x ((hxeq 0).trans hv0) ((hxeq 1).trans hv1) with h0 | h1 | h2
    · obtain ⟨c, hc, hbound⟩ := h0
      refine ⟨c, K8105S7.group0_mem_fullCode c hc, ?_⟩
      have hmc := K8105S7.group0_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([0, 7]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([0, 7]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 3 := by
        have : ∀ j, xVal x (j + 2) = K8105S7.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S7.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h1
      refine ⟨c, K8105S7.group1_mem_fullCode c hc, ?_⟩
      have hmc := K8105S7.group1_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([0, 7]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([0, 7]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 4 := by
        have : ∀ j, xVal x (j + 2) = K8105S7.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S7.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h2
      refine ⟨c, K8105S7.group2_mem_fullCode c hc, ?_⟩
      have hmc := K8105S7.group2_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([0, 7]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([0, 7]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 5 := by
        have : ∀ j, xVal x (j + 2) = K8105S7.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S7.matchCount] at hmc
      omega
  · -- leaf 8: vs=(1, 0)
    have hxeq : ∀ j, xVal x j = K8105S8.xVal x j := fun j => rfl
    rcases K8105S8.covers_slice (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S8.group0_mem_fullCode c hc)) j) (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S8.group1_mem_fullCode c hc)) j) (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S8.group2_mem_fullCode c hc)) j) x ((hxeq 0).trans hv0) ((hxeq 1).trans hv1) with h0 | h1 | h2
    · obtain ⟨c, hc, hbound⟩ := h0
      refine ⟨c, K8105S8.group0_mem_fullCode c hc, ?_⟩
      have hmc := K8105S8.group0_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([1, 0]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([1, 0]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 3 := by
        have : ∀ j, xVal x (j + 2) = K8105S8.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S8.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h1
      refine ⟨c, K8105S8.group1_mem_fullCode c hc, ?_⟩
      have hmc := K8105S8.group1_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([1, 0]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([1, 0]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 4 := by
        have : ∀ j, xVal x (j + 2) = K8105S8.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S8.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h2
      refine ⟨c, K8105S8.group2_mem_fullCode c hc, ?_⟩
      have hmc := K8105S8.group2_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([1, 0]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([1, 0]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 5 := by
        have : ∀ j, xVal x (j + 2) = K8105S8.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S8.matchCount] at hmc
      omega
  · -- leaf 9: vs=(1, 1)
    have hxeq : ∀ j, xVal x j = K8105S9.xVal x j := fun j => rfl
    rcases K8105S9.covers_slice (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S9.group0_mem_fullCode c hc)) j) (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S9.group1_mem_fullCode c hc)) j) (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S9.group2_mem_fullCode c hc)) j) x ((hxeq 0).trans hv0) ((hxeq 1).trans hv1) with h0 | h1 | h2
    · obtain ⟨c, hc, hbound⟩ := h0
      refine ⟨c, K8105S9.group0_mem_fullCode c hc, ?_⟩
      have hmc := K8105S9.group0_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([1, 1]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([1, 1]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 3 := by
        have : ∀ j, xVal x (j + 2) = K8105S9.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S9.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h1
      refine ⟨c, K8105S9.group1_mem_fullCode c hc, ?_⟩
      have hmc := K8105S9.group1_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([1, 1]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([1, 1]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 4 := by
        have : ∀ j, xVal x (j + 2) = K8105S9.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S9.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h2
      refine ⟨c, K8105S9.group2_mem_fullCode c hc, ?_⟩
      have hmc := K8105S9.group2_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([1, 1]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([1, 1]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 5 := by
        have : ∀ j, xVal x (j + 2) = K8105S9.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S9.matchCount] at hmc
      omega
  · -- leaf 10: vs=(1, 2)
    have hxeq : ∀ j, xVal x j = K8105S10.xVal x j := fun j => rfl
    rcases K8105S10.covers_slice (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S10.group0_mem_fullCode c hc)) j) (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S10.group1_mem_fullCode c hc)) j) (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S10.group2_mem_fullCode c hc)) j) x ((hxeq 0).trans hv0) ((hxeq 1).trans hv1) with h0 | h1 | h2
    · obtain ⟨c, hc, hbound⟩ := h0
      refine ⟨c, K8105S10.group0_mem_fullCode c hc, ?_⟩
      have hmc := K8105S10.group0_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([1, 2]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([1, 2]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 3 := by
        have : ∀ j, xVal x (j + 2) = K8105S10.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S10.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h1
      refine ⟨c, K8105S10.group1_mem_fullCode c hc, ?_⟩
      have hmc := K8105S10.group1_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([1, 2]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([1, 2]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 4 := by
        have : ∀ j, xVal x (j + 2) = K8105S10.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S10.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h2
      refine ⟨c, K8105S10.group2_mem_fullCode c hc, ?_⟩
      have hmc := K8105S10.group2_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([1, 2]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([1, 2]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 5 := by
        have : ∀ j, xVal x (j + 2) = K8105S10.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S10.matchCount] at hmc
      omega
  · -- leaf 11: vs=(1, 3)
    have hxeq : ∀ j, xVal x j = K8105S11.xVal x j := fun j => rfl
    rcases K8105S11.covers_slice (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S11.group0_mem_fullCode c hc)) j) (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S11.group1_mem_fullCode c hc)) j) (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S11.group2_mem_fullCode c hc)) j) x ((hxeq 0).trans hv0) ((hxeq 1).trans hv1) with h0 | h1 | h2
    · obtain ⟨c, hc, hbound⟩ := h0
      refine ⟨c, K8105S11.group0_mem_fullCode c hc, ?_⟩
      have hmc := K8105S11.group0_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([1, 3]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([1, 3]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 3 := by
        have : ∀ j, xVal x (j + 2) = K8105S11.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S11.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h1
      refine ⟨c, K8105S11.group1_mem_fullCode c hc, ?_⟩
      have hmc := K8105S11.group1_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([1, 3]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([1, 3]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 4 := by
        have : ∀ j, xVal x (j + 2) = K8105S11.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S11.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h2
      refine ⟨c, K8105S11.group2_mem_fullCode c hc, ?_⟩
      have hmc := K8105S11.group2_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([1, 3]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([1, 3]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 5 := by
        have : ∀ j, xVal x (j + 2) = K8105S11.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S11.matchCount] at hmc
      omega
  · -- leaf 12: vs=(1, 4)
    have hxeq : ∀ j, xVal x j = K8105S12.xVal x j := fun j => rfl
    rcases K8105S12.covers_slice (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S12.group0_mem_fullCode c hc)) j) (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S12.group1_mem_fullCode c hc)) j) (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S12.group2_mem_fullCode c hc)) j) x ((hxeq 0).trans hv0) ((hxeq 1).trans hv1) with h0 | h1 | h2
    · obtain ⟨c, hc, hbound⟩ := h0
      refine ⟨c, K8105S12.group0_mem_fullCode c hc, ?_⟩
      have hmc := K8105S12.group0_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([1, 4]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([1, 4]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 3 := by
        have : ∀ j, xVal x (j + 2) = K8105S12.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S12.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h1
      refine ⟨c, K8105S12.group1_mem_fullCode c hc, ?_⟩
      have hmc := K8105S12.group1_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([1, 4]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([1, 4]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 4 := by
        have : ∀ j, xVal x (j + 2) = K8105S12.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S12.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h2
      refine ⟨c, K8105S12.group2_mem_fullCode c hc, ?_⟩
      have hmc := K8105S12.group2_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([1, 4]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([1, 4]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 5 := by
        have : ∀ j, xVal x (j + 2) = K8105S12.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S12.matchCount] at hmc
      omega
  · -- leaf 13: vs=(1, 5)
    have hxeq : ∀ j, xVal x j = K8105S13.xVal x j := fun j => rfl
    rcases K8105S13.covers_slice (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S13.group0_mem_fullCode c hc)) j) (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S13.group1_mem_fullCode c hc)) j) (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S13.group2_mem_fullCode c hc)) j) x ((hxeq 0).trans hv0) ((hxeq 1).trans hv1) with h0 | h1 | h2
    · obtain ⟨c, hc, hbound⟩ := h0
      refine ⟨c, K8105S13.group0_mem_fullCode c hc, ?_⟩
      have hmc := K8105S13.group0_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([1, 5]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([1, 5]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 3 := by
        have : ∀ j, xVal x (j + 2) = K8105S13.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S13.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h1
      refine ⟨c, K8105S13.group1_mem_fullCode c hc, ?_⟩
      have hmc := K8105S13.group1_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([1, 5]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([1, 5]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 4 := by
        have : ∀ j, xVal x (j + 2) = K8105S13.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S13.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h2
      refine ⟨c, K8105S13.group2_mem_fullCode c hc, ?_⟩
      have hmc := K8105S13.group2_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([1, 5]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([1, 5]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 5 := by
        have : ∀ j, xVal x (j + 2) = K8105S13.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S13.matchCount] at hmc
      omega
  · -- leaf 14: vs=(1, 6)
    have hxeq : ∀ j, xVal x j = K8105S14.xVal x j := fun j => rfl
    rcases K8105S14.covers_slice (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S14.group0_mem_fullCode c hc)) j) (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S14.group1_mem_fullCode c hc)) j) (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S14.group2_mem_fullCode c hc)) j) x ((hxeq 0).trans hv0) ((hxeq 1).trans hv1) with h0 | h1 | h2
    · obtain ⟨c, hc, hbound⟩ := h0
      refine ⟨c, K8105S14.group0_mem_fullCode c hc, ?_⟩
      have hmc := K8105S14.group0_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([1, 6]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([1, 6]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 3 := by
        have : ∀ j, xVal x (j + 2) = K8105S14.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S14.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h1
      refine ⟨c, K8105S14.group1_mem_fullCode c hc, ?_⟩
      have hmc := K8105S14.group1_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([1, 6]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([1, 6]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 4 := by
        have : ∀ j, xVal x (j + 2) = K8105S14.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S14.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h2
      refine ⟨c, K8105S14.group2_mem_fullCode c hc, ?_⟩
      have hmc := K8105S14.group2_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([1, 6]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([1, 6]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 5 := by
        have : ∀ j, xVal x (j + 2) = K8105S14.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S14.matchCount] at hmc
      omega
  · -- leaf 15: vs=(1, 7)
    have hxeq : ∀ j, xVal x j = K8105S15.xVal x j := fun j => rfl
    rcases K8105S15.covers_slice (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S15.group0_mem_fullCode c hc)) j) (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S15.group1_mem_fullCode c hc)) j) (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S15.group2_mem_fullCode c hc)) j) x ((hxeq 0).trans hv0) ((hxeq 1).trans hv1) with h0 | h1 | h2
    · obtain ⟨c, hc, hbound⟩ := h0
      refine ⟨c, K8105S15.group0_mem_fullCode c hc, ?_⟩
      have hmc := K8105S15.group0_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([1, 7]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([1, 7]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 3 := by
        have : ∀ j, xVal x (j + 2) = K8105S15.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S15.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h1
      refine ⟨c, K8105S15.group1_mem_fullCode c hc, ?_⟩
      have hmc := K8105S15.group1_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([1, 7]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([1, 7]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 4 := by
        have : ∀ j, xVal x (j + 2) = K8105S15.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S15.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h2
      refine ⟨c, K8105S15.group2_mem_fullCode c hc, ?_⟩
      have hmc := K8105S15.group2_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([1, 7]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([1, 7]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 5 := by
        have : ∀ j, xVal x (j + 2) = K8105S15.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S15.matchCount] at hmc
      omega
  · -- leaf 16: vs=(2, 0)
    have hxeq : ∀ j, xVal x j = K8105S16.xVal x j := fun j => rfl
    rcases K8105S16.covers_slice (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S16.group0_mem_fullCode c hc)) j) (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S16.group1_mem_fullCode c hc)) j) (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S16.group2_mem_fullCode c hc)) j) x ((hxeq 0).trans hv0) ((hxeq 1).trans hv1) with h0 | h1 | h2
    · obtain ⟨c, hc, hbound⟩ := h0
      refine ⟨c, K8105S16.group0_mem_fullCode c hc, ?_⟩
      have hmc := K8105S16.group0_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([2, 0]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([2, 0]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 3 := by
        have : ∀ j, xVal x (j + 2) = K8105S16.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S16.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h1
      refine ⟨c, K8105S16.group1_mem_fullCode c hc, ?_⟩
      have hmc := K8105S16.group1_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([2, 0]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([2, 0]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 4 := by
        have : ∀ j, xVal x (j + 2) = K8105S16.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S16.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h2
      refine ⟨c, K8105S16.group2_mem_fullCode c hc, ?_⟩
      have hmc := K8105S16.group2_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([2, 0]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([2, 0]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 5 := by
        have : ∀ j, xVal x (j + 2) = K8105S16.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S16.matchCount] at hmc
      omega
  · -- leaf 17: vs=(2, 1)
    have hxeq : ∀ j, xVal x j = K8105S17.xVal x j := fun j => rfl
    rcases K8105S17.covers_slice (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S17.group0_mem_fullCode c hc)) j) (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S17.group1_mem_fullCode c hc)) j) (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S17.group2_mem_fullCode c hc)) j) x ((hxeq 0).trans hv0) ((hxeq 1).trans hv1) with h0 | h1 | h2
    · obtain ⟨c, hc, hbound⟩ := h0
      refine ⟨c, K8105S17.group0_mem_fullCode c hc, ?_⟩
      have hmc := K8105S17.group0_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([2, 1]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([2, 1]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 3 := by
        have : ∀ j, xVal x (j + 2) = K8105S17.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S17.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h1
      refine ⟨c, K8105S17.group1_mem_fullCode c hc, ?_⟩
      have hmc := K8105S17.group1_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([2, 1]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([2, 1]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 4 := by
        have : ∀ j, xVal x (j + 2) = K8105S17.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S17.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h2
      refine ⟨c, K8105S17.group2_mem_fullCode c hc, ?_⟩
      have hmc := K8105S17.group2_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([2, 1]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([2, 1]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 5 := by
        have : ∀ j, xVal x (j + 2) = K8105S17.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S17.matchCount] at hmc
      omega
  · -- leaf 18: vs=(2, 2)
    have hxeq : ∀ j, xVal x j = K8105S18.xVal x j := fun j => rfl
    rcases K8105S18.covers_slice (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S18.group0_mem_fullCode c hc)) j) (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S18.group1_mem_fullCode c hc)) j) (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S18.group2_mem_fullCode c hc)) j) x ((hxeq 0).trans hv0) ((hxeq 1).trans hv1) with h0 | h1 | h2
    · obtain ⟨c, hc, hbound⟩ := h0
      refine ⟨c, K8105S18.group0_mem_fullCode c hc, ?_⟩
      have hmc := K8105S18.group0_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([2, 2]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([2, 2]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 3 := by
        have : ∀ j, xVal x (j + 2) = K8105S18.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S18.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h1
      refine ⟨c, K8105S18.group1_mem_fullCode c hc, ?_⟩
      have hmc := K8105S18.group1_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([2, 2]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([2, 2]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 4 := by
        have : ∀ j, xVal x (j + 2) = K8105S18.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S18.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h2
      refine ⟨c, K8105S18.group2_mem_fullCode c hc, ?_⟩
      have hmc := K8105S18.group2_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([2, 2]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([2, 2]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 5 := by
        have : ∀ j, xVal x (j + 2) = K8105S18.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S18.matchCount] at hmc
      omega
  · -- leaf 19: vs=(2, 3)
    have hxeq : ∀ j, xVal x j = K8105S19.xVal x j := fun j => rfl
    rcases K8105S19.covers_slice (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S19.group0_mem_fullCode c hc)) j) (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S19.group1_mem_fullCode c hc)) j) (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S19.group2_mem_fullCode c hc)) j) x ((hxeq 0).trans hv0) ((hxeq 1).trans hv1) with h0 | h1 | h2
    · obtain ⟨c, hc, hbound⟩ := h0
      refine ⟨c, K8105S19.group0_mem_fullCode c hc, ?_⟩
      have hmc := K8105S19.group0_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([2, 3]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([2, 3]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 3 := by
        have : ∀ j, xVal x (j + 2) = K8105S19.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S19.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h1
      refine ⟨c, K8105S19.group1_mem_fullCode c hc, ?_⟩
      have hmc := K8105S19.group1_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([2, 3]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([2, 3]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 4 := by
        have : ∀ j, xVal x (j + 2) = K8105S19.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S19.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h2
      refine ⟨c, K8105S19.group2_mem_fullCode c hc, ?_⟩
      have hmc := K8105S19.group2_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([2, 3]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([2, 3]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 5 := by
        have : ∀ j, xVal x (j + 2) = K8105S19.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S19.matchCount] at hmc
      omega
  · -- leaf 20: vs=(2, 4)
    have hxeq : ∀ j, xVal x j = K8105S20.xVal x j := fun j => rfl
    rcases K8105S20.covers_slice (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S20.group0_mem_fullCode c hc)) j) (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S20.group1_mem_fullCode c hc)) j) (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S20.group2_mem_fullCode c hc)) j) x ((hxeq 0).trans hv0) ((hxeq 1).trans hv1) with h0 | h1 | h2
    · obtain ⟨c, hc, hbound⟩ := h0
      refine ⟨c, K8105S20.group0_mem_fullCode c hc, ?_⟩
      have hmc := K8105S20.group0_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([2, 4]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([2, 4]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 3 := by
        have : ∀ j, xVal x (j + 2) = K8105S20.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S20.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h1
      refine ⟨c, K8105S20.group1_mem_fullCode c hc, ?_⟩
      have hmc := K8105S20.group1_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([2, 4]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([2, 4]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 4 := by
        have : ∀ j, xVal x (j + 2) = K8105S20.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S20.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h2
      refine ⟨c, K8105S20.group2_mem_fullCode c hc, ?_⟩
      have hmc := K8105S20.group2_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([2, 4]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([2, 4]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 5 := by
        have : ∀ j, xVal x (j + 2) = K8105S20.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S20.matchCount] at hmc
      omega
  · -- leaf 21: vs=(2, 5)
    have hxeq : ∀ j, xVal x j = K8105S21.xVal x j := fun j => rfl
    rcases K8105S21.covers_slice (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S21.group0_mem_fullCode c hc)) j) (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S21.group1_mem_fullCode c hc)) j) (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S21.group2_mem_fullCode c hc)) j) x ((hxeq 0).trans hv0) ((hxeq 1).trans hv1) with h0 | h1 | h2
    · obtain ⟨c, hc, hbound⟩ := h0
      refine ⟨c, K8105S21.group0_mem_fullCode c hc, ?_⟩
      have hmc := K8105S21.group0_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([2, 5]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([2, 5]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 3 := by
        have : ∀ j, xVal x (j + 2) = K8105S21.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S21.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h1
      refine ⟨c, K8105S21.group1_mem_fullCode c hc, ?_⟩
      have hmc := K8105S21.group1_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([2, 5]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([2, 5]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 4 := by
        have : ∀ j, xVal x (j + 2) = K8105S21.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S21.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h2
      refine ⟨c, K8105S21.group2_mem_fullCode c hc, ?_⟩
      have hmc := K8105S21.group2_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([2, 5]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([2, 5]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 5 := by
        have : ∀ j, xVal x (j + 2) = K8105S21.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S21.matchCount] at hmc
      omega
  · -- leaf 22: vs=(2, 6)
    have hxeq : ∀ j, xVal x j = K8105S22.xVal x j := fun j => rfl
    rcases K8105S22.covers_slice (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S22.group0_mem_fullCode c hc)) j) (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S22.group1_mem_fullCode c hc)) j) (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S22.group2_mem_fullCode c hc)) j) x ((hxeq 0).trans hv0) ((hxeq 1).trans hv1) with h0 | h1 | h2
    · obtain ⟨c, hc, hbound⟩ := h0
      refine ⟨c, K8105S22.group0_mem_fullCode c hc, ?_⟩
      have hmc := K8105S22.group0_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([2, 6]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([2, 6]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 3 := by
        have : ∀ j, xVal x (j + 2) = K8105S22.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S22.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h1
      refine ⟨c, K8105S22.group1_mem_fullCode c hc, ?_⟩
      have hmc := K8105S22.group1_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([2, 6]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([2, 6]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 4 := by
        have : ∀ j, xVal x (j + 2) = K8105S22.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S22.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h2
      refine ⟨c, K8105S22.group2_mem_fullCode c hc, ?_⟩
      have hmc := K8105S22.group2_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([2, 6]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([2, 6]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 5 := by
        have : ∀ j, xVal x (j + 2) = K8105S22.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S22.matchCount] at hmc
      omega
  · -- leaf 23: vs=(2, 7)
    have hxeq : ∀ j, xVal x j = K8105S23.xVal x j := fun j => rfl
    rcases K8105S23.covers_slice (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S23.group0_mem_fullCode c hc)) j) (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S23.group1_mem_fullCode c hc)) j) (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S23.group2_mem_fullCode c hc)) j) x ((hxeq 0).trans hv0) ((hxeq 1).trans hv1) with h0 | h1 | h2
    · obtain ⟨c, hc, hbound⟩ := h0
      refine ⟨c, K8105S23.group0_mem_fullCode c hc, ?_⟩
      have hmc := K8105S23.group0_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([2, 7]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([2, 7]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 3 := by
        have : ∀ j, xVal x (j + 2) = K8105S23.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S23.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h1
      refine ⟨c, K8105S23.group1_mem_fullCode c hc, ?_⟩
      have hmc := K8105S23.group1_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([2, 7]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([2, 7]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 4 := by
        have : ∀ j, xVal x (j + 2) = K8105S23.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S23.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h2
      refine ⟨c, K8105S23.group2_mem_fullCode c hc, ?_⟩
      have hmc := K8105S23.group2_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([2, 7]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([2, 7]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 5 := by
        have : ∀ j, xVal x (j + 2) = K8105S23.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S23.matchCount] at hmc
      omega
  · -- leaf 24: vs=(3, 0)
    have hxeq : ∀ j, xVal x j = K8105S24.xVal x j := fun j => rfl
    rcases K8105S24.covers_slice (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S24.group0_mem_fullCode c hc)) j) (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S24.group1_mem_fullCode c hc)) j) (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S24.group2_mem_fullCode c hc)) j) x ((hxeq 0).trans hv0) ((hxeq 1).trans hv1) with h0 | h1 | h2
    · obtain ⟨c, hc, hbound⟩ := h0
      refine ⟨c, K8105S24.group0_mem_fullCode c hc, ?_⟩
      have hmc := K8105S24.group0_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([3, 0]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([3, 0]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 3 := by
        have : ∀ j, xVal x (j + 2) = K8105S24.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S24.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h1
      refine ⟨c, K8105S24.group1_mem_fullCode c hc, ?_⟩
      have hmc := K8105S24.group1_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([3, 0]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([3, 0]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 4 := by
        have : ∀ j, xVal x (j + 2) = K8105S24.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S24.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h2
      refine ⟨c, K8105S24.group2_mem_fullCode c hc, ?_⟩
      have hmc := K8105S24.group2_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([3, 0]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([3, 0]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 5 := by
        have : ∀ j, xVal x (j + 2) = K8105S24.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S24.matchCount] at hmc
      omega
  · -- leaf 25: vs=(3, 1)
    have hxeq : ∀ j, xVal x j = K8105S25.xVal x j := fun j => rfl
    rcases K8105S25.covers_slice (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S25.group0_mem_fullCode c hc)) j) (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S25.group1_mem_fullCode c hc)) j) (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S25.group2_mem_fullCode c hc)) j) x ((hxeq 0).trans hv0) ((hxeq 1).trans hv1) with h0 | h1 | h2
    · obtain ⟨c, hc, hbound⟩ := h0
      refine ⟨c, K8105S25.group0_mem_fullCode c hc, ?_⟩
      have hmc := K8105S25.group0_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([3, 1]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([3, 1]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 3 := by
        have : ∀ j, xVal x (j + 2) = K8105S25.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S25.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h1
      refine ⟨c, K8105S25.group1_mem_fullCode c hc, ?_⟩
      have hmc := K8105S25.group1_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([3, 1]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([3, 1]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 4 := by
        have : ∀ j, xVal x (j + 2) = K8105S25.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S25.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h2
      refine ⟨c, K8105S25.group2_mem_fullCode c hc, ?_⟩
      have hmc := K8105S25.group2_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([3, 1]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([3, 1]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 5 := by
        have : ∀ j, xVal x (j + 2) = K8105S25.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S25.matchCount] at hmc
      omega
  · -- leaf 26: vs=(3, 2)
    have hxeq : ∀ j, xVal x j = K8105S26.xVal x j := fun j => rfl
    rcases K8105S26.covers_slice (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S26.group0_mem_fullCode c hc)) j) (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S26.group1_mem_fullCode c hc)) j) (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S26.group2_mem_fullCode c hc)) j) x ((hxeq 0).trans hv0) ((hxeq 1).trans hv1) with h0 | h1 | h2
    · obtain ⟨c, hc, hbound⟩ := h0
      refine ⟨c, K8105S26.group0_mem_fullCode c hc, ?_⟩
      have hmc := K8105S26.group0_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([3, 2]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([3, 2]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 3 := by
        have : ∀ j, xVal x (j + 2) = K8105S26.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S26.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h1
      refine ⟨c, K8105S26.group1_mem_fullCode c hc, ?_⟩
      have hmc := K8105S26.group1_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([3, 2]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([3, 2]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 4 := by
        have : ∀ j, xVal x (j + 2) = K8105S26.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S26.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h2
      refine ⟨c, K8105S26.group2_mem_fullCode c hc, ?_⟩
      have hmc := K8105S26.group2_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([3, 2]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([3, 2]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 5 := by
        have : ∀ j, xVal x (j + 2) = K8105S26.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S26.matchCount] at hmc
      omega
  · -- leaf 27: vs=(3, 3)
    have hxeq : ∀ j, xVal x j = K8105S27.xVal x j := fun j => rfl
    rcases K8105S27.covers_slice (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S27.group0_mem_fullCode c hc)) j) (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S27.group1_mem_fullCode c hc)) j) (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S27.group2_mem_fullCode c hc)) j) x ((hxeq 0).trans hv0) ((hxeq 1).trans hv1) with h0 | h1 | h2
    · obtain ⟨c, hc, hbound⟩ := h0
      refine ⟨c, K8105S27.group0_mem_fullCode c hc, ?_⟩
      have hmc := K8105S27.group0_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([3, 3]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([3, 3]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 3 := by
        have : ∀ j, xVal x (j + 2) = K8105S27.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S27.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h1
      refine ⟨c, K8105S27.group1_mem_fullCode c hc, ?_⟩
      have hmc := K8105S27.group1_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([3, 3]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([3, 3]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 4 := by
        have : ∀ j, xVal x (j + 2) = K8105S27.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S27.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h2
      refine ⟨c, K8105S27.group2_mem_fullCode c hc, ?_⟩
      have hmc := K8105S27.group2_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([3, 3]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([3, 3]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 5 := by
        have : ∀ j, xVal x (j + 2) = K8105S27.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S27.matchCount] at hmc
      omega
  · -- leaf 28: vs=(3, 4)
    have hxeq : ∀ j, xVal x j = K8105S28.xVal x j := fun j => rfl
    rcases K8105S28.covers_slice (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S28.group0_mem_fullCode c hc)) j) (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S28.group1_mem_fullCode c hc)) j) (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S28.group2_mem_fullCode c hc)) j) x ((hxeq 0).trans hv0) ((hxeq 1).trans hv1) with h0 | h1 | h2
    · obtain ⟨c, hc, hbound⟩ := h0
      refine ⟨c, K8105S28.group0_mem_fullCode c hc, ?_⟩
      have hmc := K8105S28.group0_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([3, 4]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([3, 4]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 3 := by
        have : ∀ j, xVal x (j + 2) = K8105S28.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S28.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h1
      refine ⟨c, K8105S28.group1_mem_fullCode c hc, ?_⟩
      have hmc := K8105S28.group1_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([3, 4]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([3, 4]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 4 := by
        have : ∀ j, xVal x (j + 2) = K8105S28.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S28.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h2
      refine ⟨c, K8105S28.group2_mem_fullCode c hc, ?_⟩
      have hmc := K8105S28.group2_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([3, 4]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([3, 4]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 5 := by
        have : ∀ j, xVal x (j + 2) = K8105S28.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S28.matchCount] at hmc
      omega
  · -- leaf 29: vs=(3, 5)
    have hxeq : ∀ j, xVal x j = K8105S29.xVal x j := fun j => rfl
    rcases K8105S29.covers_slice (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S29.group0_mem_fullCode c hc)) j) (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S29.group1_mem_fullCode c hc)) j) (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S29.group2_mem_fullCode c hc)) j) x ((hxeq 0).trans hv0) ((hxeq 1).trans hv1) with h0 | h1 | h2
    · obtain ⟨c, hc, hbound⟩ := h0
      refine ⟨c, K8105S29.group0_mem_fullCode c hc, ?_⟩
      have hmc := K8105S29.group0_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([3, 5]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([3, 5]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 3 := by
        have : ∀ j, xVal x (j + 2) = K8105S29.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S29.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h1
      refine ⟨c, K8105S29.group1_mem_fullCode c hc, ?_⟩
      have hmc := K8105S29.group1_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([3, 5]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([3, 5]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 4 := by
        have : ∀ j, xVal x (j + 2) = K8105S29.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S29.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h2
      refine ⟨c, K8105S29.group2_mem_fullCode c hc, ?_⟩
      have hmc := K8105S29.group2_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([3, 5]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([3, 5]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 5 := by
        have : ∀ j, xVal x (j + 2) = K8105S29.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S29.matchCount] at hmc
      omega
  · -- leaf 30: vs=(3, 6)
    have hxeq : ∀ j, xVal x j = K8105S30.xVal x j := fun j => rfl
    rcases K8105S30.covers_slice (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S30.group0_mem_fullCode c hc)) j) (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S30.group1_mem_fullCode c hc)) j) (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S30.group2_mem_fullCode c hc)) j) x ((hxeq 0).trans hv0) ((hxeq 1).trans hv1) with h0 | h1 | h2
    · obtain ⟨c, hc, hbound⟩ := h0
      refine ⟨c, K8105S30.group0_mem_fullCode c hc, ?_⟩
      have hmc := K8105S30.group0_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([3, 6]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([3, 6]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 3 := by
        have : ∀ j, xVal x (j + 2) = K8105S30.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S30.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h1
      refine ⟨c, K8105S30.group1_mem_fullCode c hc, ?_⟩
      have hmc := K8105S30.group1_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([3, 6]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([3, 6]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 4 := by
        have : ∀ j, xVal x (j + 2) = K8105S30.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S30.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h2
      refine ⟨c, K8105S30.group2_mem_fullCode c hc, ?_⟩
      have hmc := K8105S30.group2_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([3, 6]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([3, 6]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 5 := by
        have : ∀ j, xVal x (j + 2) = K8105S30.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S30.matchCount] at hmc
      omega
  · -- leaf 31: vs=(3, 7)
    have hxeq : ∀ j, xVal x j = K8105S31.xVal x j := fun j => rfl
    rcases K8105S31.covers_slice (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S31.group0_mem_fullCode c hc)) j) (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S31.group1_mem_fullCode c hc)) j) (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S31.group2_mem_fullCode c hc)) j) x ((hxeq 0).trans hv0) ((hxeq 1).trans hv1) with h0 | h1 | h2
    · obtain ⟨c, hc, hbound⟩ := h0
      refine ⟨c, K8105S31.group0_mem_fullCode c hc, ?_⟩
      have hmc := K8105S31.group0_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([3, 7]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([3, 7]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 3 := by
        have : ∀ j, xVal x (j + 2) = K8105S31.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S31.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h1
      refine ⟨c, K8105S31.group1_mem_fullCode c hc, ?_⟩
      have hmc := K8105S31.group1_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([3, 7]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([3, 7]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 4 := by
        have : ∀ j, xVal x (j + 2) = K8105S31.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S31.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h2
      refine ⟨c, K8105S31.group2_mem_fullCode c hc, ?_⟩
      have hmc := K8105S31.group2_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([3, 7]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([3, 7]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 5 := by
        have : ∀ j, xVal x (j + 2) = K8105S31.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S31.matchCount] at hmc
      omega
  · -- leaf 32: vs=(4, 0)
    have hxeq : ∀ j, xVal x j = K8105S32.xVal x j := fun j => rfl
    rcases K8105S32.covers_slice (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S32.group0_mem_fullCode c hc)) j) (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S32.group1_mem_fullCode c hc)) j) (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S32.group2_mem_fullCode c hc)) j) x ((hxeq 0).trans hv0) ((hxeq 1).trans hv1) with h0 | h1 | h2
    · obtain ⟨c, hc, hbound⟩ := h0
      refine ⟨c, K8105S32.group0_mem_fullCode c hc, ?_⟩
      have hmc := K8105S32.group0_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([4, 0]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([4, 0]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 3 := by
        have : ∀ j, xVal x (j + 2) = K8105S32.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S32.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h1
      refine ⟨c, K8105S32.group1_mem_fullCode c hc, ?_⟩
      have hmc := K8105S32.group1_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([4, 0]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([4, 0]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 4 := by
        have : ∀ j, xVal x (j + 2) = K8105S32.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S32.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h2
      refine ⟨c, K8105S32.group2_mem_fullCode c hc, ?_⟩
      have hmc := K8105S32.group2_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([4, 0]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([4, 0]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 5 := by
        have : ∀ j, xVal x (j + 2) = K8105S32.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S32.matchCount] at hmc
      omega
  · -- leaf 33: vs=(4, 1)
    have hxeq : ∀ j, xVal x j = K8105S33.xVal x j := fun j => rfl
    rcases K8105S33.covers_slice (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S33.group0_mem_fullCode c hc)) j) (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S33.group1_mem_fullCode c hc)) j) (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S33.group2_mem_fullCode c hc)) j) x ((hxeq 0).trans hv0) ((hxeq 1).trans hv1) with h0 | h1 | h2
    · obtain ⟨c, hc, hbound⟩ := h0
      refine ⟨c, K8105S33.group0_mem_fullCode c hc, ?_⟩
      have hmc := K8105S33.group0_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([4, 1]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([4, 1]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 3 := by
        have : ∀ j, xVal x (j + 2) = K8105S33.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S33.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h1
      refine ⟨c, K8105S33.group1_mem_fullCode c hc, ?_⟩
      have hmc := K8105S33.group1_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([4, 1]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([4, 1]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 4 := by
        have : ∀ j, xVal x (j + 2) = K8105S33.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S33.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h2
      refine ⟨c, K8105S33.group2_mem_fullCode c hc, ?_⟩
      have hmc := K8105S33.group2_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([4, 1]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([4, 1]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 5 := by
        have : ∀ j, xVal x (j + 2) = K8105S33.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S33.matchCount] at hmc
      omega
  · -- leaf 34: vs=(4, 2)
    have hxeq : ∀ j, xVal x j = K8105S34.xVal x j := fun j => rfl
    rcases K8105S34.covers_slice (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S34.group0_mem_fullCode c hc)) j) (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S34.group1_mem_fullCode c hc)) j) (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S34.group2_mem_fullCode c hc)) j) x ((hxeq 0).trans hv0) ((hxeq 1).trans hv1) with h0 | h1 | h2
    · obtain ⟨c, hc, hbound⟩ := h0
      refine ⟨c, K8105S34.group0_mem_fullCode c hc, ?_⟩
      have hmc := K8105S34.group0_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([4, 2]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([4, 2]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 3 := by
        have : ∀ j, xVal x (j + 2) = K8105S34.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S34.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h1
      refine ⟨c, K8105S34.group1_mem_fullCode c hc, ?_⟩
      have hmc := K8105S34.group1_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([4, 2]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([4, 2]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 4 := by
        have : ∀ j, xVal x (j + 2) = K8105S34.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S34.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h2
      refine ⟨c, K8105S34.group2_mem_fullCode c hc, ?_⟩
      have hmc := K8105S34.group2_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([4, 2]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([4, 2]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 5 := by
        have : ∀ j, xVal x (j + 2) = K8105S34.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S34.matchCount] at hmc
      omega
  · -- leaf 35: vs=(4, 3)
    have hxeq : ∀ j, xVal x j = K8105S35.xVal x j := fun j => rfl
    rcases K8105S35.covers_slice (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S35.group0_mem_fullCode c hc)) j) (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S35.group1_mem_fullCode c hc)) j) (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S35.group2_mem_fullCode c hc)) j) x ((hxeq 0).trans hv0) ((hxeq 1).trans hv1) with h0 | h1 | h2
    · obtain ⟨c, hc, hbound⟩ := h0
      refine ⟨c, K8105S35.group0_mem_fullCode c hc, ?_⟩
      have hmc := K8105S35.group0_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([4, 3]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([4, 3]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 3 := by
        have : ∀ j, xVal x (j + 2) = K8105S35.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S35.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h1
      refine ⟨c, K8105S35.group1_mem_fullCode c hc, ?_⟩
      have hmc := K8105S35.group1_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([4, 3]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([4, 3]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 4 := by
        have : ∀ j, xVal x (j + 2) = K8105S35.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S35.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h2
      refine ⟨c, K8105S35.group2_mem_fullCode c hc, ?_⟩
      have hmc := K8105S35.group2_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([4, 3]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([4, 3]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 5 := by
        have : ∀ j, xVal x (j + 2) = K8105S35.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S35.matchCount] at hmc
      omega
  · -- leaf 36: vs=(4, 4)
    have hxeq : ∀ j, xVal x j = K8105S36.xVal x j := fun j => rfl
    rcases K8105S36.covers_slice (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S36.group0_mem_fullCode c hc)) j) (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S36.group1_mem_fullCode c hc)) j) (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S36.group2_mem_fullCode c hc)) j) x ((hxeq 0).trans hv0) ((hxeq 1).trans hv1) with h0 | h1 | h2
    · obtain ⟨c, hc, hbound⟩ := h0
      refine ⟨c, K8105S36.group0_mem_fullCode c hc, ?_⟩
      have hmc := K8105S36.group0_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([4, 4]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([4, 4]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 3 := by
        have : ∀ j, xVal x (j + 2) = K8105S36.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S36.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h1
      refine ⟨c, K8105S36.group1_mem_fullCode c hc, ?_⟩
      have hmc := K8105S36.group1_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([4, 4]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([4, 4]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 4 := by
        have : ∀ j, xVal x (j + 2) = K8105S36.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S36.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h2
      refine ⟨c, K8105S36.group2_mem_fullCode c hc, ?_⟩
      have hmc := K8105S36.group2_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([4, 4]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([4, 4]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 5 := by
        have : ∀ j, xVal x (j + 2) = K8105S36.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S36.matchCount] at hmc
      omega
  · -- leaf 37: vs=(4, 5)
    have hxeq : ∀ j, xVal x j = K8105S37.xVal x j := fun j => rfl
    rcases K8105S37.covers_slice (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S37.group0_mem_fullCode c hc)) j) (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S37.group1_mem_fullCode c hc)) j) (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S37.group2_mem_fullCode c hc)) j) x ((hxeq 0).trans hv0) ((hxeq 1).trans hv1) with h0 | h1 | h2
    · obtain ⟨c, hc, hbound⟩ := h0
      refine ⟨c, K8105S37.group0_mem_fullCode c hc, ?_⟩
      have hmc := K8105S37.group0_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([4, 5]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([4, 5]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 3 := by
        have : ∀ j, xVal x (j + 2) = K8105S37.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S37.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h1
      refine ⟨c, K8105S37.group1_mem_fullCode c hc, ?_⟩
      have hmc := K8105S37.group1_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([4, 5]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([4, 5]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 4 := by
        have : ∀ j, xVal x (j + 2) = K8105S37.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S37.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h2
      refine ⟨c, K8105S37.group2_mem_fullCode c hc, ?_⟩
      have hmc := K8105S37.group2_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([4, 5]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([4, 5]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 5 := by
        have : ∀ j, xVal x (j + 2) = K8105S37.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S37.matchCount] at hmc
      omega
  · -- leaf 38: vs=(4, 6)
    have hxeq : ∀ j, xVal x j = K8105S38.xVal x j := fun j => rfl
    rcases K8105S38.covers_slice (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S38.group0_mem_fullCode c hc)) j) (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S38.group1_mem_fullCode c hc)) j) (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S38.group2_mem_fullCode c hc)) j) x ((hxeq 0).trans hv0) ((hxeq 1).trans hv1) with h0 | h1 | h2
    · obtain ⟨c, hc, hbound⟩ := h0
      refine ⟨c, K8105S38.group0_mem_fullCode c hc, ?_⟩
      have hmc := K8105S38.group0_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([4, 6]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([4, 6]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 3 := by
        have : ∀ j, xVal x (j + 2) = K8105S38.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S38.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h1
      refine ⟨c, K8105S38.group1_mem_fullCode c hc, ?_⟩
      have hmc := K8105S38.group1_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([4, 6]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([4, 6]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 4 := by
        have : ∀ j, xVal x (j + 2) = K8105S38.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S38.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h2
      refine ⟨c, K8105S38.group2_mem_fullCode c hc, ?_⟩
      have hmc := K8105S38.group2_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([4, 6]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([4, 6]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 5 := by
        have : ∀ j, xVal x (j + 2) = K8105S38.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S38.matchCount] at hmc
      omega
  · -- leaf 39: vs=(4, 7)
    have hxeq : ∀ j, xVal x j = K8105S39.xVal x j := fun j => rfl
    rcases K8105S39.covers_slice (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S39.group0_mem_fullCode c hc)) j) (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S39.group1_mem_fullCode c hc)) j) (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S39.group2_mem_fullCode c hc)) j) x ((hxeq 0).trans hv0) ((hxeq 1).trans hv1) with h0 | h1 | h2
    · obtain ⟨c, hc, hbound⟩ := h0
      refine ⟨c, K8105S39.group0_mem_fullCode c hc, ?_⟩
      have hmc := K8105S39.group0_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([4, 7]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([4, 7]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 3 := by
        have : ∀ j, xVal x (j + 2) = K8105S39.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S39.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h1
      refine ⟨c, K8105S39.group1_mem_fullCode c hc, ?_⟩
      have hmc := K8105S39.group1_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([4, 7]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([4, 7]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 4 := by
        have : ∀ j, xVal x (j + 2) = K8105S39.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S39.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h2
      refine ⟨c, K8105S39.group2_mem_fullCode c hc, ?_⟩
      have hmc := K8105S39.group2_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([4, 7]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([4, 7]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 5 := by
        have : ∀ j, xVal x (j + 2) = K8105S39.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S39.matchCount] at hmc
      omega
  · -- leaf 40: vs=(5, 0)
    have hxeq : ∀ j, xVal x j = K8105S40.xVal x j := fun j => rfl
    rcases K8105S40.covers_slice (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S40.group0_mem_fullCode c hc)) j) (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S40.group1_mem_fullCode c hc)) j) (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S40.group2_mem_fullCode c hc)) j) x ((hxeq 0).trans hv0) ((hxeq 1).trans hv1) with h0 | h1 | h2
    · obtain ⟨c, hc, hbound⟩ := h0
      refine ⟨c, K8105S40.group0_mem_fullCode c hc, ?_⟩
      have hmc := K8105S40.group0_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([5, 0]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([5, 0]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 3 := by
        have : ∀ j, xVal x (j + 2) = K8105S40.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S40.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h1
      refine ⟨c, K8105S40.group1_mem_fullCode c hc, ?_⟩
      have hmc := K8105S40.group1_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([5, 0]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([5, 0]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 4 := by
        have : ∀ j, xVal x (j + 2) = K8105S40.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S40.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h2
      refine ⟨c, K8105S40.group2_mem_fullCode c hc, ?_⟩
      have hmc := K8105S40.group2_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([5, 0]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([5, 0]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 5 := by
        have : ∀ j, xVal x (j + 2) = K8105S40.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S40.matchCount] at hmc
      omega
  · -- leaf 41: vs=(5, 1)
    have hxeq : ∀ j, xVal x j = K8105S41.xVal x j := fun j => rfl
    rcases K8105S41.covers_slice (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S41.group0_mem_fullCode c hc)) j) (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S41.group1_mem_fullCode c hc)) j) (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S41.group2_mem_fullCode c hc)) j) x ((hxeq 0).trans hv0) ((hxeq 1).trans hv1) with h0 | h1 | h2
    · obtain ⟨c, hc, hbound⟩ := h0
      refine ⟨c, K8105S41.group0_mem_fullCode c hc, ?_⟩
      have hmc := K8105S41.group0_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([5, 1]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([5, 1]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 3 := by
        have : ∀ j, xVal x (j + 2) = K8105S41.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S41.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h1
      refine ⟨c, K8105S41.group1_mem_fullCode c hc, ?_⟩
      have hmc := K8105S41.group1_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([5, 1]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([5, 1]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 4 := by
        have : ∀ j, xVal x (j + 2) = K8105S41.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S41.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h2
      refine ⟨c, K8105S41.group2_mem_fullCode c hc, ?_⟩
      have hmc := K8105S41.group2_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([5, 1]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([5, 1]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 5 := by
        have : ∀ j, xVal x (j + 2) = K8105S41.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S41.matchCount] at hmc
      omega
  · -- leaf 42: vs=(5, 2)
    have hxeq : ∀ j, xVal x j = K8105S42.xVal x j := fun j => rfl
    rcases K8105S42.covers_slice (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S42.group0_mem_fullCode c hc)) j) (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S42.group1_mem_fullCode c hc)) j) (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S42.group2_mem_fullCode c hc)) j) x ((hxeq 0).trans hv0) ((hxeq 1).trans hv1) with h0 | h1 | h2
    · obtain ⟨c, hc, hbound⟩ := h0
      refine ⟨c, K8105S42.group0_mem_fullCode c hc, ?_⟩
      have hmc := K8105S42.group0_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([5, 2]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([5, 2]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 3 := by
        have : ∀ j, xVal x (j + 2) = K8105S42.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S42.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h1
      refine ⟨c, K8105S42.group1_mem_fullCode c hc, ?_⟩
      have hmc := K8105S42.group1_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([5, 2]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([5, 2]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 4 := by
        have : ∀ j, xVal x (j + 2) = K8105S42.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S42.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h2
      refine ⟨c, K8105S42.group2_mem_fullCode c hc, ?_⟩
      have hmc := K8105S42.group2_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([5, 2]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([5, 2]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 5 := by
        have : ∀ j, xVal x (j + 2) = K8105S42.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S42.matchCount] at hmc
      omega
  · -- leaf 43: vs=(5, 3)
    have hxeq : ∀ j, xVal x j = K8105S43.xVal x j := fun j => rfl
    rcases K8105S43.covers_slice (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S43.group0_mem_fullCode c hc)) j) (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S43.group1_mem_fullCode c hc)) j) (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S43.group2_mem_fullCode c hc)) j) x ((hxeq 0).trans hv0) ((hxeq 1).trans hv1) with h0 | h1 | h2
    · obtain ⟨c, hc, hbound⟩ := h0
      refine ⟨c, K8105S43.group0_mem_fullCode c hc, ?_⟩
      have hmc := K8105S43.group0_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([5, 3]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([5, 3]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 3 := by
        have : ∀ j, xVal x (j + 2) = K8105S43.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S43.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h1
      refine ⟨c, K8105S43.group1_mem_fullCode c hc, ?_⟩
      have hmc := K8105S43.group1_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([5, 3]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([5, 3]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 4 := by
        have : ∀ j, xVal x (j + 2) = K8105S43.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S43.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h2
      refine ⟨c, K8105S43.group2_mem_fullCode c hc, ?_⟩
      have hmc := K8105S43.group2_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([5, 3]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([5, 3]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 5 := by
        have : ∀ j, xVal x (j + 2) = K8105S43.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S43.matchCount] at hmc
      omega
  · -- leaf 44: vs=(5, 4)
    have hxeq : ∀ j, xVal x j = K8105S44.xVal x j := fun j => rfl
    rcases K8105S44.covers_slice (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S44.group0_mem_fullCode c hc)) j) (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S44.group1_mem_fullCode c hc)) j) (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S44.group2_mem_fullCode c hc)) j) x ((hxeq 0).trans hv0) ((hxeq 1).trans hv1) with h0 | h1 | h2
    · obtain ⟨c, hc, hbound⟩ := h0
      refine ⟨c, K8105S44.group0_mem_fullCode c hc, ?_⟩
      have hmc := K8105S44.group0_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([5, 4]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([5, 4]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 3 := by
        have : ∀ j, xVal x (j + 2) = K8105S44.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S44.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h1
      refine ⟨c, K8105S44.group1_mem_fullCode c hc, ?_⟩
      have hmc := K8105S44.group1_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([5, 4]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([5, 4]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 4 := by
        have : ∀ j, xVal x (j + 2) = K8105S44.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S44.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h2
      refine ⟨c, K8105S44.group2_mem_fullCode c hc, ?_⟩
      have hmc := K8105S44.group2_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([5, 4]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([5, 4]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 5 := by
        have : ∀ j, xVal x (j + 2) = K8105S44.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S44.matchCount] at hmc
      omega
  · -- leaf 45: vs=(5, 5)
    have hxeq : ∀ j, xVal x j = K8105S45.xVal x j := fun j => rfl
    rcases K8105S45.covers_slice (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S45.group0_mem_fullCode c hc)) j) (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S45.group1_mem_fullCode c hc)) j) (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S45.group2_mem_fullCode c hc)) j) x ((hxeq 0).trans hv0) ((hxeq 1).trans hv1) with h0 | h1 | h2
    · obtain ⟨c, hc, hbound⟩ := h0
      refine ⟨c, K8105S45.group0_mem_fullCode c hc, ?_⟩
      have hmc := K8105S45.group0_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([5, 5]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([5, 5]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 3 := by
        have : ∀ j, xVal x (j + 2) = K8105S45.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S45.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h1
      refine ⟨c, K8105S45.group1_mem_fullCode c hc, ?_⟩
      have hmc := K8105S45.group1_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([5, 5]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([5, 5]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 4 := by
        have : ∀ j, xVal x (j + 2) = K8105S45.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S45.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h2
      refine ⟨c, K8105S45.group2_mem_fullCode c hc, ?_⟩
      have hmc := K8105S45.group2_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([5, 5]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([5, 5]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 5 := by
        have : ∀ j, xVal x (j + 2) = K8105S45.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S45.matchCount] at hmc
      omega
  · -- leaf 46: vs=(5, 6)
    have hxeq : ∀ j, xVal x j = K8105S46.xVal x j := fun j => rfl
    rcases K8105S46.covers_slice (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S46.group0_mem_fullCode c hc)) j) (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S46.group1_mem_fullCode c hc)) j) (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S46.group2_mem_fullCode c hc)) j) x ((hxeq 0).trans hv0) ((hxeq 1).trans hv1) with h0 | h1 | h2
    · obtain ⟨c, hc, hbound⟩ := h0
      refine ⟨c, K8105S46.group0_mem_fullCode c hc, ?_⟩
      have hmc := K8105S46.group0_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([5, 6]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([5, 6]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 3 := by
        have : ∀ j, xVal x (j + 2) = K8105S46.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S46.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h1
      refine ⟨c, K8105S46.group1_mem_fullCode c hc, ?_⟩
      have hmc := K8105S46.group1_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([5, 6]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([5, 6]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 4 := by
        have : ∀ j, xVal x (j + 2) = K8105S46.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S46.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h2
      refine ⟨c, K8105S46.group2_mem_fullCode c hc, ?_⟩
      have hmc := K8105S46.group2_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([5, 6]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([5, 6]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 5 := by
        have : ∀ j, xVal x (j + 2) = K8105S46.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S46.matchCount] at hmc
      omega
  · -- leaf 47: vs=(5, 7)
    have hxeq : ∀ j, xVal x j = K8105S47.xVal x j := fun j => rfl
    rcases K8105S47.covers_slice (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S47.group0_mem_fullCode c hc)) j) (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S47.group1_mem_fullCode c hc)) j) (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S47.group2_mem_fullCode c hc)) j) x ((hxeq 0).trans hv0) ((hxeq 1).trans hv1) with h0 | h1 | h2
    · obtain ⟨c, hc, hbound⟩ := h0
      refine ⟨c, K8105S47.group0_mem_fullCode c hc, ?_⟩
      have hmc := K8105S47.group0_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([5, 7]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([5, 7]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 3 := by
        have : ∀ j, xVal x (j + 2) = K8105S47.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S47.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h1
      refine ⟨c, K8105S47.group1_mem_fullCode c hc, ?_⟩
      have hmc := K8105S47.group1_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([5, 7]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([5, 7]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 4 := by
        have : ∀ j, xVal x (j + 2) = K8105S47.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S47.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h2
      refine ⟨c, K8105S47.group2_mem_fullCode c hc, ?_⟩
      have hmc := K8105S47.group2_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([5, 7]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([5, 7]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 5 := by
        have : ∀ j, xVal x (j + 2) = K8105S47.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S47.matchCount] at hmc
      omega
  · -- leaf 48: vs=(6, 0)
    have hxeq : ∀ j, xVal x j = K8105S48.xVal x j := fun j => rfl
    rcases K8105S48.covers_slice (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S48.group0_mem_fullCode c hc)) j) (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S48.group1_mem_fullCode c hc)) j) (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S48.group2_mem_fullCode c hc)) j) x ((hxeq 0).trans hv0) ((hxeq 1).trans hv1) with h0 | h1 | h2
    · obtain ⟨c, hc, hbound⟩ := h0
      refine ⟨c, K8105S48.group0_mem_fullCode c hc, ?_⟩
      have hmc := K8105S48.group0_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([6, 0]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([6, 0]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 3 := by
        have : ∀ j, xVal x (j + 2) = K8105S48.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S48.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h1
      refine ⟨c, K8105S48.group1_mem_fullCode c hc, ?_⟩
      have hmc := K8105S48.group1_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([6, 0]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([6, 0]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 4 := by
        have : ∀ j, xVal x (j + 2) = K8105S48.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S48.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h2
      refine ⟨c, K8105S48.group2_mem_fullCode c hc, ?_⟩
      have hmc := K8105S48.group2_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([6, 0]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([6, 0]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 5 := by
        have : ∀ j, xVal x (j + 2) = K8105S48.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S48.matchCount] at hmc
      omega
  · -- leaf 49: vs=(6, 1)
    have hxeq : ∀ j, xVal x j = K8105S49.xVal x j := fun j => rfl
    rcases K8105S49.covers_slice (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S49.group0_mem_fullCode c hc)) j) (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S49.group1_mem_fullCode c hc)) j) (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S49.group2_mem_fullCode c hc)) j) x ((hxeq 0).trans hv0) ((hxeq 1).trans hv1) with h0 | h1 | h2
    · obtain ⟨c, hc, hbound⟩ := h0
      refine ⟨c, K8105S49.group0_mem_fullCode c hc, ?_⟩
      have hmc := K8105S49.group0_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([6, 1]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([6, 1]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 3 := by
        have : ∀ j, xVal x (j + 2) = K8105S49.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S49.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h1
      refine ⟨c, K8105S49.group1_mem_fullCode c hc, ?_⟩
      have hmc := K8105S49.group1_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([6, 1]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([6, 1]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 4 := by
        have : ∀ j, xVal x (j + 2) = K8105S49.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S49.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h2
      refine ⟨c, K8105S49.group2_mem_fullCode c hc, ?_⟩
      have hmc := K8105S49.group2_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([6, 1]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([6, 1]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 5 := by
        have : ∀ j, xVal x (j + 2) = K8105S49.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S49.matchCount] at hmc
      omega
  · -- leaf 50: vs=(6, 2)
    have hxeq : ∀ j, xVal x j = K8105S50.xVal x j := fun j => rfl
    rcases K8105S50.covers_slice (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S50.group0_mem_fullCode c hc)) j) (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S50.group1_mem_fullCode c hc)) j) (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S50.group2_mem_fullCode c hc)) j) x ((hxeq 0).trans hv0) ((hxeq 1).trans hv1) with h0 | h1 | h2
    · obtain ⟨c, hc, hbound⟩ := h0
      refine ⟨c, K8105S50.group0_mem_fullCode c hc, ?_⟩
      have hmc := K8105S50.group0_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([6, 2]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([6, 2]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 3 := by
        have : ∀ j, xVal x (j + 2) = K8105S50.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S50.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h1
      refine ⟨c, K8105S50.group1_mem_fullCode c hc, ?_⟩
      have hmc := K8105S50.group1_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([6, 2]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([6, 2]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 4 := by
        have : ∀ j, xVal x (j + 2) = K8105S50.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S50.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h2
      refine ⟨c, K8105S50.group2_mem_fullCode c hc, ?_⟩
      have hmc := K8105S50.group2_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([6, 2]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([6, 2]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 5 := by
        have : ∀ j, xVal x (j + 2) = K8105S50.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S50.matchCount] at hmc
      omega
  · -- leaf 51: vs=(6, 3)
    have hxeq : ∀ j, xVal x j = K8105S51.xVal x j := fun j => rfl
    rcases K8105S51.covers_slice (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S51.group0_mem_fullCode c hc)) j) (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S51.group1_mem_fullCode c hc)) j) (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S51.group2_mem_fullCode c hc)) j) x ((hxeq 0).trans hv0) ((hxeq 1).trans hv1) with h0 | h1 | h2
    · obtain ⟨c, hc, hbound⟩ := h0
      refine ⟨c, K8105S51.group0_mem_fullCode c hc, ?_⟩
      have hmc := K8105S51.group0_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([6, 3]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([6, 3]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 3 := by
        have : ∀ j, xVal x (j + 2) = K8105S51.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S51.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h1
      refine ⟨c, K8105S51.group1_mem_fullCode c hc, ?_⟩
      have hmc := K8105S51.group1_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([6, 3]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([6, 3]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 4 := by
        have : ∀ j, xVal x (j + 2) = K8105S51.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S51.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h2
      refine ⟨c, K8105S51.group2_mem_fullCode c hc, ?_⟩
      have hmc := K8105S51.group2_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([6, 3]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([6, 3]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 5 := by
        have : ∀ j, xVal x (j + 2) = K8105S51.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S51.matchCount] at hmc
      omega
  · -- leaf 52: vs=(6, 4)
    have hxeq : ∀ j, xVal x j = K8105S52.xVal x j := fun j => rfl
    rcases K8105S52.covers_slice (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S52.group0_mem_fullCode c hc)) j) (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S52.group1_mem_fullCode c hc)) j) (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S52.group2_mem_fullCode c hc)) j) x ((hxeq 0).trans hv0) ((hxeq 1).trans hv1) with h0 | h1 | h2
    · obtain ⟨c, hc, hbound⟩ := h0
      refine ⟨c, K8105S52.group0_mem_fullCode c hc, ?_⟩
      have hmc := K8105S52.group0_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([6, 4]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([6, 4]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 3 := by
        have : ∀ j, xVal x (j + 2) = K8105S52.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S52.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h1
      refine ⟨c, K8105S52.group1_mem_fullCode c hc, ?_⟩
      have hmc := K8105S52.group1_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([6, 4]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([6, 4]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 4 := by
        have : ∀ j, xVal x (j + 2) = K8105S52.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S52.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h2
      refine ⟨c, K8105S52.group2_mem_fullCode c hc, ?_⟩
      have hmc := K8105S52.group2_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([6, 4]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([6, 4]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 5 := by
        have : ∀ j, xVal x (j + 2) = K8105S52.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S52.matchCount] at hmc
      omega
  · -- leaf 53: vs=(6, 5)
    have hxeq : ∀ j, xVal x j = K8105S53.xVal x j := fun j => rfl
    rcases K8105S53.covers_slice (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S53.group0_mem_fullCode c hc)) j) (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S53.group1_mem_fullCode c hc)) j) (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S53.group2_mem_fullCode c hc)) j) x ((hxeq 0).trans hv0) ((hxeq 1).trans hv1) with h0 | h1 | h2
    · obtain ⟨c, hc, hbound⟩ := h0
      refine ⟨c, K8105S53.group0_mem_fullCode c hc, ?_⟩
      have hmc := K8105S53.group0_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([6, 5]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([6, 5]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 3 := by
        have : ∀ j, xVal x (j + 2) = K8105S53.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S53.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h1
      refine ⟨c, K8105S53.group1_mem_fullCode c hc, ?_⟩
      have hmc := K8105S53.group1_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([6, 5]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([6, 5]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 4 := by
        have : ∀ j, xVal x (j + 2) = K8105S53.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S53.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h2
      refine ⟨c, K8105S53.group2_mem_fullCode c hc, ?_⟩
      have hmc := K8105S53.group2_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([6, 5]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([6, 5]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 5 := by
        have : ∀ j, xVal x (j + 2) = K8105S53.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S53.matchCount] at hmc
      omega
  · -- leaf 54: vs=(6, 6)
    have hxeq : ∀ j, xVal x j = K8105S54.xVal x j := fun j => rfl
    rcases K8105S54.covers_slice (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S54.group0_mem_fullCode c hc)) j) (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S54.group1_mem_fullCode c hc)) j) (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S54.group2_mem_fullCode c hc)) j) x ((hxeq 0).trans hv0) ((hxeq 1).trans hv1) with h0 | h1 | h2
    · obtain ⟨c, hc, hbound⟩ := h0
      refine ⟨c, K8105S54.group0_mem_fullCode c hc, ?_⟩
      have hmc := K8105S54.group0_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([6, 6]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([6, 6]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 3 := by
        have : ∀ j, xVal x (j + 2) = K8105S54.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S54.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h1
      refine ⟨c, K8105S54.group1_mem_fullCode c hc, ?_⟩
      have hmc := K8105S54.group1_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([6, 6]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([6, 6]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 4 := by
        have : ∀ j, xVal x (j + 2) = K8105S54.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S54.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h2
      refine ⟨c, K8105S54.group2_mem_fullCode c hc, ?_⟩
      have hmc := K8105S54.group2_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([6, 6]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([6, 6]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 5 := by
        have : ∀ j, xVal x (j + 2) = K8105S54.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S54.matchCount] at hmc
      omega
  · -- leaf 55: vs=(6, 7)
    have hxeq : ∀ j, xVal x j = K8105S55.xVal x j := fun j => rfl
    rcases K8105S55.covers_slice (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S55.group0_mem_fullCode c hc)) j) (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S55.group1_mem_fullCode c hc)) j) (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S55.group2_mem_fullCode c hc)) j) x ((hxeq 0).trans hv0) ((hxeq 1).trans hv1) with h0 | h1 | h2
    · obtain ⟨c, hc, hbound⟩ := h0
      refine ⟨c, K8105S55.group0_mem_fullCode c hc, ?_⟩
      have hmc := K8105S55.group0_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([6, 7]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([6, 7]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 3 := by
        have : ∀ j, xVal x (j + 2) = K8105S55.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S55.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h1
      refine ⟨c, K8105S55.group1_mem_fullCode c hc, ?_⟩
      have hmc := K8105S55.group1_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([6, 7]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([6, 7]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 4 := by
        have : ∀ j, xVal x (j + 2) = K8105S55.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S55.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h2
      refine ⟨c, K8105S55.group2_mem_fullCode c hc, ?_⟩
      have hmc := K8105S55.group2_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([6, 7]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([6, 7]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 5 := by
        have : ∀ j, xVal x (j + 2) = K8105S55.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S55.matchCount] at hmc
      omega
  · -- leaf 56: vs=(7, 0)
    have hxeq : ∀ j, xVal x j = K8105S56.xVal x j := fun j => rfl
    rcases K8105S56.covers_slice (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S56.group0_mem_fullCode c hc)) j) (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S56.group1_mem_fullCode c hc)) j) (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S56.group2_mem_fullCode c hc)) j) x ((hxeq 0).trans hv0) ((hxeq 1).trans hv1) with h0 | h1 | h2
    · obtain ⟨c, hc, hbound⟩ := h0
      refine ⟨c, K8105S56.group0_mem_fullCode c hc, ?_⟩
      have hmc := K8105S56.group0_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([7, 0]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([7, 0]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 3 := by
        have : ∀ j, xVal x (j + 2) = K8105S56.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S56.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h1
      refine ⟨c, K8105S56.group1_mem_fullCode c hc, ?_⟩
      have hmc := K8105S56.group1_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([7, 0]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([7, 0]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 4 := by
        have : ∀ j, xVal x (j + 2) = K8105S56.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S56.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h2
      refine ⟨c, K8105S56.group2_mem_fullCode c hc, ?_⟩
      have hmc := K8105S56.group2_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([7, 0]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([7, 0]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 5 := by
        have : ∀ j, xVal x (j + 2) = K8105S56.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S56.matchCount] at hmc
      omega
  · -- leaf 57: vs=(7, 1)
    have hxeq : ∀ j, xVal x j = K8105S57.xVal x j := fun j => rfl
    rcases K8105S57.covers_slice (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S57.group0_mem_fullCode c hc)) j) (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S57.group1_mem_fullCode c hc)) j) (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S57.group2_mem_fullCode c hc)) j) x ((hxeq 0).trans hv0) ((hxeq 1).trans hv1) with h0 | h1 | h2
    · obtain ⟨c, hc, hbound⟩ := h0
      refine ⟨c, K8105S57.group0_mem_fullCode c hc, ?_⟩
      have hmc := K8105S57.group0_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([7, 1]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([7, 1]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 3 := by
        have : ∀ j, xVal x (j + 2) = K8105S57.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S57.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h1
      refine ⟨c, K8105S57.group1_mem_fullCode c hc, ?_⟩
      have hmc := K8105S57.group1_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([7, 1]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([7, 1]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 4 := by
        have : ∀ j, xVal x (j + 2) = K8105S57.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S57.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h2
      refine ⟨c, K8105S57.group2_mem_fullCode c hc, ?_⟩
      have hmc := K8105S57.group2_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([7, 1]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([7, 1]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 5 := by
        have : ∀ j, xVal x (j + 2) = K8105S57.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S57.matchCount] at hmc
      omega
  · -- leaf 58: vs=(7, 2)
    have hxeq : ∀ j, xVal x j = K8105S58.xVal x j := fun j => rfl
    rcases K8105S58.covers_slice (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S58.group0_mem_fullCode c hc)) j) (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S58.group1_mem_fullCode c hc)) j) (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S58.group2_mem_fullCode c hc)) j) x ((hxeq 0).trans hv0) ((hxeq 1).trans hv1) with h0 | h1 | h2
    · obtain ⟨c, hc, hbound⟩ := h0
      refine ⟨c, K8105S58.group0_mem_fullCode c hc, ?_⟩
      have hmc := K8105S58.group0_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([7, 2]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([7, 2]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 3 := by
        have : ∀ j, xVal x (j + 2) = K8105S58.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S58.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h1
      refine ⟨c, K8105S58.group1_mem_fullCode c hc, ?_⟩
      have hmc := K8105S58.group1_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([7, 2]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([7, 2]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 4 := by
        have : ∀ j, xVal x (j + 2) = K8105S58.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S58.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h2
      refine ⟨c, K8105S58.group2_mem_fullCode c hc, ?_⟩
      have hmc := K8105S58.group2_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([7, 2]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([7, 2]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 5 := by
        have : ∀ j, xVal x (j + 2) = K8105S58.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S58.matchCount] at hmc
      omega
  · -- leaf 59: vs=(7, 3)
    have hxeq : ∀ j, xVal x j = K8105S59.xVal x j := fun j => rfl
    rcases K8105S59.covers_slice (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S59.group0_mem_fullCode c hc)) j) (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S59.group1_mem_fullCode c hc)) j) (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S59.group2_mem_fullCode c hc)) j) x ((hxeq 0).trans hv0) ((hxeq 1).trans hv1) with h0 | h1 | h2
    · obtain ⟨c, hc, hbound⟩ := h0
      refine ⟨c, K8105S59.group0_mem_fullCode c hc, ?_⟩
      have hmc := K8105S59.group0_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([7, 3]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([7, 3]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 3 := by
        have : ∀ j, xVal x (j + 2) = K8105S59.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S59.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h1
      refine ⟨c, K8105S59.group1_mem_fullCode c hc, ?_⟩
      have hmc := K8105S59.group1_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([7, 3]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([7, 3]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 4 := by
        have : ∀ j, xVal x (j + 2) = K8105S59.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S59.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h2
      refine ⟨c, K8105S59.group2_mem_fullCode c hc, ?_⟩
      have hmc := K8105S59.group2_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([7, 3]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([7, 3]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 5 := by
        have : ∀ j, xVal x (j + 2) = K8105S59.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S59.matchCount] at hmc
      omega
  · -- leaf 60: vs=(7, 4)
    have hxeq : ∀ j, xVal x j = K8105S60.xVal x j := fun j => rfl
    rcases K8105S60.covers_slice (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S60.group0_mem_fullCode c hc)) j) (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S60.group1_mem_fullCode c hc)) j) (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S60.group2_mem_fullCode c hc)) j) x ((hxeq 0).trans hv0) ((hxeq 1).trans hv1) with h0 | h1 | h2
    · obtain ⟨c, hc, hbound⟩ := h0
      refine ⟨c, K8105S60.group0_mem_fullCode c hc, ?_⟩
      have hmc := K8105S60.group0_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([7, 4]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([7, 4]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 3 := by
        have : ∀ j, xVal x (j + 2) = K8105S60.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S60.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h1
      refine ⟨c, K8105S60.group1_mem_fullCode c hc, ?_⟩
      have hmc := K8105S60.group1_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([7, 4]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([7, 4]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 4 := by
        have : ∀ j, xVal x (j + 2) = K8105S60.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S60.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h2
      refine ⟨c, K8105S60.group2_mem_fullCode c hc, ?_⟩
      have hmc := K8105S60.group2_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([7, 4]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([7, 4]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 5 := by
        have : ∀ j, xVal x (j + 2) = K8105S60.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S60.matchCount] at hmc
      omega
  · -- leaf 61: vs=(7, 5)
    have hxeq : ∀ j, xVal x j = K8105S61.xVal x j := fun j => rfl
    rcases K8105S61.covers_slice (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S61.group0_mem_fullCode c hc)) j) (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S61.group1_mem_fullCode c hc)) j) (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S61.group2_mem_fullCode c hc)) j) x ((hxeq 0).trans hv0) ((hxeq 1).trans hv1) with h0 | h1 | h2
    · obtain ⟨c, hc, hbound⟩ := h0
      refine ⟨c, K8105S61.group0_mem_fullCode c hc, ?_⟩
      have hmc := K8105S61.group0_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([7, 5]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([7, 5]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 3 := by
        have : ∀ j, xVal x (j + 2) = K8105S61.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S61.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h1
      refine ⟨c, K8105S61.group1_mem_fullCode c hc, ?_⟩
      have hmc := K8105S61.group1_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([7, 5]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([7, 5]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 4 := by
        have : ∀ j, xVal x (j + 2) = K8105S61.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S61.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h2
      refine ⟨c, K8105S61.group2_mem_fullCode c hc, ?_⟩
      have hmc := K8105S61.group2_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([7, 5]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([7, 5]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 5 := by
        have : ∀ j, xVal x (j + 2) = K8105S61.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S61.matchCount] at hmc
      omega
  · -- leaf 62: vs=(7, 6)
    have hxeq : ∀ j, xVal x j = K8105S62.xVal x j := fun j => rfl
    rcases K8105S62.covers_slice (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S62.group0_mem_fullCode c hc)) j) (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S62.group1_mem_fullCode c hc)) j) (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S62.group2_mem_fullCode c hc)) j) x ((hxeq 0).trans hv0) ((hxeq 1).trans hv1) with h0 | h1 | h2
    · obtain ⟨c, hc, hbound⟩ := h0
      refine ⟨c, K8105S62.group0_mem_fullCode c hc, ?_⟩
      have hmc := K8105S62.group0_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([7, 6]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([7, 6]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 3 := by
        have : ∀ j, xVal x (j + 2) = K8105S62.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S62.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h1
      refine ⟨c, K8105S62.group1_mem_fullCode c hc, ?_⟩
      have hmc := K8105S62.group1_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([7, 6]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([7, 6]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 4 := by
        have : ∀ j, xVal x (j + 2) = K8105S62.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S62.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h2
      refine ⟨c, K8105S62.group2_mem_fullCode c hc, ?_⟩
      have hmc := K8105S62.group2_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([7, 6]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([7, 6]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 5 := by
        have : ∀ j, xVal x (j + 2) = K8105S62.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S62.matchCount] at hmc
      omega
  · -- leaf 63: vs=(7, 7)
    have hxeq : ∀ j, xVal x j = K8105S63.xVal x j := fun j => rfl
    rcases K8105S63.covers_slice (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S63.group0_mem_fullCode c hc)) j) (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S63.group1_mem_fullCode c hc)) j) (fun c hc j => K8105Base.getD_lt_of_forall_mem_lt (K8105Base.code_entries_ltQ c (K8105S63.group2_mem_fullCode c hc)) j) x ((hxeq 0).trans hv0) ((hxeq 1).trans hv1) with h0 | h1 | h2
    · obtain ⟨c, hc, hbound⟩ := h0
      refine ⟨c, K8105S63.group0_mem_fullCode c hc, ?_⟩
      have hmc := K8105S63.group0_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([7, 7]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([7, 7]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 3 := by
        have : ∀ j, xVal x (j + 2) = K8105S63.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S63.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h1
      refine ⟨c, K8105S63.group1_mem_fullCode c hc, ?_⟩
      have hmc := K8105S63.group1_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([7, 7]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([7, 7]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 4 := by
        have : ∀ j, xVal x (j + 2) = K8105S63.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S63.matchCount] at hmc
      omega
    · obtain ⟨c, hc, hbound⟩ := h2
      refine ⟨c, K8105S63.group2_mem_fullCode c hc, ?_⟩
      have hmc := K8105S63.group2_matchCount c hc
      have hvs : ∀ j (hj : j < 2), xVal x j = ([7, 7]).getD j 0 := by
        intro j hj
        interval_cases j <;> simp_all
      have hpre := prefix_mismatch_count x c ([7, 7]) hvs
      have hsplit := filter_range_add_len (fun j => xVal x j ≠ c.getD j 0) 2 8
      rw [show 2 + 8 = 10 from by omega] at hsplit
      have hbound' : ((List.range 8).filter (fun j => decide (xVal x (j + 2) ≠ c.getD (j + 2) 0))).length ≤ 5 := by
        have : ∀ j, xVal x (j + 2) = K8105S63.xVal x (j + 2) := fun j => hxeq (j + 2)
        simp only [this]
        exact hbound
      rw [hsplit, hpre]
      simp only [K8105S63.matchCount] at hmc
      omega

end K8105Combine
end Database
end CoveringCodes
