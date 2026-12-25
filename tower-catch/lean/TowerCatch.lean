-- Ust kademenin dusey inisi ve kule kollariyla yakalanmasi: is, yakit, en kisa inis suresi ve
-- itki tekligi, azalan kutlede optimal inis ve yukseklik siniri, gecikme/pay cebiri,
-- yakalama yuku ve donuste ters yatma gerekliligi.
-- Derleme: lake build

module

public import Mathlib.MeasureTheory.Integral.DivergenceTheorem
public import Mathlib.MeasureTheory.Integral.IntervalIntegral.FundThmCalculus
public import Mathlib.Analysis.SpecialFunctions.Log.Deriv
public import Mathlib.Analysis.SpecialFunctions.Trigonometric.Deriv
public import Mathlib.Analysis.SpecialFunctions.Trigonometric.Inverse

@[expose] public section

-- Dusey inis kosullari: parcali surekli itki altinda y, v, m denklemleri.
structure Landing (S : Set ℝ) (g c h v0 m0 tf : ℝ) (y v m T : ℝ → ℝ) : Prop where
  hS  : S.Countable
  htf : 0 < tf
  hc  : 0 < c
  cy  : ContinuousOn y (Set.Icc 0 tf)
  cv  : ContinuousOn v (Set.Icc 0 tf)
  cm  : ContinuousOn m (Set.Icc 0 tf)
  iT  : IntervalIntegrable T MeasureTheory.volume 0 tf
  mpos : ∀ t ∈ Set.Icc 0 tf, 0 < m t
  dy  : ∀ t ∈ Set.Ioo 0 tf \ S, HasDerivAt y (-(v t)) t
  dv  : ∀ t ∈ Set.Ioo 0 tf \ S, HasDerivAt v (g - T t / m t) t
  dm  : ∀ t ∈ Set.Ioo 0 tf \ S, HasDerivAt m (-(T t) / c) t
  y0  : y 0 = h
  v0' : v 0 = v0
  m0' : m 0 = m0
  yf  : y tf = 0
  vf  : v tf = 0

-- Yardimci analiz lemalari.

private lemma ae_Ioo_diff_of_countable {a b : ℝ} {S : Set ℝ} (hS : S.Countable) :
    ∀ᵐ t ∂(MeasureTheory.volume.restrict (Set.Icc a b)), t ∈ Set.Ioo a b \ S := by
  rw [← MeasureTheory.Measure.restrict_congr_set MeasureTheory.Ioo_ae_eq_Icc]
  exact (MeasureTheory.ae_restrict_mem measurableSet_Ioo).and
    (MeasureTheory.ae_restrict_of_ae (hS.ae_notMem MeasureTheory.volume))

private lemma intervalIntegrable_subIcc {f : ℝ → ℝ} {a b c d : ℝ}
    (hf : IntervalIntegrable f MeasureTheory.volume a b)
    (hab : a ≤ b) (hcd : c ≤ d) (hac : a ≤ c) (hdb : d ≤ b) :
    IntervalIntegrable f MeasureTheory.volume c d :=
  hf.mono_set (by
    rw [Set.uIcc_of_le hcd, Set.uIcc_of_le hab]
    exact Set.Icc_subset_Icc hac hdb)

private lemma integral_mono_off_countable {a b : ℝ} {S : Set ℝ} {f g : ℝ → ℝ}
    (hab : a ≤ b) (hS : S.Countable)
    (hf : IntervalIntegrable f MeasureTheory.volume a b)
    (hg : IntervalIntegrable g MeasureTheory.volume a b)
    (hle : ∀ t ∈ Set.Ioo a b \ S, f t ≤ g t) :
    (∫ t in a..b, f t) ≤ ∫ t in a..b, g t :=
  intervalIntegral.integral_mono_ae_restrict hab hf hg
    ((ae_Ioo_diff_of_countable hS).mono fun t ht => hle t ht)

private lemma eq_of_hasDerivAt_off_countable_zero {a b : ℝ} {S : Set ℝ} {f : ℝ → ℝ}
    (hab : a ≤ b) (hS : S.Countable) (hf : ContinuousOn f (Set.Icc a b))
    (hd : ∀ t ∈ Set.Ioo a b \ S, HasDerivAt f 0 t) : f b = f a := by
  have h := MeasureTheory.integral_eq_of_hasDerivAt_off_countable_of_le f (fun _ => (0 : ℝ))
    hab hS hf hd intervalIntegrable_const
  simp only [intervalIntegral.integral_zero] at h
  linarith

private lemma sub_eq_const_of_hasDerivAt_off_countable {a b K : ℝ} {S : Set ℝ} {f : ℝ → ℝ}
    (hab : a ≤ b) (hS : S.Countable) (hf : ContinuousOn f (Set.Icc a b))
    (hd : ∀ t ∈ Set.Ioo a b \ S, HasDerivAt f K t) : f b - f a = K * (b - a) := by
  have h := MeasureTheory.integral_eq_of_hasDerivAt_off_countable_of_le f (fun _ => K)
    hab hS hf hd intervalIntegrable_const
  rw [intervalIntegral.integral_const, smul_eq_mul, mul_comm] at h
  linarith

