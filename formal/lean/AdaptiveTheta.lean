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
  · have hx : x ≠ 0 := hv.resolve_right hy
    have hxx : 0 < x^2 := sq_pos_of_ne_zero hx
    rw [hy]
    simpa using mul_pos ha hxx
  · have hyy : 0 < y^2 := sq_pos_of_ne_zero hy
    have hprod : 0 < (a*c-b^2)*y^2 := mul_pos hd hyy
    have htotal : 0 < a*(a*x^2+2*b*x*y+c*y^2) := by
      rw [hidentity]
      exact add_pos_of_nonneg_of_pos (sq_nonneg _) hprod
    by_contra hn
    have hnon : a*x^2+2*b*x*y+c*y^2 ≤ 0 := le_of_not_gt hn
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

end AdaptiveTheta

#print axioms AdaptiveTheta.graded_moment
#print axioms AdaptiveTheta.domination_iff
#print axioms AdaptiveTheta.quadratic_positive
#print axioms AdaptiveTheta.scale_sign_iff
#print axioms AdaptiveTheta.negative_control
