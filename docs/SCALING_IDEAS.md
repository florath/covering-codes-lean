# Scaling ideas for SAT-UNSAT+LRAT explicit-upper-bound proofs

## Context

The SAT-UNSAT+LRAT technique (introduced for `K_6(7,3)`, generalized to a
batch of Marosi-2026 cells) reformulates "this explicit code covers radius
`r`" as UNSAT of a CNF, solved externally by `cadical`, and checked in Lean
via the reflective LRAT checker in `Mathlib.Tactic.Sat.FromLRAT`. It works
and is fully kernel-mode / axiom-clean, but as currently built it does not
scale:

- Small/medium cells (LRAT proof up to ~100K lines): seconds to ~15 minutes,
  a few GB of RAM.
- Large cells (LRAT proof several hundred thousand to ~1M lines): 60-90+
  minutes, 100-160+ GB RAM *each*, and running more than one or two
  concurrently risks exhausting even a 400GB+ machine.
- The largest cell attempted so far, `K_10(10,5)`, has an LRAT proof of
  ~20.6 million lines and hasn't even been attempted in Lean yet -- likely
  needs external-certificate storage (too big to commit inline) as well as
  a fundamentally different checking strategy.

None of this is a correctness problem -- every cell that has been checked
came back axiom-clean (`propext, Classical.choice, Quot.sound`, no `sorry`,
no `native_decide`). It's purely a performance/resource problem, and with
"hundreds of proofs might follow" for this repo, the current per-cell cost
(hours of wall-clock, 100+ GB RAM, manual memory babysitting) is not a
workable foundation.

Below are ideas for fixing this, roughly ordered by expected leverage
(most fundamental / highest expected payoff first). None of these have
been prototyped or verified yet -- this is a brainstorm to pick from and
then validate.

## 1. Partition the SAT problem itself (case-split on a coordinate)

Instead of one monolithic UNSAT proof over the whole `q^n` space, case-split
on one coordinate's value: fix position `1 = v` for each `v` in
`{0, ..., q-1}`, producing `q` independent, smaller SAT instances (each only
needs to consider codewords that could plausibly matter for that slice).
Verify each slice's UNSAT independently, then combine with one trivial
"the value is one of these q cases" lemma.

Expected benefits:
- Each sub-proof is a *separate* Lean declaration with its own bounded
  memory footprint, instead of one giant term for the whole cell.
- The `q` sub-proofs are fully independent, hence trivially parallelizable
  across cores -- and each individually cheap enough that running several
  in parallel shouldn't reproduce the memory blowups seen with the
  monolithic per-cell approach.
- Smaller/easier SAT instances usually get shorter proofs from the solver
  too, so this plausibly wins on *both* time and memory, not memory alone.
- Can recurse: if a slice is still too big, split on a second coordinate.

This is manual DPLL-style case-splitting performed at the encoding level,
rather than trusting one solver run to produce one certificate for
everything at once. Directly addresses the original question: "is it fast
to run a check n times with dimension n-1?"

## 2. Use a polynomial-size cardinality encoding

The current CNF encodes "≥ r+1 disagreements" as one clause per size-`(n-r)`
subset of positions -- combinatorial, `C(n, n-r)` clauses per codeword.
This is exactly why `K_10(10,5)` has 1.46M clauses. A polynomial-size
cardinality encoding (sequential-counter / Sinz encoding, totalizer,
commander encoding) using `O(n)` auxiliary variables instead of
`O(C(n, n-r))` clauses could shrink the whole SAT instance -- and its LRAT
proof -- by orders of magnitude. This attacks the root cause (encoding
size) rather than the symptom (checking cost), at the price of a somewhat
more involved (but standard) semantic bridge lemma in Lean relating the
auxiliary counter variables back to the actual disagreement count.

## 3. Minimize/trim the proof before it reaches Lean

Tools like `drat-trim` (or cadical's own proof-output options) can shrink a
resolution proof to just what's logically needed, removing redundant
steps. If cadical is currently emitting more proof than strictly
necessary, trimming first could cut LRAT size substantially before Lean
ever sees it -- a free win requiring no encoding changes.

## 4. Extract a minimal UNSAT core first

Ask the solver (or a post-processing tool) for a *minimal* unsatisfiable
subset of the clauses, rather than replaying every resolution step over
the full formula. If the core is much smaller than the full instance
(common in practice for combinatorially-redundant encodings like this
one), checking just the core's proof could be dramatically cheaper.

## 5. Fix the checker to garbage-collect deleted clauses

LRAT has explicit clause-deletion (`d`) lines specifically so a checker
can free memory for clauses no longer needed for future steps. Worth
checking whether `Mathlib.Tactic.Sat.FromLRAT`'s `buildProof` actually
acts on those deletions during construction, or whether it accumulates
everything for the whole run regardless. If the latter, that's a
concrete, fixable memory leak rather than an inherent limit of the
technique.

## 6. Chunked/streaming kernel-checking instead of one giant term

Same idea as the `take`/`drop` split that already fixed the pathological
`rfl` CNF-reconciliation step (see `K_6_7_3.lean` / the per-cell generator):
apply the same principle to the LRAT replay itself. Instead of `buildProof`
constructing one `Expr` term for the *entire* proof and handing it to the
kernel in one shot, check it in bounded-size chunks (verify a prefix,
allow the elaborator/kernel to release memory, continue), so peak memory
stays roughly flat instead of growing with proof size.

## 7. Better internal data structures in the checker

`Sat.Clause` / `Sat.Fmla` are `List`-based (O(n) traversal/append
internally). Swapping to `Array`-based representations could cut constant
factors substantially -- same asymptotic proof size, but much less real
time and memory per step. Doesn't fix the fundamental scaling, but could
meaningfully lower the threshold at which a cell becomes "too expensive."

## 8. Bypass SAT entirely when the code has algebraic structure

If some of Marosi's codes turn out to be linear or coset-structured
(unlikely for codes found by local search, but worth checking case by
case), a direct algebraic covering proof -- like the existing
`rule_linear_code` derivation already in this repo -- sidesteps SAT/LRAT
entirely. Cheapest possible option on the cells where it applies; doesn't
help for genuinely unstructured local-search codes.

## 9. Tiered trust / workflow change (process, not technical)

Use `native_decide` for fast iteration and CI smoke-tests, and reserve the
full kernel-mode check for a dedicated, infrequent "release" pipeline
running on a beefy dedicated machine. Combined with Lake's existing
incremental-build caching, each cell only ever pays the expensive
kernel-check cost *once* (not on every contributor's every build) -- this
matters a lot once there are hundreds of cells, even if none of the above
technical ideas pan out.

## Suggested next step

Ideas #1 (partitioning) and #2 (polynomial cardinality encoding) look like
the highest-leverage options -- both plausibly cut cost by orders of
magnitude rather than a constant factor, and they're independent of each
other (could eventually combine both). Worth prototyping one of them on a
single already-problematic cell (e.g. `K_10(9,5)` or `K_9(10,5)`) before
committing to a direction for the remaining batch.
