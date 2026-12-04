import Mathlib

set_option autoImplicit false
set_option warningAsError true

namespace AdaptiveTheta

-- Algebraic identity underlying the negative-grade channel.
theorem graded_moment (r : ℝ) (k : ℕ) :
    (0 : ℝ) - r ^ k = -(r ^ k) := by
  ring

-- Positive-minus-negative domination in a single direction.
theorem domination_iff (p n : ℝ) : 0 ≤ p - n ↔ n ≤ p := by
  constructor <;> intro h <;> linarith

-- Exact 2 x 2 certificate: positive leading minor and determinant.
theorem quadratic_positive (a b c x y : ℝ)
    (ha : 0 < a) (hd : 0 < a*c-b^2)
    (hv : x ≠ 0 ∨ y ≠ 0) :
    0 < a*x^2+2*b*x*y+c*y^2 := by
  have hidentity :
      a*(a*x^2+2*b*x*y+c*y^2) =
        (a*x+b*y)^2+(a*c-b^2)*y^2 := by ring
  by_cases hy : y = 0
  · have hx : x ≠ 0 := hv.resolve_right (fun h => h hy)
    have hxx : 0 < x^2 := sq_pos_of_ne_zero hx
    rw [hy]
    simpa using mul_pos ha hxx
  · have hyy : 0 < y^2 := sq_pos_of_ne_zero hy
    have hprod : 0 < (a*c-b^2)*y^2 := mul_pos hd hyy
    have htotal : 0 < a*(a*x^2+2*b*x*y+c*y^2) := by
      rw [hidentity]
      exact add_pos_of_nonneg_of_pos (sq_nonneg _) hprod
    apply lt_of_not_ge
    intro hnon
    exact (not_lt_of_ge (mul_nonpos_of_nonneg_of_nonpos ha.le hnon)) htotal

-- Congruence scaling preserves scalar sign, including negative directions.
theorem scale_sign_iff (q d : ℝ) (hd : d ≠ 0) :
    0 ≤ d^2*q ↔ 0 ≤ q := by
  have hpos : 0 < d^2 := sq_pos_of_ne_zero hd
  constructor
  · intro h
    by_contra hn
    have hneg : q < 0 := lt_of_not_ge hn
    exact (not_lt_of_ge h) (mul_neg_of_pos_of_neg hpos hneg)
  · intro h
    exact mul_nonneg hpos.le h

-- A negative control: a symmetric form with positive diagonal can be indefinite.
theorem negative_control :
    (1 : ℝ)*1^2+2*2*1*(-1)+1*(-1)^2 < 0 := by norm_num

-- Domination in every direction, without choosing a basis.
theorem pointwise_domination_iff (α : Type) (P N : α → ℝ) :
    (∀ x, 0 ≤ P x - N x) ↔ (∀ x, N x ≤ P x) := by
  constructor
  · intro h x
    exact (domination_iff (P x) (N x)).mp (h x)
  · intro h x
    exact (domination_iff (P x) (N x)).mpr (h x)

-- A relative dominance bound supplies an explicit positivity margin.
theorem relative_gap (p n δ : ℝ) (h : n ≤ (1 - δ) * p) :
    δ * p ≤ p - n := by
  nlinarith only [h]

-- Reversible reparametrization and nonzero scaling cannot hide a negative direction.
theorem reversible_scale_iff (α : Type) (e : α ≃ α)
    (q d : α → ℝ) (hd : ∀ x, d x ≠ 0) :
    (∀ x, 0 ≤ d x ^ 2 * q (e x)) ↔ (∀ x, 0 ≤ q x) := by
  constructor
  · intro h y
    have hy := (scale_sign_iff (q (e (e.symm y))) (d (e.symm y))
      (hd (e.symm y))).mp (h (e.symm y))
    simpa using hy
  · intro h x
    exact (scale_sign_iff (q (e x)) (d x) (hd x)).mpr (h (e x))

-- An arbitrary-dimensional factor certificate: Q(x) = sum_i d_i (Bx)_i^2.
-- Bx is represented by its evaluated coordinates v.
theorem weighted_squares_nonneg (n : ℕ) (d v : Fin n → ℝ)
    (hd : ∀ i, 0 ≤ d i) :
    0 ≤ ∑ i, d i * (v i)^2 := by
  exact Finset.sum_nonneg (fun i _ => mul_nonneg (hd i) (sq_nonneg (v i)))

-- A certified absolute error cannot consume more than the known margin.
theorem perturbation_margin (q actual ε : ℝ)
    (hq : ε ≤ q) (he : |actual - q| ≤ ε) : 0 ≤ actual := by
  have h := (abs_le.mp he).1
  linarith

-- The pointwise certificate also transfers across any dimension of test space.
theorem factor_certificate (α : Type) (n : ℕ)
    (q : α → ℝ) (d : Fin n → ℝ) (v : α → Fin n → ℝ)
    (hd : ∀ i, 0 ≤ d i)
    (hf : ∀ x, q x = ∑ i, d i * (v x i)^2) :
    ∀ x, 0 ≤ q x := by
  intro x
  rw [hf x]
  exact weighted_squares_nonneg n d (v x) hd

-- Robust positive semidefiniteness when an error bound is certified in every direction.
theorem robust_form (α : Type) (q actual ε : α → ℝ)
    (hq : ∀ x, ε x ≤ q x)
    (he : ∀ x, |actual x - q x| ≤ ε x) :
    ∀ x, 0 ≤ actual x := by
  intro x
  exact perturbation_margin (q x) (actual x) (ε x) (hq x) (he x)

end AdaptiveTheta

#print axioms AdaptiveTheta.graded_moment
#print axioms AdaptiveTheta.domination_iff
#print axioms AdaptiveTheta.quadratic_positive
#print axioms AdaptiveTheta.scale_sign_iff
#print axioms AdaptiveTheta.negative_control

#print axioms AdaptiveTheta.pointwise_domination_iff
#print axioms AdaptiveTheta.relative_gap
#print axioms AdaptiveTheta.reversible_scale_iff

#print axioms AdaptiveTheta.weighted_squares_nonneg
#print axioms AdaptiveTheta.perturbation_margin
#print axioms AdaptiveTheta.factor_certificate
#print axioms AdaptiveTheta.robust_form