private lemma sub_le_const_of_hasDerivAt_off_countable {a b : ℝ} (K : ℝ) {S : Set ℝ}
    {f f' : ℝ → ℝ} (hab : a ≤ b) (hS : S.Countable) (hf : ContinuousOn f (Set.Icc a b))
    (hd : ∀ t ∈ Set.Ioo a b \ S, HasDerivAt f (f' t) t)
    (hi : IntervalIntegrable f' MeasureTheory.volume a b)
    (hle : ∀ t ∈ Set.Ioo a b \ S, f' t ≤ K) : f b - f a ≤ K * (b - a) := by
  have h1 := MeasureTheory.integral_eq_of_hasDerivAt_off_countable_of_le f f' hab hS hf hd hi
  have h2 := integral_mono_off_countable hab hS hi intervalIntegrable_const hle
  rw [intervalIntegral.integral_const, smul_eq_mul, mul_comm] at h2
  linarith

private lemma const_le_sub_of_hasDerivAt_off_countable {a b : ℝ} (K : ℝ) {S : Set ℝ}
    {f f' : ℝ → ℝ} (hab : a ≤ b) (hS : S.Countable) (hf : ContinuousOn f (Set.Icc a b))
    (hd : ∀ t ∈ Set.Ioo a b \ S, HasDerivAt f (f' t) t)
    (hi : IntervalIntegrable f' MeasureTheory.volume a b)
    (hge : ∀ t ∈ Set.Ioo a b \ S, K ≤ f' t) : K * (b - a) ≤ f b - f a := by
  have h1 := MeasureTheory.integral_eq_of_hasDerivAt_off_countable_of_le f f' hab hS hf hd hi
  have h2 := integral_mono_off_countable hab hS intervalIntegrable_const hi hge
  rw [intervalIntegral.integral_const, smul_eq_mul, mul_comm] at h2
  linarith

private lemma landing_integral_v {S : Set ℝ} {g c h v0 m0 tf : ℝ} {y v m T : ℝ → ℝ}
    (L : Landing S g c h v0 m0 tf y v m T) : ∫ t in (0 : ℝ)..tf, v t = h := by
  have hneg : ∫ t in (0 : ℝ)..tf, -(v t) = y tf - y 0 :=
    MeasureTheory.integral_eq_of_hasDerivAt_off_countable_of_le y (fun t => -(v t))
      L.htf.le L.hS L.cy L.dy (L.cv.neg.intervalIntegrable_of_Icc L.htf.le)
  rw [intervalIntegral.integral_neg, L.yf, L.y0] at hneg
  linarith

private lemma landing_invariant {S : Set ℝ} {g c h v0 m0 tf : ℝ} {y v m T : ℝ → ℝ}
    (L : Landing S g c h v0 m0 tf y v m T) {t : ℝ} (ht : t ∈ Set.Icc 0 tf) :
    v t - g * t - c * Real.log (m t) = v0 - c * Real.log m0 := by
  set φ : ℝ → ℝ := fun u => v u - g * u - c * Real.log (m u)
  have hcont_log : ContinuousOn (fun u => Real.log (m u)) (Set.Icc 0 t) :=
    ContinuousOn.log (L.cm.mono (Set.Icc_subset_Icc_right ht.2)) fun u hu =>
      (L.mpos u ⟨hu.1, hu.2.trans ht.2⟩).ne'
  have hcont : ContinuousOn φ (Set.Icc 0 t) :=
    ((L.cv.mono (Set.Icc_subset_Icc_right ht.2)).sub (continuousOn_const.mul continuousOn_id)).sub
      (continuousOn_const.mul hcont_log)
  have hd : ∀ u ∈ Set.Ioo 0 t \ S, HasDerivAt φ 0 u := by
    intro u hu
    have hu' : u ∈ Set.Ioo 0 tf \ S := ⟨⟨hu.1.1, hu.1.2.trans_le ht.2⟩, hu.2⟩
    have hm_ne : m u ≠ 0 := (L.mpos u (Set.Ioo_subset_Icc_self hu'.1)).ne'
    have hdv := L.dv u hu'
    have hdm := L.dm u hu'
    have hgt : HasDerivAt (fun x => g * x) g u := by
      simpa using (hasDerivAt_id u).const_mul g
    have hlog : HasDerivAt (fun x => c * Real.log (m x)) (c * (-(T u) / c / m u)) u :=
      (hdm.log hm_ne).const_mul c
    convert (hdv.sub hgt).sub hlog using 1
    field_simp [L.hc.ne', hm_ne]
    ring
  have heq := eq_of_hasDerivAt_off_countable_zero ht.1 L.hS hcont hd
  simp only [φ, L.v0', L.m0', mul_zero, sub_zero] at heq
  exact heq

-- =====================================================================
-- G1: Sabit kutlede itkinin yaptigi is
-- =====================================================================

-- G1: Sabit kutlede itki isi, baslangic toplam mekanik enerjisine esittir.
theorem work_const_mass {S : Set ℝ} {g h v0 M tf : ℝ} {y v T : ℝ → ℝ}
    (hS : S.Countable) (htf : 0 < tf) (hM : 0 < M)
    (cy : ContinuousOn y (Set.Icc 0 tf))
    (cv : ContinuousOn v (Set.Icc 0 tf))
    (iT : IntervalIntegrable T MeasureTheory.volume 0 tf)
    (dy : ∀ t ∈ Set.Ioo 0 tf \ S, HasDerivAt y (-(v t)) t)
    (dv : ∀ t ∈ Set.Ioo 0 tf \ S, HasDerivAt v (g - T t / M) t)
    (y0 : y 0 = h) (v0' : v 0 = v0) (yf : y tf = 0) (vf : v tf = 0) :
    ∫ t in (0 : ℝ)..tf, T t * v t = M * v0 ^ 2 / 2 + M * g * h := by
  set E : ℝ → ℝ := fun t => M * v t ^ 2 / 2 + M * g * y t
  have hcont : ContinuousOn E (Set.Icc 0 tf) :=
    ((continuousOn_const.mul (cv.pow 2)).div_const 2).add (continuousOn_const.mul cy)
  have hd : ∀ t ∈ Set.Ioo 0 tf \ S, HasDerivAt E (-(T t * v t)) t := by
    intro t ht
    have h1 : HasDerivAt (fun u => M * v u ^ 2 / 2)
        (M * (2 * v t * (g - T t / M)) / 2) t := by
      convert (((dv t ht).pow 2).const_mul M).div_const 2 using 1
      ring
    have h2 : HasDerivAt (fun u => M * g * y u) (M * g * -(v t)) t :=
      (dy t ht).const_mul (M * g)
    convert h1.add h2 using 1
    field_simp [hM.ne']
    ring
  have hi : IntervalIntegrable (fun t => -(T t * v t)) MeasureTheory.volume 0 tf := by
    have hcv' : ContinuousOn v (Set.uIcc 0 tf) := by rwa [Set.uIcc_of_le htf.le]
    exact (iT.mul_continuousOn hcv').neg
  have hftc := MeasureTheory.integral_eq_of_hasDerivAt_off_countable_of_le E
    (fun t => -(T t * v t)) htf.le hS hcont hd hi
  rw [intervalIntegral.integral_neg] at hftc
  simp only [E, vf, yf, v0', y0, ne_eq, OfNat.ofNat_ne_zero, not_false_eq_true, zero_pow,
    mul_zero, zero_div, add_zero] at hftc
  linarith

-- =====================================================================
-- G2: Degisken kutlede itki isi ve sinirlari
-- =====================================================================

-- G2: Degisken kutlede itki isi ile yakitla atilan mekanik enerji arasindaki ozdeslik.
theorem work_var_mass {S : Set ℝ} {g c h v0 m0 tf : ℝ} {y v m T : ℝ → ℝ}
    (L : Landing S g c h v0 m0 tf y v m T) :
    ∫ t in (0 : ℝ)..tf, T t * v t =
      m0 * (v0 ^ 2 / 2 + g * h)
        - ∫ t in (0 : ℝ)..tf, T t / c * (v t ^ 2 / 2 + g * y t) := by
  set e : ℝ → ℝ := fun t => v t ^ 2 / 2 + g * y t
  set E : ℝ → ℝ := fun t => m t * e t
  have hce : ContinuousOn e (Set.Icc 0 tf) :=
    ((L.cv.pow 2).div_const 2).add (continuousOn_const.mul L.cy)
  have hcE : ContinuousOn E (Set.Icc 0 tf) := L.cm.mul hce
  have hd : ∀ t ∈ Set.Ioo 0 tf \ S,
      HasDerivAt E (-(T t * v t) - T t / c * e t) t := by
    intro t ht
    have hm_ne : m t ≠ 0 := (L.mpos t (Set.Ioo_subset_Icc_self ht.1)).ne'
    have hde : HasDerivAt e (-(T t * v t / m t)) t := by
      have h1 : HasDerivAt (fun u => v u ^ 2 / 2) (v t * (g - T t / m t)) t := by
        convert ((L.dv t ht).pow 2).div_const 2 using 1
        ring
      have h2 : HasDerivAt (fun u => g * y u) (g * -(v t)) t :=
        (L.dy t ht).const_mul g
      convert h1.add h2 using 1
      field_simp [hm_ne]
      ring
    convert (L.dm t ht).mul hde using 1
    field_simp [L.hc.ne', hm_ne]
    ring
  have hcv' : ContinuousOn v (Set.uIcc 0 tf) := by rw [Set.uIcc_of_le L.htf.le]; exact L.cv
  have hce' : ContinuousOn e (Set.uIcc 0 tf) := by rw [Set.uIcc_of_le L.htf.le]; exact hce
  have hi1 : IntervalIntegrable (fun t => -(T t * v t)) MeasureTheory.volume 0 tf :=
    (L.iT.mul_continuousOn hcv').neg
  have hi2 : IntervalIntegrable (fun t => T t / c * e t) MeasureTheory.volume 0 tf :=
    (L.iT.div_const c).mul_continuousOn hce'
  have hftc := MeasureTheory.integral_eq_of_hasDerivAt_off_countable_of_le E
    (fun t => -(T t * v t) - T t / c * e t) L.htf.le L.hS hcE hd (hi1.sub hi2)
  rw [intervalIntegral.integral_sub hi1 hi2, intervalIntegral.integral_neg] at hftc
  simp only [E, e, L.vf, L.yf, L.m0', L.v0', L.y0, ne_eq, OfNat.ofNat_ne_zero, not_false_eq_true,
    zero_pow, zero_div, mul_zero, add_zero] at hftc
  linarith

-- G2: Degisken kutlede itki isi, bitis ve baslangic kutleleriyle sinirlanir.
theorem work_bounds {S : Set ℝ} {g c h v0 m0 tf : ℝ} {y v m T : ℝ → ℝ}
    (L : Landing S g c h v0 m0 tf y v m T)
    (hv : ∀ t ∈ Set.Icc 0 tf, 0 ≤ v t)
    (hT : ∀ t ∈ Set.Icc 0 tf, 0 ≤ T t) :
    m tf * (v0 ^ 2 / 2 + g * h) ≤ ∫ t in (0 : ℝ)..tf, T t * v t ∧
    ∫ t in (0 : ℝ)..tf, T t * v t ≤ m0 * (v0 ^ 2 / 2 + g * h) := by
  set e : ℝ → ℝ := fun t => v t ^ 2 / 2 + g * y t
  set e0 : ℝ := v0 ^ 2 / 2 + g * h
  have hce : ContinuousOn e (Set.Icc 0 tf) :=
    ((L.cv.pow 2).div_const 2).add (continuousOn_const.mul L.cy)
  have hde : ∀ t ∈ Set.Ioo 0 tf \ S, HasDerivAt e (-(T t * v t / m t)) t := by
    intro t ht
    have hm_ne : m t ≠ 0 := (L.mpos t (Set.Ioo_subset_Icc_self ht.1)).ne'
    have h1 : HasDerivAt (fun u => v u ^ 2 / 2) (v t * (g - T t / m t)) t := by
      convert ((L.dv t ht).pow 2).div_const 2 using 1
      ring
    have h2 : HasDerivAt (fun u => g * y u) (g * -(v t)) t := (L.dy t ht).const_mul g
    convert h1.add h2 using 1
    field_simp [hm_ne]
    ring
  have hie_full : IntervalIntegrable (fun t => -(T t * v t / m t)) MeasureTheory.volume 0 tf := by
    have hvm : ContinuousOn (fun t => v t / m t) (Set.uIcc 0 tf) := by
      rw [Set.uIcc_of_le L.htf.le]
      exact L.cv.div L.cm fun t ht => (L.mpos t ht).ne'
    have h1 : IntervalIntegrable (fun t => -(T t * (v t / m t))) MeasureTheory.volume 0 tf :=
      (L.iT.mul_continuousOn hvm).neg
    convert h1 using 1
    ext t; ring
  have he_bounds : ∀ t ∈ Set.Icc 0 tf, 0 ≤ e t ∧ e t ≤ e0 := by
    intro t ht
    constructor
    · have hle : e tf - e t ≤ 0 * (tf - t) :=
        sub_le_const_of_hasDerivAt_off_countable 0 ht.2 L.hS
          (hce.mono (Set.Icc_subset_Icc_left ht.1))
          (fun u hu => hde u ⟨⟨ht.1.trans_lt hu.1.1, hu.1.2⟩, hu.2⟩)
          (intervalIntegrable_subIcc hie_full L.htf.le ht.2 ht.1 le_rfl)
          (fun u hu => by
            have hu' : u ∈ Set.Icc 0 tf := ⟨ht.1.trans hu.1.1.le, hu.1.2.le⟩
            have hnum : 0 ≤ T u * v u := mul_nonneg (hT u hu') (hv u hu')
            have hpos : 0 < m u := L.mpos u hu'
            exact neg_nonpos.mpr (div_nonneg hnum hpos.le))
      have hef : e tf = 0 := by simp [e, L.vf, L.yf]
      linarith
    · have hle : e t - e 0 ≤ 0 * (t - 0) :=
        sub_le_const_of_hasDerivAt_off_countable 0 ht.1 L.hS
          (hce.mono (Set.Icc_subset_Icc_right ht.2))
          (fun u hu => hde u ⟨⟨hu.1.1, hu.1.2.trans_le ht.2⟩, hu.2⟩)
          (intervalIntegrable_subIcc hie_full L.htf.le ht.1 le_rfl ht.2)
          (fun u hu => by
            have hu' : u ∈ Set.Icc 0 tf := ⟨hu.1.1.le, hu.1.2.le.trans ht.2⟩
            have hnum : 0 ≤ T u * v u := mul_nonneg (hT u hu') (hv u hu')
            have hpos : 0 < m u := L.mpos u hu'
            exact neg_nonpos.mpr (div_nonneg hnum hpos.le))
      have he0' : e 0 = e0 := by simp [e, e0, L.v0', L.y0]
      linarith
  have hce' : ContinuousOn e (Set.uIcc 0 tf) := by rw [Set.uIcc_of_le L.htf.le]; exact hce
  have hi_Tc : IntervalIntegrable (fun t => T t / c) MeasureTheory.volume 0 tf :=
    L.iT.div_const c
  have hi_Tce : IntervalIntegrable (fun t => T t / c * e t) MeasureTheory.volume 0 tf :=
    hi_Tc.mul_continuousOn hce'
  have hdm_int : ∫ t in (0 : ℝ)..tf, T t / c = m0 - m tf := by
    have hftc := MeasureTheory.integral_eq_of_hasDerivAt_off_countable_of_le m
      (fun t => -(T t) / c) L.htf.le L.hS L.cm L.dm (L.iT.neg.div_const c)
    have hneg : (fun t => -(T t) / c) = fun t => -(T t / c) := by ext t; ring
    rw [hneg, intervalIntegral.integral_neg, L.m0'] at hftc
    linarith
  have hlow : 0 ≤ ∫ t in (0 : ℝ)..tf, T t / c * e t :=
    intervalIntegral.integral_nonneg L.htf.le fun t ht =>
      mul_nonneg (div_nonneg (hT t ht) L.hc.le) (he_bounds t ht).1
  have hup : (∫ t in (0 : ℝ)..tf, T t / c * e t) ≤ (m0 - m tf) * e0 := by
    have h1 : (∫ t in (0 : ℝ)..tf, T t / c * e t) ≤ ∫ t in (0 : ℝ)..tf, T t / c * e0 :=
      intervalIntegral.integral_mono_on L.htf.le hi_Tce (hi_Tc.mul_const e0) fun t ht =>
        mul_le_mul_of_nonneg_left (he_bounds t ht).2 (div_nonneg (hT t ht) L.hc.le)
    rw [intervalIntegral.integral_mul_const, hdm_int] at h1
    exact h1
  have hwork := work_var_mass L
  dsimp only [e, e0] at hlow hup ⊢
  constructor <;> nlinarith

-- =====================================================================
-- G3: Yakit tuketimi yalniz inis suresine baglidir
-- =====================================================================

-- G3: Harcanan yakit orani yalniz baslangic hizi ve inis suresiyle belirlenir.
theorem fuel_eq {S : Set ℝ} {g c h v0 m0 tf : ℝ} {y v m T : ℝ → ℝ}
    (L : Landing S g c h v0 m0 tf y v m T) :
    c * Real.log (m0 / m tf) = v0 + g * tf := by
  have hinv := landing_invariant L ⟨L.htf.le, le_rfl⟩
  rw [L.vf] at hinv
  have hm0_pos : 0 < m0 := L.m0' ▸ L.mpos 0 ⟨le_rfl, L.htf.le⟩
  have hmf_pos : 0 < m tf := L.mpos tf ⟨L.htf.le, le_rfl⟩
  rw [Real.log_div hm0_pos.ne' hmf_pos.ne']
  linarith

-- G3: Daha kisa inis suresi, sonda daha fazla kalan kutle verir.
theorem fuel_mono {S1 S2 : Set ℝ} {g c h v0 m0 t1 t2 : ℝ}
    {y1 v1 m1 T1 y2 v2 m2 T2 : ℝ → ℝ} (hg : 0 < g)
    (L1 : Landing S1 g c h v0 m0 t1 y1 v1 m1 T1)
    (L2 : Landing S2 g c h v0 m0 t2 y2 v2 m2 T2) (h12 : t1 < t2) :
    m2 t2 < m1 t1 := by
  have heq1 := fuel_eq L1
  have heq2 := fuel_eq L2
  have hlog : Real.log (m0 / m1 t1) < Real.log (m0 / m2 t2) := by
    have hmul : c * Real.log (m0 / m1 t1) < c * Real.log (m0 / m2 t2) := by nlinarith
    exact lt_of_mul_lt_mul_left hmul L1.hc.le
  have hm0_pos : 0 < m0 := L1.m0' ▸ L1.mpos 0 ⟨le_rfl, L1.htf.le⟩
  have hm1_pos : 0 < m1 t1 := L1.mpos t1 ⟨L1.htf.le, le_rfl⟩
  have hm2_pos : 0 < m2 t2 := L2.mpos t2 ⟨L2.htf.le, le_rfl⟩
  have hdiv : m0 / m1 t1 < m0 / m2 t2 :=
    (Real.log_lt_log_iff (div_pos hm0_pos hm1_pos) (div_pos hm0_pos hm2_pos)).mp hlog
  rw [div_lt_div_iff₀ hm1_pos hm2_pos] at hdiv
  nlinarith

-- =====================================================================
-- G4: Teorem 3 - Sinirli itki ivmesi altinda en kisa inis
-- =====================================================================

-- G4: Optimal atesleme anindaki hiz.
noncomputable def vIgn (g A h v0 : ℝ) : ℝ :=
  Real.sqrt ((v0 ^ 2 + 2 * g * h) * (A - g) / A)

-- G4: Optimal atesleme ani.
noncomputable def tSw (g A h v0 : ℝ) : ℝ :=
  (vIgn g A h v0 - v0) / g

-- G4: En kisa inis suresi.
noncomputable def tMin (g A h v0 : ℝ) : ℝ :=
  tSw g A h v0 + vIgn g A h v0 / (A - g)

-- G4: Optimal hiz profili.
noncomputable def vOpt (g A h v0 t : ℝ) : ℝ :=
  min (v0 + g * t) ((A - g) * (tMin g A h v0 - t))

private lemma vIgn_sq {g A h v0 : ℝ} (hg : 0 < g) (hA : g < A) (hh0 : 0 < h) :
    vIgn g A h v0 ^ 2 = (v0 ^ 2 + 2 * g * h) * (A - g) / A := by
  unfold vIgn
  apply Real.sq_sqrt
  have hAg : 0 < A - g := by linarith
  have hApos : 0 < A := by linarith
  have hnum : 0 ≤ v0 ^ 2 + 2 * g * h := by nlinarith [sq_nonneg v0]
  exact div_nonneg (mul_nonneg hnum hAg.le) hApos.le

private lemma vIgn_pos {g A h v0 : ℝ} (hg : 0 < g) (hA : g < A) (hh0 : 0 < h) :
    0 < vIgn g A h v0 := by
  unfold vIgn
  apply Real.sqrt_pos.mpr
  have hAg : 0 < A - g := by linarith
  have hApos : 0 < A := by linarith
  have hnum : 0 < v0 ^ 2 + 2 * g * h := by nlinarith [sq_nonneg v0]
  exact div_pos (mul_pos hnum hAg) hApos

private lemma v0_le_vIgn {g A h v0 : ℝ} (hg : 0 < g) (hA : g < A) (hv0 : 0 ≤ v0)
    (hh0 : 0 < h) (hh : v0 ^ 2 / (2 * (A - g)) ≤ h) :
    v0 ≤ vIgn g A h v0 := by
  have hAg : 0 < A - g := by linarith
  have hApos : 0 < A := by linarith
  have hsq : v0 ^ 2 ≤ vIgn g A h v0 ^ 2 := by
    rw [vIgn_sq hg hA hh0]
    rw [div_le_iff₀ (by linarith : (0 : ℝ) < 2 * (A - g))] at hh
    rw [le_div_iff₀ hApos]
    nlinarith
  have hpos := vIgn_pos hg hA hh0 (v0 := v0)
  nlinarith

private lemma vOpt_diff_lines {g A h v0 : ℝ} (hg : 0 < g) (hA : g < A) (t : ℝ) :
    (v0 + g * t) - (A - g) * (tMin g A h v0 - t) = A * (t - tSw g A h v0) := by
  have hAg : A - g ≠ 0 := by linarith
  unfold tMin tSw
  field_simp [hg.ne', hAg]
  ring

private lemma vOpt_eq_left {g A h v0 t : ℝ} (hg : 0 < g) (hA : g < A)
    (ht : t ≤ tSw g A h v0) : vOpt g A h v0 t = v0 + g * t := by
  unfold vOpt
  apply min_eq_left
  have hdiff := vOpt_diff_lines (h := h) (v0 := v0) hg hA t
  have hApos : 0 < A := by linarith
  nlinarith

private lemma vOpt_eq_right {g A h v0 t : ℝ} (hg : 0 < g) (hA : g < A)
    (ht : tSw g A h v0 ≤ t) : vOpt g A h v0 t = (A - g) * (tMin g A h v0 - t) := by
  unfold vOpt
  apply min_eq_right
  have hdiff := vOpt_diff_lines (h := h) (v0 := v0) hg hA t
  have hApos : 0 < A := by linarith
  nlinarith

-- G4: Optimal hiz profilinin varligi, sinir kosullari, turevleri ve toplam yuksekligi.
theorem opt_exists {g A h v0 : ℝ} (hg : 0 < g) (hA : g < A) (hv0 : 0 ≤ v0)
    (hh0 : 0 < h) (hh : v0 ^ 2 / (2 * (A - g)) ≤ h) :
    0 ≤ tSw g A h v0 ∧ tSw g A h v0 < tMin g A h v0 ∧
    vOpt g A h v0 0 = v0 ∧ vOpt g A h v0 (tMin g A h v0) = 0 ∧
    (∀ t ∈ Set.Ioo 0 (tSw g A h v0), HasDerivAt (vOpt g A h v0) g t) ∧
    (∀ t ∈ Set.Ioo (tSw g A h v0) (tMin g A h v0),
      HasDerivAt (vOpt g A h v0) (g - A) t) ∧
    (∀ t ∈ Set.Icc 0 (tMin g A h v0), 0 ≤ vOpt g A h v0 t) ∧
    ∫ t in (0 : ℝ)..(tMin g A h v0), vOpt g A h v0 t = h := by
  have hAg : 0 < A - g := by linarith
  have hApos : 0 < A := by linarith
  have hvi_pos := vIgn_pos hg hA hh0 (v0 := v0)
  have hv0_le := v0_le_vIgn hg hA hv0 hh0 hh
  have htSw_nonneg : 0 ≤ tSw g A h v0 := div_nonneg (by linarith) hg.le
  have htSw_lt : tSw g A h v0 < tMin g A h v0 := by
    unfold tMin
    linarith [div_pos hvi_pos hAg]
  refine ⟨htSw_nonneg, htSw_lt, ?_, ?_, ?_, ?_, ?_, ?_⟩
  · rw [vOpt_eq_left hg hA htSw_nonneg]
    ring
  · rw [vOpt_eq_right hg hA htSw_lt.le]
    ring
  · intro t ht
    have hev : vOpt g A h v0 =ᶠ[nhds t] fun u => v0 + g * u := by
      filter_upwards [Iio_mem_nhds ht.2] with u hu
      exact vOpt_eq_left hg hA (le_of_lt hu)
    have hd : HasDerivAt (fun u => v0 + g * u) g t := by
      simpa using ((hasDerivAt_id t).const_mul g).const_add v0
    exact hd.congr_of_eventuallyEq hev
  · intro t ht
    have hev : vOpt g A h v0 =ᶠ[nhds t] fun u => (A - g) * (tMin g A h v0 - u) := by
      filter_upwards [Ioi_mem_nhds ht.1] with u hu
      exact vOpt_eq_right hg hA (le_of_lt hu)
    have hd0 : HasDerivAt (fun u => tMin g A h v0 - u) (0 - 1) t :=
      (hasDerivAt_const t (tMin g A h v0)).sub (hasDerivAt_id t)
    have hd : HasDerivAt (fun u => (A - g) * (tMin g A h v0 - u)) (g - A) t := by
      convert hd0.const_mul (A - g) using 1
      ring
    exact hd.congr_of_eventuallyEq hev
  · intro t ht
    unfold vOpt
    exact le_min (by nlinarith [ht.1]) (by nlinarith [ht.2])
  · have hcont : Continuous (vOpt g A h v0) :=
      (continuous_const.add (continuous_const.mul continuous_id)).min
        (continuous_const.mul (continuous_const.sub continuous_id))
    have hsplit := (intervalIntegral.integral_add_adjacent_intervals
      (hcont.intervalIntegrable (μ := MeasureTheory.volume) 0 (tSw g A h v0))
      (hcont.intervalIntegrable (μ := MeasureTheory.volume)
        (tSw g A h v0) (tMin g A h v0))).symm
    rw [hsplit]
    have hint1 : ∫ t in (0 : ℝ)..(tSw g A h v0), vOpt g A h v0 t =
        v0 * tSw g A h v0 + g * tSw g A h v0 ^ 2 / 2 := by
      have hcongr : ∫ t in (0 : ℝ)..(tSw g A h v0), vOpt g A h v0 t =
          ∫ t in (0 : ℝ)..(tSw g A h v0), (v0 + g * t) :=
        intervalIntegral.integral_congr fun t ht => by
          rw [Set.uIcc_of_le htSw_nonneg] at ht
          exact vOpt_eq_left hg hA ht.2
      rw [hcongr]
      have hftc := intervalIntegral.integral_eq_sub_of_hasDerivAt
        (f := fun t => v0 * t + g * t ^ 2 / 2)
        (f' := fun t => v0 + g * t) (a := 0) (b := tSw g A h v0)
        (fun t _ => by
          have h1 : HasDerivAt (fun u => v0 * u) v0 t := by
            simpa using (hasDerivAt_id t).const_mul v0
          have hsq : HasDerivAt (fun u : ℝ => u ^ 2) ((2 : ℕ) * t ^ (2 - 1)) t :=
            hasDerivAt_pow 2 t
          have h2 : HasDerivAt (fun u => g * u ^ 2 / 2) (g * t) t := by
            convert (hsq.const_mul g).div_const 2 using 1
            norm_num
            ring
          exact h1.add h2)
        ((continuous_const.add (continuous_const.mul continuous_id)).intervalIntegrable _ _)
      simpa using hftc
    have hint2 : ∫ t in (tSw g A h v0)..(tMin g A h v0), vOpt g A h v0 t =
        (A - g) * (tMin g A h v0 - tSw g A h v0) ^ 2 / 2 := by
      have hcongr : ∫ t in (tSw g A h v0)..(tMin g A h v0), vOpt g A h v0 t =
          ∫ t in (tSw g A h v0)..(tMin g A h v0), (A - g) * (tMin g A h v0 - t) :=
        intervalIntegral.integral_congr fun t ht => by
          rw [Set.uIcc_of_le htSw_lt.le] at ht
          exact vOpt_eq_right hg hA ht.1
      rw [hcongr]
      have hftc := intervalIntegral.integral_eq_sub_of_hasDerivAt
        (f := fun t => -((A - g) * (tMin g A h v0 - t) ^ 2 / 2))
        (f' := fun t => (A - g) * (tMin g A h v0 - t))
        (a := tSw g A h v0) (b := tMin g A h v0)
        (fun t _ => by
          have hd0 : HasDerivAt (fun u => tMin g A h v0 - u) (0 - 1) t :=
            (hasDerivAt_const t (tMin g A h v0)).sub (hasDerivAt_id t)
          convert (((hd0.pow 2).const_mul (A - g)).div_const 2).neg using 1
          norm_num
          ring)
        ((continuous_const.mul (continuous_const.sub continuous_id)).intervalIntegrable _ _)
      simpa using hftc
    rw [hint1, hint2]
    have hsub : tMin g A h v0 - tSw g A h v0 = vIgn g A h v0 / (A - g) := by
      unfold tMin; ring
    rw [hsub]
    have hsq := vIgn_sq hg hA hh0 (v0 := v0)
    unfold tSw
    have hcalc : v0 * ((vIgn g A h v0 - v0) / g) + g * ((vIgn g A h v0 - v0) / g) ^ 2 / 2 +
        (A - g) * (vIgn g A h v0 / (A - g)) ^ 2 / 2 =
        (A * vIgn g A h v0 ^ 2 - (A - g) * v0 ^ 2) / (2 * g * (A - g)) := by
      field_simp [hg.ne', hAg.ne']
      ring
    rw [hcalc, hsq]
    field_simp [hg.ne', hAg.ne', hApos.ne']
    ring

private lemma v_le_envelope {S : Set ℝ} {g A v0 tf : ℝ} {v q : ℝ → ℝ}
    (hS : S.Countable) (htf : 0 < tf) (cv : ContinuousOn v (Set.Icc 0 tf))
    (dv : ∀ t ∈ Set.Ioo 0 tf \ S, HasDerivAt v (g - q t) t)
    (hq : ∀ t ∈ Set.Ioo 0 tf \ S, 0 ≤ q t ∧ q t ≤ A)
    (iq : IntervalIntegrable q MeasureTheory.volume 0 tf)
    (v0' : v 0 = v0) (vf : v tf = 0) {t : ℝ} (ht : t ∈ Set.Icc 0 tf) :
    v t ≤ min (v0 + g * t) ((A - g) * (tf - t)) := by
  have hi_full : IntervalIntegrable (fun u => g - q u) MeasureTheory.volume 0 tf :=
    intervalIntegrable_const.sub iq
  refine le_min ?_ ?_
  · have hle := sub_le_const_of_hasDerivAt_off_countable g ht.1 hS
      (cv.mono (Set.Icc_subset_Icc_right ht.2))
      (fun u hu => dv u ⟨⟨hu.1.1, hu.1.2.trans_le ht.2⟩, hu.2⟩)
      (intervalIntegrable_subIcc hi_full htf.le ht.1 le_rfl ht.2)
      (fun u hu => by
        have hqu := (hq u ⟨⟨hu.1.1, hu.1.2.trans_le ht.2⟩, hu.2⟩).1
        linarith)
    linarith
  · have hge := const_le_sub_of_hasDerivAt_off_countable (g - A) ht.2 hS
      (cv.mono (Set.Icc_subset_Icc_left ht.1))
      (fun u hu => dv u ⟨⟨ht.1.trans_lt hu.1.1, hu.1.2⟩, hu.2⟩)
      (intervalIntegrable_subIcc hi_full htf.le ht.2 ht.1 le_rfl)
      (fun u hu => by
        have hqu := (hq u ⟨⟨ht.1.trans_lt hu.1.1, hu.1.2⟩, hu.2⟩).2
        linarith)
    linarith

-- G4: Sinirli itki ivmesi altinda herhangi bir inisin suresi tMin degerinden az olamaz.
theorem min_time {S : Set ℝ} {g A h v0 tf : ℝ} {v q : ℝ → ℝ}
    (hg : 0 < g) (hA : g < A) (hv0 : 0 ≤ v0) (hh0 : 0 < h)
    (hh : v0 ^ 2 / (2 * (A - g)) ≤ h)
    (hS : S.Countable) (htf : 0 < tf) (cv : ContinuousOn v (Set.Icc 0 tf))
    (dv : ∀ t ∈ Set.Ioo 0 tf \ S, HasDerivAt v (g - q t) t)
    (hq : ∀ t ∈ Set.Ioo 0 tf \ S, 0 ≤ q t ∧ q t ≤ A)
    (iq : IntervalIntegrable q MeasureTheory.volume 0 tf)
    (v0' : v 0 = v0) (vf : v tf = 0)
    (ih : ∫ t in (0 : ℝ)..tf, v t = h) :
    tMin g A h v0 ≤ tf := by
  by_contra hnot
  have hlt : tf < tMin g A h v0 := lt_of_not_ge hnot
  have hopt := opt_exists hg hA hv0 hh0 hh
  have hcont : Continuous (vOpt g A h v0) :=
    (continuous_const.add (continuous_const.mul continuous_id)).min
      (continuous_const.mul (continuous_const.sub continuous_id))
  have hle_int : (∫ t in (0 : ℝ)..tf, v t) ≤ ∫ t in (0 : ℝ)..tf, vOpt g A h v0 t := by
    refine intervalIntegral.integral_mono_on htf.le (cv.intervalIntegrable_of_Icc htf.le)
      (hcont.intervalIntegrable 0 tf) fun t ht => ?_
    have hv_le := v_le_envelope hS htf cv dv hq iq v0' vf ht
    refine hv_le.trans (min_le_min le_rfl ?_)
    nlinarith
  have hpos_rem : 0 < ∫ t in tf..(tMin g A h v0), vOpt g A h v0 t := by
    refine intervalIntegral.integral_pos hlt hcont.continuousOn
      (fun t ht => hopt.2.2.2.2.2.2.1 t ⟨htf.le.trans ht.1.le, ht.2⟩) ?_
    refine ⟨(tf + tMin g A h v0) / 2, ⟨by linarith, by linarith⟩, ?_⟩
    unfold vOpt
    exact lt_min (by nlinarith) (by nlinarith)
  have hsplit := intervalIntegral.integral_add_adjacent_intervals
    (hcont.intervalIntegrable (μ := MeasureTheory.volume) 0 tf)
    (hcont.intervalIntegrable (μ := MeasureTheory.volume) tf (tMin g A h v0))
  linarith only [ih, hle_int, hpos_rem, hsplit, hopt.2.2.2.2.2.2.2]

-- G4: En kisa sureye ulasan inisin hiz profili her anda vOpt ile ozdestir.
theorem min_time_unique {S : Set ℝ} {g A h v0 tf : ℝ} {v q : ℝ → ℝ}
    (hg : 0 < g) (hA : g < A) (hv0 : 0 ≤ v0) (hh0 : 0 < h)
    (hh : v0 ^ 2 / (2 * (A - g)) ≤ h)
    (hS : S.Countable) (htf : 0 < tf) (cv : ContinuousOn v (Set.Icc 0 tf))
    (dv : ∀ t ∈ Set.Ioo 0 tf \ S, HasDerivAt v (g - q t) t)
    (hq : ∀ t ∈ Set.Ioo 0 tf \ S, 0 ≤ q t ∧ q t ≤ A)
    (iq : IntervalIntegrable q MeasureTheory.volume 0 tf)
    (v0' : v 0 = v0) (vf : v tf = 0)
    (ih : ∫ t in (0 : ℝ)..tf, v t = h)
    (heq : tf = tMin g A h v0) :
    ∀ t ∈ Set.Icc 0 tf, v t = vOpt g A h v0 t := by
  have hopt := opt_exists hg hA hv0 hh0 hh
  have hcont : Continuous (vOpt g A h v0) :=
    (continuous_const.add (continuous_const.mul continuous_id)).min
      (continuous_const.mul (continuous_const.sub continuous_id))
  have hle : ∀ t ∈ Set.Icc 0 tf, v t ≤ vOpt g A h v0 t := by
    intro t ht
    simpa [vOpt, heq] using v_le_envelope hS htf cv dv hq iq v0' vf ht
  intro t ht
  by_contra hne
  have hlt_pt : v t < vOpt g A h v0 t := lt_of_le_of_ne (hle t ht) hne
  have hlt_int := intervalIntegral.integral_lt_integral_of_continuousOn_of_le_of_exists_lt
    htf cv hcont.continuousOn (fun u hu => hle u (Set.Ioc_subset_Icc_self hu)) ⟨t, ht, hlt_pt⟩
  rw [ih, heq, hopt.2.2.2.2.2.2.2] at hlt_int
  exact lt_irrefl h hlt_int

-- G4: Baslangic hizi v0'dan durmak icin gereken en az dusus mesafesi.
theorem height_needed {S : Set ℝ} {g A v0 tf : ℝ} {v q : ℝ → ℝ}
    (hg : 0 < g) (hA : g < A) (hv0 : 0 ≤ v0)
    (hS : S.Countable) (htf : 0 < tf) (cv : ContinuousOn v (Set.Icc 0 tf))
    (dv : ∀ t ∈ Set.Ioo 0 tf \ S, HasDerivAt v (g - q t) t)
    (hq : ∀ t ∈ Set.Ioo 0 tf \ S, 0 ≤ q t ∧ q t ≤ A)
    (iq : IntervalIntegrable q MeasureTheory.volume 0 tf)
    (v0' : v 0 = v0) (vf : v tf = 0) :
    ∃ s ∈ Set.Icc 0 tf, v0 ^ 2 / (2 * (A - g)) ≤ ∫ t in (0 : ℝ)..s, v t := by
  have _ := hg
  have hAg : 0 < A - g := by linarith
  have hi_full : IntervalIntegrable (fun u => g - q u) MeasureTheory.volume 0 tf :=
    intervalIntegrable_const.sub iq
  have hv_lb : ∀ t ∈ Set.Icc 0 tf, v0 - (A - g) * t ≤ v t := by
    intro t ht
    have hge := const_le_sub_of_hasDerivAt_off_countable (g - A) ht.1 hS
      (cv.mono (Set.Icc_subset_Icc_right ht.2))
      (fun u hu => dv u ⟨⟨hu.1.1, hu.1.2.trans_le ht.2⟩, hu.2⟩)
      (intervalIntegrable_subIcc hi_full htf.le ht.1 le_rfl ht.2)
      (fun u hu => by
        have hqu := (hq u ⟨⟨hu.1.1, hu.1.2.trans_le ht.2⟩, hu.2⟩).2
        linarith)
    linarith
  set s : ℝ := v0 / (A - g)
  have hs0 : 0 ≤ s := div_nonneg hv0 hAg.le
  have hstf : s ≤ tf := by
    have htf_lb := hv_lb tf ⟨htf.le, le_rfl⟩
    rw [vf] at htf_lb
    exact (div_le_iff₀ hAg).mpr (by linarith)
  refine ⟨s, ⟨hs0, hstf⟩, ?_⟩
  have hlin_int : ∫ t in (0 : ℝ)..s, (v0 - (A - g) * t) = v0 ^ 2 / (2 * (A - g)) := by
    have hftc := intervalIntegral.integral_eq_sub_of_hasDerivAt
      (f := fun t => v0 * t - (A - g) * t ^ 2 / 2)
      (f' := fun t => v0 - (A - g) * t) (a := 0) (b := s)
      (fun t _ => by
        have h1 : HasDerivAt (fun u => v0 * u) v0 t := by
          simpa using (hasDerivAt_id t).const_mul v0
        have hsq : HasDerivAt (fun u : ℝ => u ^ 2) ((2 : ℕ) * t ^ (2 - 1)) t :=
          hasDerivAt_pow 2 t
        have h2 : HasDerivAt (fun u => (A - g) * u ^ 2 / 2) ((A - g) * t) t := by
          convert (hsq.const_mul (A - g)).div_const 2 using 1
          norm_num
          ring
        exact h1.sub h2)
      ((continuous_const.sub (continuous_const.mul continuous_id)).intervalIntegrable _ _)
    simp only [mul_zero, ne_eq, OfNat.ofNat_ne_zero, not_false_eq_true, zero_pow, zero_div,
      sub_zero] at hftc
    rw [hftc]
    simp only [s]
    field_simp [hAg.ne']
    ring
  rw [← hlin_int]
  refine intervalIntegral.integral_mono_on hs0
    ((continuous_const.sub (continuous_const.mul continuous_id)).intervalIntegrable _ _)
    ((cv.mono (Set.Icc_subset_Icc_right hstf)).intervalIntegrable_of_Icc hs0)
    fun t ht => hv_lb t ⟨ht.1, ht.2.trans hstf⟩

-- K1: En kisa sureye ulasan iniste itki ivmesi anahtarlama oncesi 0, sonrasi A'dir.
theorem min_time_thrust_unique {S : Set ℝ} {g A h v0 tf : ℝ} {v q : ℝ → ℝ}
    (hg : 0 < g) (hA : g < A) (hv0 : 0 ≤ v0) (hh0 : 0 < h)
    (hh : v0 ^ 2 / (2 * (A - g)) ≤ h)
    (hS : S.Countable) (htf : 0 < tf) (cv : ContinuousOn v (Set.Icc 0 tf))
    (dv : ∀ t ∈ Set.Ioo 0 tf \ S, HasDerivAt v (g - q t) t)
    (hq : ∀ t ∈ Set.Ioo 0 tf \ S, 0 ≤ q t ∧ q t ≤ A)
    (iq : IntervalIntegrable q MeasureTheory.volume 0 tf)
    (v0' : v 0 = v0) (vf : v tf = 0)
    (ih : ∫ t in (0 : ℝ)..tf, v t = h)
    (heq : tf = tMin g A h v0) :
    (∀ t ∈ Set.Ioo 0 (tSw g A h v0) \ S, q t = 0) ∧
    (∀ t ∈ Set.Ioo (tSw g A h v0) tf \ S, q t = A) := by
  have hv_eq := min_time_unique hg hA hv0 hh0 hh hS htf cv dv hq iq v0' vf ih heq
  have hopt := opt_exists hg hA hv0 hh0 hh
  have htSw0 : 0 ≤ tSw g A h v0 := hopt.1
  have htSw_lt : tSw g A h v0 < tf := by rw [heq]; exact hopt.2.1
  have hd_left := hopt.2.2.2.2.1
  have hd_right := hopt.2.2.2.2.2.1
  constructor
  · intro t ht
    have ht_full : t ∈ Set.Ioo 0 tf := ⟨ht.1.1, ht.1.2.trans htSw_lt⟩
    have hev : v =ᶠ[nhds t] vOpt g A h v0 := by
      filter_upwards [isOpen_Ioo.mem_nhds ht_full] with u hu
      exact hv_eq u (Set.Ioo_subset_Icc_self hu)
    have hd1 : HasDerivAt v (g - q t) t := dv t ⟨ht_full, ht.2⟩
    have hd2 : HasDerivAt v g t := (hd_left t ht.1).congr_of_eventuallyEq hev
    have huniq := hd1.unique hd2
    linarith
  · intro t ht
    have ht_full : t ∈ Set.Ioo 0 tf := ⟨htSw0.trans_lt ht.1.1, ht.1.2⟩
    have hev : v =ᶠ[nhds t] vOpt g A h v0 := by
      filter_upwards [isOpen_Ioo.mem_nhds ht_full] with u hu
      exact hv_eq u (Set.Ioo_subset_Icc_self hu)
    have hd1 : HasDerivAt v (g - q t) t := dv t ⟨ht_full, ht.2⟩
    have ht_opt : t ∈ Set.Ioo (tSw g A h v0) (tMin g A h v0) := by
      rw [← heq]
      exact ht.1
    have hd2 : HasDerivAt v (g - A) t := (hd_right t ht_opt).congr_of_eventuallyEq hev
    have huniq := hd1.unique hd2
    linarith

-- =====================================================================
-- G5: Teorem 4 - Sabit en buyuk itki ve azalan kutlede en kisa inis
-- =====================================================================

-- G5: Sabit Tmax siniri ve azalan kutlede sifir-Tmax anahtarlamali inis en kisadir.
theorem min_time_mass {S1 S2 : Set ℝ} {g c h v0 m0 Tmax t1 t2 ts : ℝ}
    {y1 v1 m1 T1 y2 v2 m2 T2 : ℝ → ℝ}
    (hg : 0 < g) (hv0 : 0 ≤ v0) (hh : 0 < h) (hTm : m0 * g < Tmax)
    (L1 : Landing S1 g c h v0 m0 t1 y1 v1 m1 T1)
    (b1 : ∀ t ∈ Set.Ioo 0 t1 \ S1, 0 ≤ T1 t ∧ T1 t ≤ Tmax)
    (L2 : Landing S2 g c h v0 m0 t2 y2 v2 m2 T2)
    (hts : 0 ≤ ts ∧ ts ≤ t2)
    (c0 : ∀ t ∈ Set.Ioo 0 ts, T2 t = 0)
    (c1 : ∀ t ∈ Set.Ioo ts t2, T2 t = Tmax) : t2 ≤ t1 := by
  have _ := hh
  have hm0_pos : 0 < m0 := L1.m0' ▸ L1.mpos 0 ⟨le_rfl, L1.htf.le⟩
  have hTmax_pos : 0 < Tmax := by nlinarith
  have hm_end : ∀ {S : Set ℝ} {tf : ℝ} {y v m T : ℝ → ℝ}
      (L : Landing S g c h v0 m0 tf y v m T),
      m tf = m0 * Real.exp (-(v0 + g * tf) / c) := by
    intro S tf y v m T L
    have hfe := fuel_eq L
    have hmf_pos : 0 < m tf := L.mpos tf ⟨L.htf.le, le_rfl⟩
    have hlog : Real.log (m0 / m tf) = (v0 + g * tf) / c :=
      (eq_div_iff L.hc.ne').mpr (by linarith)
    have hexp : m0 / m tf = Real.exp ((v0 + g * tf) / c) := by
      rw [← hlog, Real.exp_log (div_pos hm0_pos hmf_pos)]
    have hdiv : m tf = m0 / Real.exp ((v0 + g * tf) / c) := by
      rw [eq_div_iff (Real.exp_pos _).ne', ← hexp]
      field_simp [hmf_pos.ne']
    rw [hdiv, div_eq_mul_inv, ← Real.exp_neg, neg_div]
  have hm1_end : m1 t1 = m0 * Real.exp (-(v0 + g * t1) / c) := hm_end L1
  have hm2_end : m2 t2 = m0 * Real.exp (-(v0 + g * t2) / c) := hm_end L2
  have him1 : IntervalIntegrable (fun u => -(T1 u) / c) MeasureTheory.volume 0 t1 :=
    L1.iT.neg.div_const c
  have hm1_le_m0 : ∀ t ∈ Set.Icc 0 t1, m1 t ≤ m0 := by
    intro t ht
    have hle := sub_le_const_of_hasDerivAt_off_countable 0 ht.1 L1.hS
      (L1.cm.mono (Set.Icc_subset_Icc_right ht.2))
      (fun u hu => L1.dm u ⟨⟨hu.1.1, hu.1.2.trans_le ht.2⟩, hu.2⟩)
      (intervalIntegrable_subIcc him1 L1.htf.le ht.1 le_rfl ht.2)
      (fun u hu => by
        have hT0 := (b1 u ⟨⟨hu.1.1, hu.1.2.trans_le ht.2⟩, hu.2⟩).1
        exact div_nonpos_of_nonpos_of_nonneg (neg_nonpos.mpr hT0) L1.hc.le)
    rw [L1.m0'] at hle
    linarith
  have hm1_le_back : ∀ t ∈ Set.Icc 0 t1, m1 t ≤ m1 t1 + Tmax / c * (t1 - t) := by
    intro t ht
    have hge := const_le_sub_of_hasDerivAt_off_countable (-(Tmax / c)) ht.2 L1.hS
      (L1.cm.mono (Set.Icc_subset_Icc_left ht.1))
      (fun u hu => L1.dm u ⟨⟨ht.1.trans_lt hu.1.1, hu.1.2⟩, hu.2⟩)
      (intervalIntegrable_subIcc him1 L1.htf.le ht.2 ht.1 le_rfl)
      (fun u hu => by
        have hTle := (b1 u ⟨⟨ht.1.trans_lt hu.1.1, hu.1.2⟩, hu.2⟩).2
        have h1 : -Tmax ≤ -(T1 u) := by linarith
        have h2 : -Tmax / c ≤ -(T1 u) / c := div_le_div_of_nonneg_right h1 L1.hc.le
        rwa [neg_div] at h2)
    linarith
  have hm2_left : ∀ t ∈ Set.Icc 0 ts, m2 t = m0 := by
    intro t ht
    have heq := eq_of_hasDerivAt_off_countable_zero ht.1 L2.hS
      (L2.cm.mono (Set.Icc_subset_Icc_right (ht.2.trans hts.2)))
      (fun u hu => by
        have hu' : u ∈ Set.Ioo 0 t2 \ S2 :=
          ⟨⟨hu.1.1, hu.1.2.trans_le (ht.2.trans hts.2)⟩, hu.2⟩
        have hT : T2 u = 0 := c0 u ⟨hu.1.1, hu.1.2.trans_le ht.2⟩
        simpa [hT] using L2.dm u hu')
    rwa [L2.m0'] at heq
  have hv2_left : ∀ t ∈ Set.Icc 0 ts, v2 t = v0 + g * t := by
    intro t ht
    have heq := sub_eq_const_of_hasDerivAt_off_countable ht.1 L2.hS
      (L2.cv.mono (Set.Icc_subset_Icc_right (ht.2.trans hts.2)))
      (fun u hu => by
        have hu' : u ∈ Set.Ioo 0 t2 \ S2 :=
          ⟨⟨hu.1.1, hu.1.2.trans_le (ht.2.trans hts.2)⟩, hu.2⟩
        have hT : T2 u = 0 := c0 u ⟨hu.1.1, hu.1.2.trans_le ht.2⟩
        simpa [hT] using L2.dv u hu')
    rw [L2.v0'] at heq
    linarith
  have hm2_right : ∀ t ∈ Set.Icc ts t2, m2 t = m2 t2 + Tmax / c * (t2 - t) := by
    intro t ht
    have heq := sub_eq_const_of_hasDerivAt_off_countable ht.2 L2.hS
      (L2.cm.mono (Set.Icc_subset_Icc_left (hts.1.trans ht.1)))
      (fun u hu => by
        have hu' : u ∈ Set.Ioo 0 t2 \ S2 :=
          ⟨⟨(hts.1.trans ht.1).trans_lt hu.1.1, hu.1.2⟩, hu.2⟩
        have hT : T2 u = Tmax := c1 u ⟨ht.1.trans_lt hu.1.1, hu.1.2⟩
        have hd := L2.dm u hu'
        rw [hT, neg_div] at hd
        exact hd)
    linarith
  have hm2_le_m0_right : ∀ t ∈ Set.Icc ts t2, m2 t ≤ m0 := by
    intro t ht
    have heq := sub_eq_const_of_hasDerivAt_off_countable ht.1 L2.hS
      (L2.cm.mono (Set.Icc_subset_Icc hts.1 ht.2))
      (fun u hu => by
        have hu' : u ∈ Set.Ioo 0 t2 \ S2 :=
          ⟨⟨hts.1.trans_lt hu.1.1, hu.1.2.trans_le ht.2⟩, hu.2⟩
        have hT : T2 u = Tmax := c1 u ⟨hu.1.1, hu.1.2.trans_le ht.2⟩
        have hd := L2.dm u hu'
        rw [hT, neg_div] at hd
        exact hd)
    rw [hm2_left ts ⟨hts.1, le_rfl⟩] at heq
    have hnonneg : 0 ≤ Tmax / c * (t - ts) := mul_nonneg (div_nonneg hTmax_pos.le L2.hc.le)
      (sub_nonneg.mpr ht.1)
    linarith
  have hv2_right_lb : ∀ t ∈ Set.Icc ts t2, (Tmax / m0 - g) * (t2 - t) ≤ v2 t := by
    intro t ht
    have hcont_d : ContinuousOn (fun u => g - Tmax / m2 u) (Set.Icc t t2) :=
      continuousOn_const.sub (continuousOn_const.div
        (L2.cm.mono (Set.Icc_subset_Icc_left (hts.1.trans ht.1)))
        fun u hu => (L2.mpos u ⟨(hts.1.trans ht.1).trans hu.1, hu.2⟩).ne')
    have hle := sub_le_const_of_hasDerivAt_off_countable (g - Tmax / m0) ht.2 L2.hS
      (L2.cv.mono (Set.Icc_subset_Icc_left (hts.1.trans ht.1)))
      (fun u hu => by
        have hu' : u ∈ Set.Ioo 0 t2 \ S2 :=
          ⟨⟨(hts.1.trans ht.1).trans_lt hu.1.1, hu.1.2⟩, hu.2⟩
        have hT : T2 u = Tmax := c1 u ⟨ht.1.trans_lt hu.1.1, hu.1.2⟩
        simpa [hT] using L2.dv u hu')
      (hcont_d.intervalIntegrable_of_Icc ht.2)
      (fun u hu => by
        have hu_ts : u ∈ Set.Icc ts t2 := ⟨ht.1.trans hu.1.1.le, hu.1.2.le⟩
        have hm_pos : 0 < m2 u := L2.mpos u ⟨hts.1.trans hu_ts.1, hu_ts.2⟩
        have hm_le : m2 u ≤ m0 := hm2_le_m0_right u hu_ts
        have hdiv : Tmax / m0 ≤ Tmax / m2 u :=
          div_le_div_of_nonneg_left hTmax_pos.le hm_pos hm_le
        linarith)
    rw [L2.vf] at hle
    linarith
  by_contra hnot
  have hlt : t1 < t2 := lt_of_not_ge hnot
  have hF_mono : m1 t1 + Tmax / c * t1 ≤ m2 t2 + Tmax / c * t2 := by
    set F : ℝ → ℝ := fun s => m0 * Real.exp (-(v0 + g * s) / c) + Tmax / c * s
    set F' : ℝ → ℝ := fun s => (Tmax - g * m0 * Real.exp (-(v0 + g * s) / c)) / c
    have hdF : ∀ s, HasDerivAt F (F' s) s := by
      intro s
      have harg : HasDerivAt (fun u => -(v0 + g * u) / c) (-(g / c)) s := by
        have h1 : HasDerivAt (fun u => v0 + g * u) g s := by
          simpa using ((hasDerivAt_id s).const_mul g).const_add v0
        convert (h1.neg.div_const c) using 1
        ring
      have h1 : HasDerivAt (fun u => m0 * Real.exp (-(v0 + g * u) / c))
          (m0 * (Real.exp (-(v0 + g * s) / c) * -(g / c))) s :=
        (harg.exp).const_mul m0
      have h2 : HasDerivAt (fun u => Tmax / c * u) (Tmax / c) s := by
        simpa using (hasDerivAt_id s).const_mul (Tmax / c)
      convert h1.add h2 using 1
      simp only [F']
      field_simp [L1.hc.ne']
      ring
    have hcontF' : Continuous F' := by
      unfold F'
      fun_prop
    have hftc := intervalIntegral.integral_eq_sub_of_hasDerivAt (fun s _ => hdF s)
      (hcontF'.intervalIntegrable t1 t2)
    have hnonneg : 0 ≤ ∫ s in t1..t2, F' s := by
      refine intervalIntegral.integral_nonneg hlt.le fun s hs => ?_
      have hs0 : 0 ≤ s := L1.htf.le.trans hs.1
      have hexp_le : Real.exp (-(v0 + g * s) / c) ≤ 1 :=
        Real.exp_le_one_iff.mpr (div_nonpos_of_nonpos_of_nonneg (by nlinarith) L1.hc.le)
      have hnum : 0 ≤ Tmax - g * m0 * Real.exp (-(v0 + g * s) / c) := by
        nlinarith [mul_pos hg hm0_pos]
      exact div_nonneg hnum L1.hc.le
    have hleF : F t1 ≤ F t2 := by linarith
    simpa [F, hm1_end, hm2_end] using hleF
  have hv1_le_v2 : ∀ t ∈ Set.Icc 0 t1, v1 t ≤ v2 t := by
    intro t ht
    have hm_le : m1 t ≤ m2 t := by
      rcases le_total t ts with hts_le | hts_ge
      · rw [hm2_left t ⟨ht.1, hts_le⟩]
        exact hm1_le_m0 t ht
      · have ht2 : t ∈ Set.Icc ts t2 := ⟨hts_ge, ht.2.trans hlt.le⟩
        rw [hm2_right t ht2]
        have h1 := hm1_le_back t ht
        linarith
    have hinv1 := landing_invariant L1 ht
    have hinv2 := landing_invariant L2 ⟨ht.1, ht.2.trans hlt.le⟩
    have hm1_pos : 0 < m1 t := L1.mpos t ht
    have hlog_le : Real.log (m1 t) ≤ Real.log (m2 t) := Real.log_le_log hm1_pos hm_le
    nlinarith [L1.hc]
  have hint1 : ∫ t in (0 : ℝ)..t1, v1 t = h := landing_integral_v L1
  have hint2 : ∫ t in (0 : ℝ)..t2, v2 t = h := landing_integral_v L2
  have hle_int : (∫ t in (0 : ℝ)..t1, v1 t) ≤ ∫ t in (0 : ℝ)..t1, v2 t :=
    intervalIntegral.integral_mono_on L1.htf.le
      (L1.cv.intervalIntegrable_of_Icc L1.htf.le)
      ((L2.cv.mono (Set.Icc_subset_Icc_right hlt.le)).intervalIntegrable_of_Icc L1.htf.le)
      hv1_le_v2
  have hpos_rem : 0 < ∫ t in t1..t2, v2 t := by
    have hTm_diff : 0 < Tmax / m0 - g := by
      rw [sub_pos, lt_div_iff₀ hm0_pos]
      linarith
    refine intervalIntegral.integral_pos hlt
      (L2.cv.mono (Set.Icc_subset_Icc_left L1.htf.le))
      (fun t ht => by
        rcases le_total t ts with hle | hge
        · rw [hv2_left t ⟨L1.htf.le.trans ht.1.le, hle⟩]
          nlinarith [L1.htf.le.trans ht.1.le]
        · have hlb := hv2_right_lb t ⟨hge, ht.2⟩
          nlinarith [ht.2]) ?_
    refine ⟨(t1 + t2) / 2, ⟨by linarith, by linarith⟩, ?_⟩
    rcases le_total ((t1 + t2) / 2) ts with hle | hge
    · rw [hv2_left _ ⟨by linarith [L1.htf], hle⟩]
      nlinarith [L1.htf]
    · have hlb := hv2_right_lb _ ⟨hge, by linarith⟩
      nlinarith
  have hsplit := intervalIntegral.integral_add_adjacent_intervals
    ((L2.cv.mono (Set.Icc_subset_Icc_right hlt.le)).intervalIntegrable_of_Icc
      (μ := MeasureTheory.volume) L1.htf.le)
    ((L2.cv.mono (Set.Icc_subset_Icc_left L1.htf.le)).intervalIntegrable_of_Icc
      (μ := MeasureTheory.volume) hlt.le)
  linarith only [hint1, hint2, hle_int, hpos_rem, hsplit]

-- K5: Azalan kutlede tam itkiyle durus suresi tf'yi, gereken yukseklik h'yi asmaz.
theorem height_needed_mass {S : Set ℝ} {g c h v0 m0 Tmax tf s1 : ℝ} {y v m T : ℝ → ℝ}
    (hg : 0 < g) (hv0 : 0 ≤ v0)
    (hTm : m0 * g < Tmax) (L : Landing S g c h v0 m0 tf y v m T)
    (b : ∀ t ∈ Set.Ioo 0 tf \ S, 0 ≤ T t ∧ T t ≤ Tmax)
    (hs0 : 0 ≤ s1) (hs1 : Tmax * s1 < c * m0)
    (hs : v0 + g * s1 + c * Real.log (1 - Tmax * s1 / (c * m0)) = 0)
    (hy : ∀ t ∈ Set.Icc 0 tf, 0 ≤ y t) :
    s1 ≤ tf ∧
    ∫ t in (0 : ℝ)..s1, (v0 + g * t + c * Real.log (1 - Tmax * t / (c * m0))) ≤ h := by
  have _ := hv0
  have hm0_pos : 0 < m0 := L.m0' ▸ L.mpos 0 ⟨le_rfl, L.htf.le⟩
  have hTmax_pos : 0 < Tmax := by nlinarith
  have hcm0_pos : 0 < c * m0 := mul_pos L.hc hm0_pos
  have him : IntervalIntegrable (fun u => -(T u) / c) MeasureTheory.volume 0 tf :=
    L.iT.neg.div_const c
  have hm_lb : ∀ t ∈ Set.Icc 0 tf, m0 - Tmax * t / c ≤ m t := by
    intro t ht
    have hge := const_le_sub_of_hasDerivAt_off_countable (-(Tmax / c)) ht.1 L.hS
      (L.cm.mono (Set.Icc_subset_Icc_right ht.2))
      (fun u hu => L.dm u ⟨⟨hu.1.1, hu.1.2.trans_le ht.2⟩, hu.2⟩)
      (intervalIntegrable_subIcc him L.htf.le ht.1 le_rfl ht.2)
      (fun u hu => by
        have hTle := (b u ⟨⟨hu.1.1, hu.1.2.trans_le ht.2⟩, hu.2⟩).2
        have h1 : -Tmax ≤ -(T u) := by linarith
        have h2 : -Tmax / c ≤ -(T u) / c := div_le_div_of_nonneg_right h1 L.hc.le
        rwa [neg_div] at h2)
    rw [L.m0'] at hge
    have hmul : -(Tmax / c) * (t - 0) = -(Tmax * t / c) := by ring
    linarith
  set f : ℝ → ℝ := fun t => v0 + g * t + c * Real.log (1 - Tmax * t / (c * m0))
  have harg_pos : ∀ t, t ≤ s1 → 0 < 1 - Tmax * t / (c * m0) := by
    intro t ht
    have hlt : Tmax * t < c * m0 := by nlinarith
    have hdiv : Tmax * t / (c * m0) < 1 := (div_lt_one hcm0_pos).mpr hlt
    linarith
  have hf_le_v : ∀ t ∈ Set.Icc 0 tf, t ≤ s1 → f t ≤ v t := by
    intro t ht hts
    have hinv := landing_invariant L ht
    have hmt_pos : 0 < m t := L.mpos t ht
    have hrat_le : 1 - Tmax * t / (c * m0) ≤ m t / m0 := by
      have h1 := hm_lb t ht
      rw [le_div_iff₀ hm0_pos]
      have h2 : (1 - Tmax * t / (c * m0)) * m0 = m0 - Tmax * t / c := by
        field_simp [L.hc.ne', hm0_pos.ne']
      linarith
    have hlog_le : Real.log (1 - Tmax * t / (c * m0)) ≤ Real.log (m t / m0) :=
      Real.log_le_log (harg_pos t hts) hrat_le
    rw [Real.log_div hmt_pos.ne' hm0_pos.ne'] at hlog_le
    dsimp only [f]
    nlinarith [L.hc]
  have hs1_le_tf : s1 ≤ tf := by
    by_contra hnot
    have hlt : tf < s1 := lt_of_not_ge hnot
    have hftf_le : f tf ≤ 0 := by
      have h1 := hf_le_v tf ⟨L.htf.le, le_rfl⟩ hlt.le
      rwa [L.vf] at h1
    set f' : ℝ → ℝ := fun t => g - Tmax / (m0 * (1 - Tmax * t / (c * m0)))
    have hdf : ∀ t ∈ Set.uIcc tf s1, HasDerivAt f (f' t) t := by
      intro t ht
      rw [Set.uIcc_of_le hlt.le] at ht
      have hpos := harg_pos t ht.2
      have hlin : HasDerivAt (fun u => 1 - Tmax * u / (c * m0)) (-(Tmax / (c * m0))) t := by
        have h1 : HasDerivAt (fun u => Tmax * u) Tmax t := by
          simpa using (hasDerivAt_id t).const_mul Tmax
        convert (hasDerivAt_const t (1 : ℝ)).sub (h1.div_const (c * m0)) using 1
        ring
      have hlog : HasDerivAt (fun u => c * Real.log (1 - Tmax * u / (c * m0)))
          (c * (-(Tmax / (c * m0)) / (1 - Tmax * t / (c * m0)))) t :=
        (hlin.log hpos.ne').const_mul c
      have hvg : HasDerivAt (fun u => v0 + g * u) g t := by
        simpa using ((hasDerivAt_id t).const_mul g).const_add v0
      convert hvg.add hlog using 1
      dsimp only [f']
      field_simp [L.hc.ne', hm0_pos.ne', hpos.ne']
      ring
    have hcontf' : ContinuousOn f' (Set.Icc tf s1) := by
      refine continuousOn_const.sub (continuousOn_const.div ?_ ?_)
      · exact continuousOn_const.mul
          (continuousOn_const.sub ((continuousOn_const.mul continuousOn_id).div_const (c * m0)))
      · intro t ht
        exact (mul_pos hm0_pos (harg_pos t ht.2)).ne'
    have hftc := intervalIntegral.integral_eq_sub_of_hasDerivAt hdf
      (hcontf'.intervalIntegrable_of_Icc hlt.le)
    have hle_const : (∫ t in tf..s1, f' t) ≤ ∫ _t in tf..s1, (g - Tmax / m0) := by
      refine intervalIntegral.integral_mono_on hlt.le
        (hcontf'.intervalIntegrable_of_Icc hlt.le) intervalIntegrable_const fun t ht => ?_
      have ht0 : 0 ≤ t := L.htf.le.trans ht.1
      have hpos := harg_pos t ht.2
      have hle1 : 1 - Tmax * t / (c * m0) ≤ 1 := by
        have hnn : 0 ≤ Tmax * t / (c * m0) := div_nonneg (mul_nonneg hTmax_pos.le ht0) hcm0_pos.le
        linarith
      have hm_le : m0 * (1 - Tmax * t / (c * m0)) ≤ m0 := by nlinarith
      have hdiv : Tmax / m0 ≤ Tmax / (m0 * (1 - Tmax * t / (c * m0))) :=
        div_le_div_of_nonneg_left hTmax_pos.le (mul_pos hm0_pos hpos) hm_le
      dsimp only [f']
      linarith
    rw [intervalIntegral.integral_const, smul_eq_mul] at hle_const
    have hneg_slope : g - Tmax / m0 < 0 := by
      rw [sub_neg, lt_div_iff₀ hm0_pos]
      linarith
    have hneg_prod : (s1 - tf) * (g - Tmax / m0) < 0 :=
      mul_neg_of_pos_of_neg (by linarith) hneg_slope
    have hfs1 : f s1 = 0 := hs
    linarith
  refine ⟨hs1_le_tf, ?_⟩
  have hcontf : ContinuousOn f (Set.Icc 0 s1) := by
    refine (continuousOn_const.add (continuousOn_const.mul continuousOn_id)).add
      (continuousOn_const.mul (ContinuousOn.log ?_ ?_))
    · exact continuousOn_const.sub ((continuousOn_const.mul continuousOn_id).div_const (c * m0))
    · intro t ht
      exact (harg_pos t ht.2).ne'
  have hint_le : (∫ t in (0 : ℝ)..s1, f t) ≤ ∫ t in (0 : ℝ)..s1, v t :=
    intervalIntegral.integral_mono_on hs0
      (hcontf.intervalIntegrable_of_Icc hs0)
      ((L.cv.mono (Set.Icc_subset_Icc_right hs1_le_tf)).intervalIntegrable_of_Icc hs0)
      fun t ht => hf_le_v t ⟨ht.1, ht.2.trans hs1_le_tf⟩ ht.2
  have hneg_y : ∫ t in (0 : ℝ)..s1, -(v t) = y s1 - y 0 :=
    MeasureTheory.integral_eq_of_hasDerivAt_off_countable_of_le y (fun t => -(v t))
      hs0 L.hS (L.cy.mono (Set.Icc_subset_Icc_right hs1_le_tf))
      (fun u hu => L.dy u ⟨⟨hu.1.1, hu.1.2.trans_le hs1_le_tf⟩, hu.2⟩)
      ((L.cv.mono (Set.Icc_subset_Icc_right hs1_le_tf)).neg.intervalIntegrable_of_Icc hs0)
  rw [intervalIntegral.integral_neg, L.y0] at hneg_y
  have hy_s1 : 0 ≤ y s1 := hy s1 ⟨hs0, hs1_le_tf⟩
  linarith

-- =====================================================================
-- G6: Gecikme, itki eksigi ve guvenlik payi cebiri
-- =====================================================================

-- G6: Atesleme gecikmesi d sonunda carpma hizinin karesi.
theorem delay_speed {g A : ℝ} (hA : g < A) (vi d : ℝ) :
    (vi + g * d) ^ 2
      - 2 * (A - g) * (vi ^ 2 / (2 * (A - g)) - vi * d - g * d ^ 2 / 2)
      = A * d * (2 * vi + g * d) := by
  have hAg : A - g ≠ 0 := by linarith
  field_simp [hAg]
  ring

-- G6: Itki eksigi oraninda carpma hizinin karesi.
theorem deficit_speed {g A : ℝ} (hA : g < A) (vi ε : ℝ) :
    vi ^ 2 - 2 * ((1 - ε) * A - g) * (vi ^ 2 / (2 * (A - g)))
      = 2 * ε * A * (vi ^ 2 / (2 * (A - g))) := by
  have hAg : A - g ≠ 0 := by linarith
  field_simp [hAg]
  ring

-- G6: Gecikmeli ateslemenin kurtarilabilir olma kosulu ile irtifa payi kosulu esdegerdir.
theorem margin_iff {g A : ℝ} (hg : 0 < g) (hA : g < A) (va ha d : ℝ) :
    (va + g * d) ^ 2 / (2 * (A - g)) ≤ ha - (va * d + g * d ^ 2 / 2) ↔
      va * d + g * d ^ 2 / 2 ≤ ha - (va ^ 2 + 2 * g * ha) / (2 * A) := by
  have hAg : 0 < 2 * (A - g) := by linarith
  have hA0 : 0 < A := by linarith
  have h2A : 0 < 2 * A := by linarith
  rw [div_le_iff₀ hAg]
  constructor <;> intro h
  · have hmul : 2 * A * (va * d + g * d ^ 2 / 2) ≤ 2 * A * ha - (va ^ 2 + 2 * g * ha) := by
      nlinarith
    have hdiv : va * d + g * d ^ 2 / 2 ≤ (2 * A * ha - (va ^ 2 + 2 * g * ha)) / (2 * A) :=
      (le_div_iff₀ h2A).mpr (by linarith)
    have hrhs : (2 * A * ha - (va ^ 2 + 2 * g * ha)) / (2 * A) =
        ha - (va ^ 2 + 2 * g * ha) / (2 * A) := by
      field_simp [hA0.ne']
    linarith
  · have hmul : 2 * A * (va * d + g * d ^ 2 / 2) ≤
        2 * A * (ha - (va ^ 2 + 2 * g * ha) / (2 * A)) :=
      mul_le_mul_of_nonneg_left h h2A.le
    have hrhs : 2 * A * (ha - (va ^ 2 + 2 * g * ha) / (2 * A)) =
        2 * A * ha - (va ^ 2 + 2 * g * ha) := by
      field_simp [hA0.ne']
    nlinarith

-- K2: Gecikme boyunca dusulen mesafenin atesleme yuksekligini asmamasi icin d siniri.
theorem delay_range {g A vi d : ℝ} (hg : 0 < g) (hA : g < A) (hv : 0 < vi) (hd : 0 ≤ d) :
    vi * d + g * d ^ 2 / 2 ≤ vi ^ 2 / (2 * (A - g)) ↔
      d ≤ vi / g * (Real.sqrt (A / (A - g)) - 1) := by
  have hAg : 0 < A - g := by linarith
  have hApos : 0 < A := by linarith
  set s : ℝ := Real.sqrt (A / (A - g))
  have hs_nonneg : 0 ≤ s := Real.sqrt_nonneg _
  have hs_sq : s ^ 2 = A / (A - g) := Real.sq_sqrt (div_nonneg hApos.le hAg.le)
  have h1 : vi * d + g * d ^ 2 / 2 ≤ vi ^ 2 / (2 * (A - g)) ↔
      (vi + g * d) ^ 2 ≤ (vi * s) ^ 2 := by
    have hlhs : (vi + g * d) ^ 2 = vi ^ 2 + 2 * g * (vi * d + g * d ^ 2 / 2) := by ring
    have hrhs : (vi * s) ^ 2 = vi ^ 2 + 2 * g * (vi ^ 2 / (2 * (A - g))) := by
      rw [mul_pow, hs_sq]
      field_simp [hAg.ne']
      ring
    rw [hlhs, hrhs]
    constructor <;> intro h <;> nlinarith
  have h2 : (vi + g * d) ^ 2 ≤ (vi * s) ^ 2 ↔ vi + g * d ≤ vi * s := by
    have hnn1 : 0 ≤ vi + g * d := by nlinarith
    have hnn2 : 0 ≤ vi * s := mul_nonneg hv.le hs_nonneg
    constructor <;> intro h <;> nlinarith
  have h3 : vi + g * d ≤ vi * s ↔ d ≤ vi / g * (s - 1) := by
    have heq : g * (vi / g * (s - 1)) = vi * s - vi := by
      field_simp [hg.ne']
    constructor <;> intro h
    · have hgd : g * d ≤ g * (vi / g * (s - 1)) := by linarith
      exact le_of_mul_le_mul_left hgd hg
    · have hgd : g * d ≤ g * (vi / g * (s - 1)) := mul_le_mul_of_nonneg_left h hg.le
      linarith
  exact h1.trans (h2.trans h3)

-- K2: Atesleme gecikmesi d sonunda carpma hizinin karekok bicimi.
theorem delay_impact {g A vi d vc : ℝ} (hg : 0 < g) (hA : g < A) (hv : 0 ≤ vi) (hd : 0 ≤ d)
    (hc : 0 ≤ vc)
    (hE : vc ^ 2 = (vi + g * d) ^ 2
      - 2 * (A - g) * (vi ^ 2 / (2 * (A - g)) - vi * d - g * d ^ 2 / 2)) :
    vc = Real.sqrt (A * d * (2 * vi + g * d)) := by
  have _ := hg
  have _ := hv
  have _ := hd
  rw [delay_speed hA vi d] at hE
  rw [← hE, Real.sqrt_sq hc]

-- K3: Irtifa payi formulundeki esik yuksekligi optimal atesleme yuksekligine esittir.
theorem margin_height {g A h v0 va ha : ℝ} (hg : 0 < g) (hA : g < A) (hh : 0 < h)
    (hva : va ^ 2 = v0 ^ 2 + 2 * g * (h - ha)) :
    (va ^ 2 + 2 * g * ha) / (2 * A) = vIgn g A h v0 ^ 2 / (2 * (A - g)) := by
  have hAg : A - g ≠ 0 := by linarith
  have hApos : A ≠ 0 := by linarith
  rw [hva, vIgn_sq hg hA hh]
  field_simp [hApos, hAg]
  ring

-- =====================================================================
-- G7: Kule yakalama yuku
-- =====================================================================

-- G7: Yay-kutle yakalama modelinde en buyuk kol yuku.
noncomputable def Nmax (m g k v θ : ℝ) : ℝ :=
  (1 - θ) * m * g + Real.sqrt (((1 - θ) * m * g) ^ 2 + k * m * v ^ 2)

-- G7: Yakalama surecinde kol yuku her anda Nmax degerini asmaz.
theorem load_bound {m g k v θ : ℝ} (hm : 0 < m) (hk : 0 < k) {x w : ℝ → ℝ}
    (dx : ∀ t, HasDerivAt x (w t) t)
    (dw : ∀ t, HasDerivAt w ((1 - θ) * g - k / m * x t) t)
    (x0 : x 0 = 0) (w0 : w 0 = v) : ∀ t, k * x t ≤ Nmax m g k v θ := by
  set W : ℝ := (1 - θ) * m * g
  set E : ℝ → ℝ := fun t => m * w t ^ 2 / 2 + k * x t ^ 2 / 2 - W * x t
  have hdE : ∀ t, HasDerivAt E 0 t := by
    intro t
    have h1 : HasDerivAt (fun u => m * w u ^ 2 / 2)
        (m * (2 * w t * ((1 - θ) * g - k / m * x t)) / 2) t := by
      convert (((dw t).pow 2).const_mul m).div_const 2 using 1
      ring
    have h2 : HasDerivAt (fun u => k * x u ^ 2 / 2) (k * (2 * x t * w t) / 2) t := by
      convert (((dx t).pow 2).const_mul k).div_const 2 using 1
      ring
    have h3 : HasDerivAt (fun u => W * x u) (W * w t) t := (dx t).const_mul W
    convert (h1.add h2).sub h3 using 1
    simp only [W]
    field_simp [hm.ne']
    ring
  intro t
  have hconst : E t = E 0 := by
    have hftc := intervalIntegral.integral_eq_sub_of_hasDerivAt (a := 0) (b := t)
      (fun u _ => hdE u) intervalIntegrable_const
    simp only [intervalIntegral.integral_zero] at hftc
    linarith
  simp only [E, x0, w0, ne_eq, OfNat.ofNat_ne_zero, not_false_eq_true, zero_pow, mul_zero,
    zero_div, add_zero, sub_zero] at hconst
  have hsq : (k * x t - W) ^ 2 ≤ W ^ 2 + k * m * v ^ 2 := by
    have hkmw : 0 ≤ k * m * w t ^ 2 := by positivity
    nlinarith
  have hR_nonneg : 0 ≤ W ^ 2 + k * m * v ^ 2 := by positivity
  have hR_sq : Real.sqrt (W ^ 2 + k * m * v ^ 2) ^ 2 = W ^ 2 + k * m * v ^ 2 :=
    Real.sq_sqrt hR_nonneg
  have hR_pos : 0 ≤ Real.sqrt (W ^ 2 + k * m * v ^ 2) := Real.sqrt_nonneg _
  unfold Nmax
  nlinarith

-- G7: Yakalama surecinde en buyuk kol yuku Nmax degerine t >= 0 aninda ulasilir.
theorem load_attained {m g k v θ : ℝ} (hm : 0 < m) (hk : 0 < k) {x w : ℝ → ℝ}
    (dx : ∀ t, HasDerivAt x (w t) t)
    (dw : ∀ t, HasDerivAt w ((1 - θ) * g - k / m * x t) t)
    (x0 : x 0 = 0) (w0 : w 0 = v) :
    ∃ t, 0 ≤ t ∧ k * x t = Nmax m g k v θ := by
  set W : ℝ := (1 - θ) * m * g
  set ω : ℝ := Real.sqrt (k / m)
  have hω_pos : 0 < ω := Real.sqrt_pos.mpr (div_pos hk hm)
  have hω_sq : ω ^ 2 = k / m := Real.sq_sqrt (div_pos hk hm).le
  set xs : ℝ → ℝ := fun t => W / k * (1 - Real.cos (ω * t)) + v / ω * Real.sin (ω * t)
  set ws : ℝ → ℝ := fun t => W * ω / k * Real.sin (ω * t) + v * Real.cos (ω * t)
  have dxs : ∀ t, HasDerivAt xs (ws t) t := by
    intro t
    have hlin : HasDerivAt (fun u => ω * u) ω t := by
      simpa using (hasDerivAt_id t).const_mul ω
    have hcos : HasDerivAt (fun u => Real.cos (ω * u)) (-Real.sin (ω * t) * ω) t :=
      (Real.hasDerivAt_cos (ω * t)).comp t hlin
    have hsin : HasDerivAt (fun u => Real.sin (ω * u)) (Real.cos (ω * t) * ω) t :=
      (Real.hasDerivAt_sin (ω * t)).comp t hlin
    have h1 := ((hasDerivAt_const t (1 : ℝ)).sub hcos).const_mul (W / k)
    have h2 := hsin.const_mul (v / ω)
    convert h1.add h2 using 1
    simp only [ws]
    field_simp [hk.ne', hω_pos.ne']
    ring
  have dws : ∀ t, HasDerivAt ws ((1 - θ) * g - k / m * xs t) t := by
    intro t
    have hlin : HasDerivAt (fun u => ω * u) ω t := by
      simpa using (hasDerivAt_id t).const_mul ω
    have hcos : HasDerivAt (fun u => Real.cos (ω * u)) (-Real.sin (ω * t) * ω) t :=
      (Real.hasDerivAt_cos (ω * t)).comp t hlin
    have hsin : HasDerivAt (fun u => Real.sin (ω * u)) (Real.cos (ω * t) * ω) t :=
      (Real.hasDerivAt_sin (ω * t)).comp t hlin
    have h1 := hsin.const_mul (W * ω / k)
    have h2 := hcos.const_mul v
    convert h1.add h2 using 1
    have hrew : W * ω / k * (Real.cos (ω * t) * ω) + v * (-Real.sin (ω * t) * ω) =
        W * ω ^ 2 / k * Real.cos (ω * t) - v * ω * Real.sin (ω * t) := by ring
    rw [hrew, hω_sq]
    have hterm : k / m * (v / ω * Real.sin (ω * t)) = v * ω * Real.sin (ω * t) := by
      rw [← hω_sq]
      field_simp [hω_pos.ne']
    simp only [xs, mul_add, hterm, W]
    field_simp [hm.ne', hk.ne']
    ring
  have huniq : ∀ t, x t = xs t := by
    set F : ℝ → ℝ := fun t => m * (w t - ws t) ^ 2 / 2 + k * (x t - xs t) ^ 2 / 2
    have hdF : ∀ t, HasDerivAt F 0 t := by
      intro t
      have hdu : HasDerivAt (fun u => x u - xs u) (w t - ws t) t := (dx t).sub (dxs t)
      have hdp : HasDerivAt (fun u => w u - ws u) (-(k / m) * (x t - xs t)) t := by
        convert (dw t).sub (dws t) using 1
        ring
      have h1 : HasDerivAt (fun u => m * (w u - ws u) ^ 2 / 2)
          (m * (2 * (w t - ws t) * (-(k / m) * (x t - xs t))) / 2) t := by
        convert ((hdp.pow 2).const_mul m).div_const 2 using 1
        ring
      have h2 : HasDerivAt (fun u => k * (x u - xs u) ^ 2 / 2)
          (k * (2 * (x t - xs t) * (w t - ws t)) / 2) t := by
        convert ((hdu.pow 2).const_mul k).div_const 2 using 1
        ring
      convert h1.add h2 using 1
      field_simp [hm.ne']
      ring
    intro t
    have hconst : F t = F 0 := by
      have hftc := intervalIntegral.integral_eq_sub_of_hasDerivAt (a := 0) (b := t)
        (fun u _ => hdF u) intervalIntegrable_const
      simp only [intervalIntegral.integral_zero] at hftc
      linarith
    have hF0 : F 0 = 0 := by
      simp [F, xs, ws, x0, w0]
    rw [hF0] at hconst
    dsimp only [F] at hconst
    have h1 : 0 ≤ m * (w t - ws t) ^ 2 / 2 := by positivity
    have h2 : 0 ≤ k * (x t - xs t) ^ 2 / 2 := by positivity
    have hsq0 : (x t - xs t) ^ 2 = 0 := by nlinarith
    have hdiff0 : x t - xs t = 0 := sq_eq_zero_iff.mp hsq0
    linarith
  set R : ℝ := Real.sqrt (W ^ 2 + k * m * v ^ 2)
  have hR_nonneg : 0 ≤ R := Real.sqrt_nonneg _
  have hR_sq : R ^ 2 = W ^ 2 + k * m * v ^ 2 := Real.sq_sqrt (by positivity)
  have hkx : ∀ t, k * x t = W + (-W * Real.cos (ω * t) + (k * v / ω) * Real.sin (ω * t)) := by
    intro t
    rw [huniq t]
    simp only [xs]
    field_simp [hk.ne', hω_pos.ne']
    ring
  by_cases hR0 : R = 0
  · refine ⟨0, le_rfl, ?_⟩
    have hkmv : 0 ≤ k * m * v ^ 2 := by positivity
    have hW0 : W = 0 := by nlinarith [sq_nonneg W]
    rw [hkx 0, mul_zero, Real.cos_zero, Real.sin_zero]
    unfold Nmax
    change W + (-W * 1 + k * v / ω * 0) = W + R
    linarith
  · have hR_pos : 0 < R := lt_of_le_of_ne hR_nonneg (Ne.symm hR0)
    set a : ℝ := -W / R
    set b : ℝ := (k * v / ω) / R
    have hab : a ^ 2 + b ^ 2 = 1 := by
      have hkv : (k * v / ω) ^ 2 = k * m * v ^ 2 := by
        rw [div_pow, hω_sq]
        field_simp [hm.ne', hk.ne']
      simp only [a, b, div_pow, neg_sq, hkv]
      rw [← add_div, ← hR_sq, div_self (pow_ne_zero 2 hR_pos.ne')]
    have ha_ge : -1 ≤ a := by nlinarith [sq_nonneg b]
    have ha_le : a ≤ 1 := by nlinarith [sq_nonneg b]
    have hphi : ∃ φ : ℝ, 0 ≤ φ ∧ Real.cos φ = a ∧ Real.sin φ = b := by
      rcases le_or_gt 0 b with hb | hb
      · refine ⟨Real.arccos a, Real.arccos_nonneg a, Real.cos_arccos ha_ge ha_le, ?_⟩
        rw [Real.sin_arccos]
        have h1 : 1 - a ^ 2 = b ^ 2 := by linarith
        rw [h1, Real.sqrt_sq hb]
      · refine ⟨2 * Real.pi - Real.arccos a, ?_, ?_, ?_⟩
        · linarith [Real.arccos_le_pi a, Real.pi_pos]
        · rw [Real.cos_two_pi_sub, Real.cos_arccos ha_ge ha_le]
        · rw [Real.sin_two_pi_sub, Real.sin_arccos]
          have h1 : 1 - a ^ 2 = (-b) ^ 2 := by nlinarith
          rw [h1, Real.sqrt_sq (by linarith)]
          ring
    rcases hphi with ⟨φ, hφ0, hcosφ, hsinφ⟩
    refine ⟨φ / ω, div_nonneg hφ0 hω_pos.le, ?_⟩
    rw [hkx (φ / ω), mul_div_cancel₀ φ hω_pos.ne', hcosφ, hsinφ]
    unfold Nmax
    change W + (-W * a + k * v / ω * b) = W + R
    have hdot : -W * a + k * v / ω * b = R := by
      have hW_eq : -W = R * a := by simp only [a]; field_simp [hR_pos.ne']
      have hB_eq : k * v / ω = R * b := by simp only [b]; field_simp [hR_pos.ne']
      rw [hW_eq, hB_eq]
      nlinarith
    linarith

-- G7: Sifir hizda ani motor kesiminde en buyuk yakalama yuku agirligin iki katidir.
theorem sudden_cutoff {m g : ℝ} (hm : 0 < m) (hg : 0 < g) (k : ℝ) :
    Nmax m g k 0 0 = 2 * (m * g) := by
  unfold Nmax
  have hmg : 0 ≤ m * g := mul_nonneg hm.le hg.le
  simp only [sub_zero, one_mul, ne_eq, OfNat.ofNat_ne_zero, not_false_eq_true, zero_pow,
    mul_zero, add_zero, Real.sqrt_sq hmg]
  ring

private lemma catch_ode_eq {m g k v θ : ℝ} (hm : 0 < m) (hk : 0 < k) {x w : ℝ → ℝ}
    (dx : ∀ t, HasDerivAt x (w t) t)
    (dw : ∀ t, HasDerivAt w ((1 - θ) * g - k / m * x t) t)
    (x0 : x 0 = 0) (w0 : w 0 = v) (t : ℝ) :
    x t = (1 - θ) * m * g / k * (1 - Real.cos (Real.sqrt (k / m) * t)) +
      v / Real.sqrt (k / m) * Real.sin (Real.sqrt (k / m) * t) := by
  set W : ℝ := (1 - θ) * m * g
  set ω : ℝ := Real.sqrt (k / m)
  have hω_pos : 0 < ω := Real.sqrt_pos.mpr (div_pos hk hm)
  have hω_sq : ω ^ 2 = k / m := Real.sq_sqrt (div_pos hk hm).le
  set xs : ℝ → ℝ := fun u => W / k * (1 - Real.cos (ω * u)) + v / ω * Real.sin (ω * u)
  set ws : ℝ → ℝ := fun u => W * ω / k * Real.sin (ω * u) + v * Real.cos (ω * u)
  have dxs : ∀ u, HasDerivAt xs (ws u) u := by
    intro u
    have hlin : HasDerivAt (fun s => ω * s) ω u := by
      simpa using (hasDerivAt_id u).const_mul ω
    have hcos : HasDerivAt (fun s => Real.cos (ω * s)) (-Real.sin (ω * u) * ω) u :=
      (Real.hasDerivAt_cos (ω * u)).comp u hlin
    have hsin : HasDerivAt (fun s => Real.sin (ω * s)) (Real.cos (ω * u) * ω) u :=
      (Real.hasDerivAt_sin (ω * u)).comp u hlin
    have h1 := ((hasDerivAt_const u (1 : ℝ)).sub hcos).const_mul (W / k)
    have h2 := hsin.const_mul (v / ω)
    convert h1.add h2 using 1
    simp only [ws]
    field_simp [hk.ne', hω_pos.ne']
    ring
  have dws : ∀ u, HasDerivAt ws ((1 - θ) * g - k / m * xs u) u := by
    intro u
    have hlin : HasDerivAt (fun s => ω * s) ω u := by
      simpa using (hasDerivAt_id u).const_mul ω
    have hcos : HasDerivAt (fun s => Real.cos (ω * s)) (-Real.sin (ω * u) * ω) u :=
      (Real.hasDerivAt_cos (ω * u)).comp u hlin
    have hsin : HasDerivAt (fun s => Real.sin (ω * s)) (Real.cos (ω * u) * ω) u :=
      (Real.hasDerivAt_sin (ω * u)).comp u hlin
    have h1 := hsin.const_mul (W * ω / k)
    have h2 := hcos.const_mul v
    convert h1.add h2 using 1
    have hrew : W * ω / k * (Real.cos (ω * u) * ω) + v * (-Real.sin (ω * u) * ω) =
        W * ω ^ 2 / k * Real.cos (ω * u) - v * ω * Real.sin (ω * u) := by ring
    rw [hrew, hω_sq]
    have hterm : k / m * (v / ω * Real.sin (ω * u)) = v * ω * Real.sin (ω * u) := by
      rw [← hω_sq]
      field_simp [hω_pos.ne']
    simp only [xs, mul_add, hterm, W]
    field_simp [hm.ne', hk.ne']
    ring
  set F : ℝ → ℝ := fun u => m * (w u - ws u) ^ 2 / 2 + k * (x u - xs u) ^ 2 / 2
  have hdF : ∀ u, HasDerivAt F 0 u := by
    intro u
    have hdu : HasDerivAt (fun s => x s - xs s) (w u - ws u) u := (dx u).sub (dxs u)
    have hdp : HasDerivAt (fun s => w s - ws s) (-(k / m) * (x u - xs u)) u := by
      convert (dw u).sub (dws u) using 1
      ring
    have h1 : HasDerivAt (fun s => m * (w s - ws s) ^ 2 / 2)
        (m * (2 * (w u - ws u) * (-(k / m) * (x u - xs u))) / 2) u := by
      convert ((hdp.pow 2).const_mul m).div_const 2 using 1
      ring
    have h2 : HasDerivAt (fun s => k * (x s - xs s) ^ 2 / 2)
        (k * (2 * (x u - xs u) * (w u - ws u)) / 2) u := by
      convert ((hdu.pow 2).const_mul k).div_const 2 using 1
      ring
    convert h1.add h2 using 1
    field_simp [hm.ne']
    ring
  have hconst : F t = F 0 := by
    have hftc := intervalIntegral.integral_eq_sub_of_hasDerivAt (a := 0) (b := t)
      (fun u _ => hdF u) intervalIntegrable_const
    simp only [intervalIntegral.integral_zero] at hftc
    linarith
  have hF0 : F 0 = 0 := by simp [F, xs, ws, x0, w0]
  rw [hF0] at hconst
  dsimp only [F] at hconst
  have h1 : 0 ≤ m * (w t - ws t) ^ 2 / 2 := by positivity
  have h2 : 0 ≤ k * (x t - xs t) ^ 2 / 2 := by positivity
  have hsq0 : (x t - xs t) ^ 2 = 0 := by nlinarith
  have hdiff0 : x t - xs t = 0 := sq_eq_zero_iff.mp hsq0
  linarith

-- K4: En buyuk yakalama yukune ilk cokmede ve temas hic kesilmeden ulasilir.
theorem load_attained_first {m g k v θ : ℝ} (hm : 0 < m) (hk : 0 < k) {x w : ℝ → ℝ}
    (dx : ∀ t, HasDerivAt x (w t) t)
    (dw : ∀ t, HasDerivAt w ((1 - θ) * g - k / m * x t) t)
    (x0 : x 0 = 0) (w0 : w 0 = v)
    (hv : 0 ≤ v) (hg : 0 ≤ g) (hθ : θ ≤ 1) :
    ∃ t, 0 ≤ t ∧ k * x t = Nmax m g k v θ ∧ ∀ u ∈ Set.Icc 0 t, 0 ≤ x u := by
  set W : ℝ := (1 - θ) * m * g
  set ω : ℝ := Real.sqrt (k / m)
  have hW_nonneg : 0 ≤ W := mul_nonneg (mul_nonneg (by linarith) hm.le) hg
  have hω_pos : 0 < ω := Real.sqrt_pos.mpr (div_pos hk hm)
  have hω_sq : ω ^ 2 = k / m := Real.sq_sqrt (div_pos hk hm).le
  have huniq : ∀ t, x t = W / k * (1 - Real.cos (ω * t)) + v / ω * Real.sin (ω * t) :=
    fun t => catch_ode_eq hm hk dx dw x0 w0 t
  set R : ℝ := Real.sqrt (W ^ 2 + k * m * v ^ 2)
  have hR_nonneg : 0 ≤ R := Real.sqrt_nonneg _
  have hR_sq : R ^ 2 = W ^ 2 + k * m * v ^ 2 := Real.sq_sqrt (by positivity)
  have hkx : ∀ t, k * x t = W + (-W * Real.cos (ω * t) + (k * v / ω) * Real.sin (ω * t)) := by
    intro t
    rw [huniq t]
    field_simp [hk.ne', hω_pos.ne']
    ring
  by_cases hR0 : R = 0
  · refine ⟨0, le_rfl, ?_, ?_⟩
    · have hkmv : 0 ≤ k * m * v ^ 2 := by positivity
      have hW0 : W = 0 := by nlinarith [sq_nonneg W]
      rw [hkx 0, mul_zero, Real.cos_zero, Real.sin_zero]
      unfold Nmax
      change W + (-W * 1 + k * v / ω * 0) = W + R
      linarith
    · intro u hu
      have hu0 : u = 0 := le_antisymm hu.2 hu.1
      rw [hu0, x0]
  · have hR_pos : 0 < R := lt_of_le_of_ne hR_nonneg (Ne.symm hR0)
    set a : ℝ := -W / R
    set b : ℝ := (k * v / ω) / R
    have hb_nonneg : 0 ≤ b := div_nonneg (div_nonneg (mul_nonneg hk.le hv) hω_pos.le) hR_pos.le
    have hab : a ^ 2 + b ^ 2 = 1 := by
      have hkv : (k * v / ω) ^ 2 = k * m * v ^ 2 := by
        rw [div_pow, hω_sq]
        field_simp [hm.ne', hk.ne']
      simp only [a, b, div_pow, neg_sq, hkv]
      rw [← add_div, ← hR_sq, div_self (pow_ne_zero 2 hR_pos.ne')]
    have ha_ge : -1 ≤ a := by nlinarith [sq_nonneg b]
    have ha_le : a ≤ 1 := by nlinarith [sq_nonneg b]
    set φ : ℝ := Real.arccos a
    have hφ0 : 0 ≤ φ := Real.arccos_nonneg a
    have hφpi : φ ≤ Real.pi := Real.arccos_le_pi a
    have hcosφ : Real.cos φ = a := Real.cos_arccos ha_ge ha_le
    have hsinφ : Real.sin φ = b := by
      rw [Real.sin_arccos]
      have h1 : 1 - a ^ 2 = b ^ 2 := by linarith
      rw [h1, Real.sqrt_sq hb_nonneg]
    refine ⟨φ / ω, div_nonneg hφ0 hω_pos.le, ?_, ?_⟩
    · rw [hkx (φ / ω), mul_div_cancel₀ φ hω_pos.ne', hcosφ, hsinφ]
      unfold Nmax
      change W + (-W * a + k * v / ω * b) = W + R
      have hW_eq : -W = R * a := by simp only [a]; field_simp [hR_pos.ne']
      have hB_eq : k * v / ω = R * b := by simp only [b]; field_simp [hR_pos.ne']
      rw [hW_eq, hB_eq]
      nlinarith
    · intro u hu
      rw [huniq u]
      have hωu0 : 0 ≤ ω * u := mul_nonneg hω_pos.le hu.1
      have hωupi : ω * u ≤ Real.pi := by
        have h1 : ω * u ≤ ω * (φ / ω) := mul_le_mul_of_nonneg_left hu.2 hω_pos.le
        rw [mul_div_cancel₀ φ hω_pos.ne'] at h1
        exact h1.trans hφpi
      have h1 : 0 ≤ W / k * (1 - Real.cos (ω * u)) :=
        mul_nonneg (div_nonneg hW_nonneg hk.le) (sub_nonneg.mpr (Real.cos_le_one (ω * u)))
      have h2 : 0 ≤ v / ω * Real.sin (ω * u) :=
        mul_nonneg (div_nonneg hv hω_pos.le) (Real.sin_nonneg_of_nonneg_of_le_pi hωu0 hωupi)
      linarith

-- =====================================================================
-- G8: Teorem 5 - Donuste ters yatma gerekliligi
-- =====================================================================

-- K6: Yatay hizi sifirlayip dik inmek icin egim acisi bir sure negatif olmalidir.
theorem overshoot_needed {S : Set ℝ} {K v0 tf a b : ℝ} {p w u q d : ℝ → ℝ}
    (hS : S.Countable) (htf : 0 < tf) (hK : 0 < K) (hv0 : 0 ≤ v0)
    (cp : ContinuousOn p (Set.Icc 0 tf)) (cw : ContinuousOn w (Set.Icc 0 tf))
    (cu : ContinuousOn u (Set.Icc 0 tf))
    (iq : IntervalIntegrable (fun t => q t * Real.cos (d t))
      MeasureTheory.volume 0 tf)
    (dp : ∀ t ∈ Set.Ioo 0 tf \ S, HasDerivAt p (w t) t)
    (du : ∀ t ∈ Set.Ioo 0 tf \ S, HasDerivAt u (q t * Real.sin (p t + d t)) t)
    (dw : ∀ t ∈ Set.Ioo 0 tf \ S, HasDerivAt w (-(q t * Real.sin (d t)) / K) t)
    (w0 : w 0 = 0) (wf : w tf = 0) (u0 : u 0 = v0) (uf : u tf = 0)
    (hw : ∀ t ∈ Set.Ioo 0 tf \ S, K * w t ^ 2 ≤ q t * Real.cos (d t))
    (hab : a < b) (hsub : Set.Ioo a b ⊆ Set.Ioo 0 tf)
    (hstr : ∀ t ∈ Set.Ioo a b \ S,
      Real.sin (p t) ≠ 0 ∧ K * w t ^ 2 < q t * Real.cos (d t))
    (hpi : ∀ t ∈ Set.Icc 0 tf, p t ≤ Real.pi) :
    ∃ t ∈ Set.Icc 0 tf, p t < 0 := by
  by_contra hnot
  have hp0 : ∀ t ∈ Set.Icc 0 tf, 0 ≤ p t := fun t ht => not_lt.mp fun hlt => hnot ⟨t, ht, hlt⟩
  set r : ℝ → ℝ := fun t => u t + K * w t * Real.cos (p t)
  set r' : ℝ → ℝ := fun t => (q t * Real.cos (d t) - K * w t ^ 2) * Real.sin (p t)
  have hcr : ContinuousOn r (Set.Icc 0 tf) :=
    cu.add ((continuousOn_const.mul cw).mul (Real.continuous_cos.comp_continuousOn cp))
  have hdr : ∀ t ∈ Set.Ioo 0 tf \ S, HasDerivAt r (r' t) t := by
    intro t ht
    have hcos : HasDerivAt (fun s => Real.cos (p s)) (-Real.sin (p t) * w t) t :=
      (Real.hasDerivAt_cos (p t)).comp t (dp t ht)
    have hKw : HasDerivAt (fun s => K * w s) (K * (-(q t * Real.sin (d t)) / K)) t :=
      (dw t ht).const_mul K
    have hprod := hKw.mul hcos
    convert (du t ht).add hprod using 1
    dsimp only [r']
    rw [Real.sin_add]
    field_simp [hK.ne']
    ring
  have hir' : IntervalIntegrable r' MeasureTheory.volume 0 tf := by
    have hKw2 : IntervalIntegrable (fun t => K * w t ^ 2) MeasureTheory.volume 0 tf :=
      (continuousOn_const.mul (cw.pow 2)).intervalIntegrable_of_Icc htf.le
    have hsin : ContinuousOn (fun t => Real.sin (p t)) (Set.uIcc 0 tf) := by
      rw [Set.uIcc_of_le htf.le]
      exact Real.continuous_sin.comp_continuousOn cp
    exact (iq.sub hKw2).mul_continuousOn hsin
  have hftc := MeasureTheory.integral_eq_of_hasDerivAt_off_countable_of_le r r'
    htf.le hS hcr hdr hir'
  have hint_le : ∫ t in (0 : ℝ)..tf, r' t ≤ 0 := by
    have hr0 : r 0 = v0 := by simp [r, u0, w0]
    have hrf : r tf = 0 := by simp [r, uf, wf]
    linarith
  have hnonneg_ae : (0 : ℝ → ℝ) ≤ᵐ[MeasureTheory.volume.restrict (Set.uIoc 0 tf)] r' := by
    rw [Set.uIoc_of_le htf.le]
    have hae : ∀ᵐ t ∂(MeasureTheory.volume.restrict (Set.Ioc 0 tf)), t ∈ Set.Ioo 0 tf \ S := by
      rw [← MeasureTheory.Measure.restrict_congr_set MeasureTheory.Ioo_ae_eq_Ioc]
      exact (MeasureTheory.ae_restrict_mem measurableSet_Ioo).and
        (MeasureTheory.ae_restrict_of_ae (hS.ae_notMem MeasureTheory.volume))
    refine hae.mono fun t ht => ?_
    have ht_icc : t ∈ Set.Icc 0 tf := Set.Ioo_subset_Icc_self ht.1
    have hsin_nn : 0 ≤ Real.sin (p t) :=
      Real.sin_nonneg_of_nonneg_of_le_pi (hp0 t ht_icc) (hpi t ht_icc)
    have hdiff_nn : 0 ≤ q t * Real.cos (d t) - K * w t ^ 2 := sub_nonneg.mpr (hw t ht)
    exact mul_nonneg hdiff_nn hsin_nn
  have hsupp_sub : Set.Ioo a b \ S ⊆ Function.support r' ∩ Set.Ioc 0 tf := by
    intro t ht
    have ht_ioo : t ∈ Set.Ioo 0 tf := hsub ht.1
    have ht_icc : t ∈ Set.Icc 0 tf := Set.Ioo_subset_Icc_self ht_ioo
    have hsin_nn : 0 ≤ Real.sin (p t) :=
      Real.sin_nonneg_of_nonneg_of_le_pi (hp0 t ht_icc) (hpi t ht_icc)
    have hst := hstr t ht
    have hsin_pos : 0 < Real.sin (p t) := lt_of_le_of_ne hsin_nn (Ne.symm hst.1)
    have hdiff_pos : 0 < q t * Real.cos (d t) - K * w t ^ 2 := sub_pos.mpr hst.2
    have hr'_pos : 0 < r' t := mul_pos hdiff_pos hsin_pos
    exact ⟨Function.mem_support.mpr hr'_pos.ne', Set.Ioo_subset_Ioc_self ht_ioo⟩
  have hmeas_pos : 0 < MeasureTheory.volume (Function.support r' ∩ Set.Ioc 0 tf) := by
    have hnull : MeasureTheory.volume (Set.Ioo a b ∩ S) = 0 :=
      MeasureTheory.measure_mono_null Set.inter_subset_right (hS.measure_zero MeasureTheory.volume)
    have hvol_eq : MeasureTheory.volume (Set.Ioo a b \ S) = MeasureTheory.volume (Set.Ioo a b) :=
      MeasureTheory.measure_sdiff_null' hnull
    have hvol_pos : 0 < MeasureTheory.volume (Set.Ioo a b \ S) := by
      rw [hvol_eq, Real.volume_Ioo]
      exact ENNReal.ofReal_pos.mpr (sub_pos.mpr hab)
    exact lt_of_lt_of_le hvol_pos (MeasureTheory.measure_mono hsupp_sub)
  have hint_pos : 0 < ∫ t in (0 : ℝ)..tf, r' t :=
    (intervalIntegral.integral_pos_iff_support_of_nonneg_ae' hnonneg_ae hir').mpr ⟨htf, hmeas_pos⟩
  linarith

#print axioms work_const_mass
#print axioms work_var_mass
#print axioms work_bounds
#print axioms fuel_eq
#print axioms fuel_mono
#print axioms opt_exists
#print axioms min_time
#print axioms min_time_unique
#print axioms height_needed
#print axioms min_time_thrust_unique
#print axioms min_time_mass
#print axioms height_needed_mass
#print axioms delay_speed
#print axioms deficit_speed
#print axioms margin_iff
#print axioms delay_range
#print axioms delay_impact
#print axioms margin_height
#print axioms load_bound
#print axioms load_attained
#print axioms sudden_cutoff
#print axioms load_attained_first
#print axioms overshoot_needed
