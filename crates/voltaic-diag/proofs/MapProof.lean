/-
  `parse_map (render_map m) = Ok m`, for every well-formed `m`.
  Industrial/voltaic#67. The model is MapModel.lean.
  Industrial/voltaic#73: format version 2 escapes the source path, so the path
  needs no condition beyond being non-empty.
-/
import MapModel

namespace Voltaic.Diag.Map

/-! ## The statement -/

/-- What `parse_map` requires of one record that `render_map` does not. -/
def SlotOk : Option Origin → Prop
  | none => True
  | some o =>
    1 ≤ o.src_line ∧ o.src_line ≤ usizeMax ∧
    1 ≤ o.src_col ∧ o.src_col ≤ usizeMax ∧
    1 ≤ o.gen_col ∧ o.gen_col ≤ usizeMax

/-- The maps `parse_map` reads back. Each field is a case where `render_map`
    can write something `parse_map` will not accept or will not return. -/
structure WellFormed (m : SourceMap) : Prop where
  path_nonempty : m.source_path ≠ []
  count_fits : m.origins.length ≤ usizeMax
  slots_ok : ∀ slot ∈ m.origins, SlotOk slot

/-- A map does not store spans, so they read back as `(0, 0)`. -/
def forgetSpan (o : Origin) : Origin := { o with span := (0, 0) }

def forgetSpans (m : SourceMap) : SourceMap :=
  ⟨m.source_path, m.origins.map (Option.map forgetSpan)⟩

/-! ## Decimal numbers -/

def plain (c : Char) : Bool :=
  c != ' ' && c != '\n' && c != '\r' && c != '+' && c != '-'

theorem digitValue_digitChar (d : Nat) (h : d < 10) : digitValue (digitChar d) = some d := by
  have all : ∀ d : Fin 10, digitValue (digitChar d.val) = some d.val := by decide
  exact all ⟨d, h⟩

theorem plain_digitChar (d : Nat) (h : d < 10) : plain (digitChar d) = true := by
  have all : ∀ d : Fin 10, plain (digitChar d.val) = true := by decide
  exact all ⟨d, h⟩

theorem showAux_digits : ∀ (fuel n : Nat) (c : Char),
    c ∈ showAux fuel n → ∃ d, d < 10 ∧ c = digitChar d := by
  intro fuel
  induction fuel with
  | zero =>
    intro n c hc
    simp [showAux] at hc
    exact ⟨n % 10, Nat.mod_lt _ (by decide), hc⟩
  | succ fuel ih =>
    intro n c hc
    unfold showAux at hc
    by_cases h : n < 10
    · simp [h] at hc
      exact ⟨n, h, hc⟩
    · simp [h] at hc
      cases hc with
      | inl hin => exact ih _ _ hin
      | inr heq => exact ⟨n % 10, Nat.mod_lt _ (by decide), heq⟩

theorem showAux_ne_nil (fuel n : Nat) : showAux fuel n ≠ [] := by
  cases fuel with
  | zero => simp [showAux]
  | succ fuel =>
    unfold showAux
    by_cases h : n < 10 <;> simp [h]

theorem showNat_ne_nil (n : Nat) : showNat n ≠ [] := showAux_ne_nil n n

theorem showNat_plain (n : Nat) (c : Char) (h : c ∈ showNat n) : plain c = true := by
  obtain ⟨d, hd, rfl⟩ := showAux_digits n n c h
  exact plain_digitChar d hd

theorem parseStep_digit (a d : Nat) (h : d < 10) :
    parseStep (some a) (digitChar d) = some (a * 10 + d) := by
  simp [parseStep, digitValue_digitChar d h]

theorem showAux_parse : ∀ (fuel n : Nat), n ≤ fuel →
    (showAux fuel n).foldl parseStep (some 0) = some n := by
  intro fuel
  induction fuel with
  | zero =>
    intro n hn
    have : n = 0 := by omega
    subst this
    simp [showAux, parseStep_digit 0 0 (by decide)]
  | succ fuel ih =>
    intro n hn
    unfold showAux
    by_cases h : n < 10
    · simp [h, parseStep_digit 0 n h]
    · have hdiv : n / 10 ≤ fuel := by omega
      have hmod : n % 10 < 10 := Nat.mod_lt _ (by decide)
      simp [h, List.foldl_append, ih (n / 10) hdiv, parseStep_digit (n / 10) (n % 10) hmod]
      omega

theorem stripPlus_showNat (n : Nat) : stripPlus (showNat n) = showNat n := by
  unfold stripPlus
  cases hs : showNat n with
  | nil => simp
  | cons c cs =>
    have hp : plain c = true := showNat_plain n c (by simp [hs])
    have hc : c ≠ '+' := by
      intro e
      subst e
      revert hp
      decide
    simp [hc]

/-- A printed number parses back, when it fits the type it is parsed at. -/
theorem parseBounded_showNat (max n : Nat) (h : n ≤ max) :
    parseBounded max (showNat n) = some n := by
  unfold parseBounded
  rw [stripPlus_showNat]
  have hd : parseDigits (showNat n) = some n := by
    unfold parseDigits
    simp [showNat_ne_nil n]
    exact showAux_parse n n (Nat.le_refl n)
  simp [hd, h]

/-! ## Splitting and joining -/

theorem splitOn_ne_nil (sep : Char) (s : Str) : splitOn sep s ≠ [] := by
  cases s with
  | nil => simp [splitOn]
  | cons c cs =>
    unfold splitOn
    by_cases h : c = sep
    · simp [h]
    · simp only [h, ite_false]
      split <;> simp

theorem splitOn_noSep (sep : Char) (a : Str) (h : ∀ c ∈ a, c ≠ sep) : splitOn sep a = [a] := by
  induction a with
  | nil => rfl
  | cons c cs ih =>
    have hc : c ≠ sep := h c (by simp)
    have hcs : ∀ x ∈ cs, x ≠ sep := fun x hx => h x (by simp [hx])
    simp [splitOn, hc, ih hcs]

theorem splitOn_append (sep : Char) (a b : Str) (h : ∀ c ∈ a, c ≠ sep) :
    splitOn sep (a ++ sep :: b) = a :: splitOn sep b := by
  induction a with
  | nil => simp [splitOn]
  | cons c cs ih =>
    have hc : c ≠ sep := h c (by simp)
    have hcs : ∀ x ∈ cs, x ≠ sep := fun x hx => h x (by simp [hx])
    simp [splitOn, hc, ih hcs]

/-- `split(sep)` then `join(sep)` is the identity on every string. -/
theorem joinWith_splitOn (sep : Char) (s : Str) : joinWith sep (splitOn sep s) = s := by
  induction s with
  | nil => rfl
  | cons c cs ih =>
    unfold splitOn
    by_cases h : c = sep
    · simp only [h, ite_true]
      cases hs : splitOn sep cs with
      | nil => exact absurd hs (splitOn_ne_nil sep cs)
      | cons first rest =>
        rw [hs] at ih
        simp [joinWith, ih]
    · simp only [h, ite_false]
      cases hs : splitOn sep cs with
      | nil => exact absurd hs (splitOn_ne_nil sep cs)
      | cons first rest =>
        rw [hs] at ih
        cases rest with
        | nil =>
          simp [joinWith] at ih ⊢
          exact ih
        | cons second more =>
          simp [joinWith] at ih ⊢
          exact ih

theorem getLast?_append_ne_nil {α : Type} (a b : List α) (h : b ≠ []) :
    (a ++ b).getLast? = b.getLast? := by
  induction a with
  | nil => rfl
  | cons x xs ih =>
    cases hx : xs ++ b with
    | nil =>
      have : b = [] := by
        cases xs <;> simp_all
      exact absurd this h
    | cons y ys =>
      simp only [List.cons_append, hx, List.getLast?_cons_cons]
      rw [← hx, ih]

theorem getLast?_cons_snoc {α : Type} (x : α) (l : List α) (a : α) :
    (x :: (l ++ [a])).getLast? = some a := by
  rw [← List.cons_append, getLast?_append_ne_nil _ _ (by simp)]
  rfl

theorem dropLast_cons_snoc {α : Type} (x : α) (l : List α) (a : α) :
    (x :: (l ++ [a])).dropLast = x :: l := by
  induction l generalizing x with
  | nil => rfl
  | cons y ys ih =>
    show x :: (y :: (ys ++ [a])).dropLast = x :: y :: ys
    rw [ih]

theorem stripCr_of_last (s : Str) (h : s.getLast? ≠ some '\r') : stripCr s = s := by
  simp [stripCr, h]

theorem getLast?_mem {α : Type} (l : List α) (a : α) (h : l.getLast? = some a) : a ∈ l := by
  induction l with
  | nil => simp at h
  | cons x xs ih =>
    cases xs with
    | nil =>
      simp at h
      simp [h]
    | cons y ys =>
      simp only [List.getLast?_cons_cons] at h
      exact List.mem_cons_of_mem _ (ih h)

/-! ## Escaping the path -/

theorem escape_cons (c : Char) (cs : Str) : escape (c :: cs) = escapeChar c ++ escape cs := by
  first
  | rfl
  | simp [escape]

/-- An escaped path holds no line break and no carriage return. -/
theorem escapeChar_safe (c x : Char) (hx : x ∈ escapeChar c) : x ≠ '\n' ∧ x ≠ '\r' := by
  unfold escapeChar at hx
  by_cases h1 : c = '\\'
  · rw [if_pos h1] at hx
    revert hx
    revert x
    decide
  · rw [if_neg h1] at hx
    by_cases h2 : c = '\n'
    · rw [if_pos h2] at hx
      revert hx
      revert x
      decide
    · rw [if_neg h2] at hx
      by_cases h3 : c = '\r'
      · rw [if_pos h3] at hx
        revert hx
        revert x
        decide
      · rw [if_neg h3, List.mem_singleton] at hx
        subst hx
        exact ⟨h2, h3⟩

theorem escape_safe (s : Str) : ∀ x ∈ escape s, x ≠ '\n' ∧ x ≠ '\r' := by
  induction s with
  | nil =>
    intro x hx
    simp [escape] at hx
  | cons c cs ih =>
    intro x hx
    rw [escape_cons, List.mem_append] at hx
    rcases hx with hx | hx
    · exact escapeChar_safe c x hx
    · exact ih x hx

theorem escapeChar_ne_nil (c : Char) : escapeChar c ≠ [] := by
  unfold escapeChar
  by_cases h1 : c = '\\'
  · rw [if_pos h1]
    simp
  · rw [if_neg h1]
    by_cases h2 : c = '\n'
    · rw [if_pos h2]
      simp
    · rw [if_neg h2]
      by_cases h3 : c = '\r'
      · rw [if_pos h3]
        simp
      · rw [if_neg h3]
        simp

theorem escape_ne_nil (s : Str) (h : s ≠ []) : escape s ≠ [] := by
  cases s with
  | nil => exact absurd rfl h
  | cons c cs =>
    rw [escape_cons]
    cases hc : escapeChar c with
    | nil => exact absurd hc (escapeChar_ne_nil c)
    | cons y ys => simp

theorem unescapeAux_backslash (e : Char) (more : Str) :
    unescapeAux false ('\\' :: e :: more)
      = (unescapeCode e).bind fun d => (unescapeAux false more).map (d :: ·) := by
  first
  | rfl
  | simp [unescapeAux]

theorem unescapeAux_plain (c : Char) (rest : Str) (h : c ≠ '\\') :
    unescapeAux false (c :: rest) = (unescapeAux false rest).map (c :: ·) := by
  simp [unescapeAux, h]

/-- `unescape_path` undoes `escape_path`, for every string. -/
theorem unescape_escape (s : Str) : unescape (escape s) = some s := by
  unfold unescape
  induction s with
  | nil => rfl
  | cons c cs ih =>
    rw [escape_cons]
    by_cases h1 : c = '\\'
    · subst h1
      have hc : escapeChar '\\' = ['\\', '\\'] := by decide
      have hd : unescapeCode '\\' = some '\\' := by decide
      rw [hc]
      show unescapeAux false ('\\' :: '\\' :: escape cs) = some ('\\' :: cs)
      rw [unescapeAux_backslash, ih, hd]
      all_goals rfl
    · by_cases h2 : c = '\n'
      · subst h2
        have hc : escapeChar '\n' = ['\\', 'n'] := by decide
        have hd : unescapeCode 'n' = some '\n' := by decide
        rw [hc]
        show unescapeAux false ('\\' :: 'n' :: escape cs) = some ('\n' :: cs)
        rw [unescapeAux_backslash, ih, hd]
        all_goals rfl
      · by_cases h3 : c = '\r'
        · subst h3
          have hc : escapeChar '\r' = ['\\', 'r'] := by decide
          have hd : unescapeCode 'r' = some '\r' := by decide
          rw [hc]
          show unescapeAux false ('\\' :: 'r' :: escape cs) = some ('\r' :: cs)
          rw [unescapeAux_backslash, ih, hd]
          all_goals rfl
        · have hc : escapeChar c = [c] := by
            unfold escapeChar
            rw [if_neg h1, if_neg h2, if_neg h3]
          rw [hc]
          show unescapeAux false (c :: escape cs) = some (c :: cs)
          rw [unescapeAux_plain c _ h1, ih]
          all_goals rfl

/-! ## The records -/

def rowBodies : Nat → List (Option Origin) → List Str
  | _, [] => []
  | n, slot :: rest => rowBody n slot :: rowBodies (n + 1) rest

theorem rowBody_plain_or_sep (n : Nat) (slot : Option Origin) (c : Char)
    (h : c ∈ rowBody n slot) : plain c = true ∨ c = ' ' ∨ c = '-' := by
  cases slot with
  | none =>
    simp [rowBody] at h
    rcases h with h | h | h
    · exact Or.inl (showNat_plain n c h)
    · exact Or.inr (Or.inl h)
    · exact Or.inr (Or.inr h)
  | some o =>
    simp [rowBody] at h
    rcases h with h | h | h | h | h | h | h
    · exact Or.inl (showNat_plain _ c h)
    · exact Or.inr (Or.inl h)
    · exact Or.inl (showNat_plain _ c h)
    · exact Or.inr (Or.inl h)
    · exact Or.inl (showNat_plain _ c h)
    · exact Or.inr (Or.inl h)
    · exact Or.inl (showNat_plain _ c h)

theorem rowBody_no_newline (n : Nat) (slot : Option Origin) :
    ∀ c ∈ rowBody n slot, c ≠ '\n' := by
  intro c hc e
  subst e
  rcases rowBody_plain_or_sep n slot _ hc with h | h | h <;> revert h <;> decide

theorem rowBody_no_cr (n : Nat) (slot : Option Origin) :
    ∀ c ∈ rowBody n slot, c ≠ '\r' := by
  intro c hc e
  subst e
  rcases rowBody_plain_or_sep n slot _ hc with h | h | h <;> revert h <;> decide

theorem rowBody_ne_nil (n : Nat) (slot : Option Origin) : rowBody n slot ≠ [] := by
  cases slot <;> simp [rowBody, showNat_ne_nil]

theorem showNat_no_space (n : Nat) : ∀ c ∈ showNat n, c ≠ ' ' := by
  intro c hc e
  subst e
  have := showNat_plain n _ hc
  revert this
  decide

theorem splitOn_renderRows : ∀ (slots : List (Option Origin)) (n : Nat),
    splitOn '\n' (renderRows n slots) = rowBodies n slots ++ [[]] := by
  intro slots
  induction slots with
  | nil => intro n; rfl
  | cons slot rest ih =>
    intro n
    simp only [renderRows, rowBodies]
    rw [splitOn_append _ _ _ (rowBody_no_newline n slot), ih]
    rfl

/-- One rendered record parses back to the record, without its span. -/
theorem parseRecord_rowBody (n : Nat) (slot : Option Origin) (hn : n ≤ usizeMax)
    (hs : SlotOk slot) : parseRecord n (rowBody n slot) = .ok (slot.map forgetSpan) := by
  cases slot with
  | none =>
    have hf : splitOn ' ' (rowBody n none) = [showNat n, ['-']] := by
      simp only [rowBody]
      rw [splitOn_append _ _ _ (showNat_no_space n)]
      rfl
    simp [parseRecord, hf, parseBounded_showNat usizeMax n hn]
  | some o =>
    obtain ⟨hl1, hl2, hc1, hc2, hg1, hg2⟩ := hs
    have hf : splitOn ' ' (rowBody n (some o)) =
        [showNat n, showNat o.src_line, showNat o.src_col, showNat o.gen_col] := by
      simp only [rowBody]
      rw [splitOn_append _ _ _ (showNat_no_space n),
        splitOn_append _ _ _ (showNat_no_space o.src_line),
        splitOn_append _ _ _ (showNat_no_space o.src_col),
        splitOn_noSep _ _ (showNat_no_space o.gen_col)]
    have z1 : o.src_line ≠ 0 := by omega
    have z2 : o.src_col ≠ 0 := by omega
    have z3 : o.gen_col ≠ 0 := by omega
    simp [parseRecord, hf, parseBounded_showNat usizeMax n hn,
      parseBounded_showNat usizeMax o.src_line hl2,
      parseBounded_showNat usizeMax o.src_col hc2,
      parseBounded_showNat usizeMax o.gen_col hg2, z1, z2, z3, forgetSpan]

/-- The whole loop: every rendered record parses back, in order. -/
theorem parseRecords_rowBodies : ∀ (slots : List (Option Origin)) (i : Nat)
    (acc : List (Option Origin)),
    i + slots.length ≤ usizeMax → (∀ slot ∈ slots, SlotOk slot) →
    parseRecords i (rowBodies (i + 1) slots) acc
      = .ok (acc ++ slots.map (Option.map forgetSpan)) := by
  intro slots
  induction slots with
  | nil => intro i acc _ _; simp [rowBodies, parseRecords]
  | cons slot rest ih =>
    intro i acc hfit hok
    have hn : i + 1 ≤ usizeMax := by simp at hfit; omega
    have hslot : SlotOk slot := hok slot (by simp)
    have hrest : ∀ s ∈ rest, SlotOk s := fun s hs => hok s (by simp [hs])
    have hfit' : (i + 1) + rest.length ≤ usizeMax := by simp at hfit; omega
    simp only [rowBodies, parseRecords, rowBody_ne_nil, ite_false,
      parseRecord_rowBody (i + 1) slot hn hslot]
    rw [ih (i + 1) (acc ++ [slot.map forgetSpan]) hfit' hrest]
    simp

/-! ## The header and the lines -/

theorem magic_no_space : ∀ c ∈ magic, c ≠ ' ' := by decide

theorem magic_no_newline : ∀ c ∈ magic, c ≠ '\n' := by decide

theorem splitOn_headerLine (m : SourceMap) :
    splitOn ' ' (headerLine m) = magic :: showNat VERSION :: splitOn ' ' (escape m.source_path) := by
  simp only [headerLine]
  rw [splitOn_append _ _ _ magic_no_space, splitOn_append _ _ _ (showNat_no_space VERSION)]

theorem headerLine_no_newline (m : SourceMap) :
    ∀ c ∈ headerLine m, c ≠ '\n' := by
  intro c hc
  simp [headerLine] at hc
  rcases hc with hc | hc | hc | hc | hc
  · exact magic_no_newline c hc
  · subst hc; decide
  · intro e
    subst e
    have := showNat_plain VERSION _ hc
    revert this
    decide
  · subst hc; decide
  · exact (escape_safe m.source_path c hc).1

theorem linesOf_render (m : SourceMap) (h : WellFormed m) :
    linesOf (render_map m) = headerLine m :: rowBodies 1 m.origins := by
  have hsplit : splitOn '\n' (render_map m)
      = (headerLine m :: rowBodies 1 m.origins) ++ [[]] := by
    simp only [render_map]
    rw [splitOn_append _ _ _ (headerLine_no_newline m), splitOn_renderRows]
    rfl
  have hhead : stripCr (headerLine m) = headerLine m := by
    apply stripCr_of_last
    have : headerLine m = (magic ++ ' ' :: (showNat VERSION ++ [' '])) ++ escape m.source_path := by
      simp [headerLine]
    rw [this, getLast?_append_ne_nil _ _ (escape_ne_nil _ h.path_nonempty)]
    intro e
    exact (escape_safe m.source_path '\r' (getLast?_mem _ _ e)).2 rfl
  have hrows : ∀ (slots : List (Option Origin)) (n : Nat),
      (rowBodies n slots).map stripCr = rowBodies n slots := by
    intro slots
    induction slots with
    | nil => intro n; rfl
    | cons slot rest ih =>
      intro n
      simp only [rowBodies, List.map_cons, ih]
      rw [stripCr_of_last]
      intro e
      exact rowBody_no_cr n slot _ (getLast?_mem _ _ e) rfl
  simp only [linesOf, hsplit, List.cons_append, getLast?_cons_snoc, dropLast_cons_snoc,
    ite_true, List.map_cons, hhead, hrows]

/-! ## The theorem -/

/-- A well-formed source map survives being written and read back. -/
theorem round_trip (m : SourceMap) (h : WellFormed m) :
    parse_map (render_map m) = .ok (forgetSpans m) := by
  have hrecords := parseRecords_rowBodies m.origins 0 []
    (by simpa using h.count_fits) h.slots_ok
  have hversion : parseBounded u32Max (showNat VERSION) = some VERSION :=
    parseBounded_showNat u32Max VERSION (by decide)
  have hv1 : VERSION ≠ 1 := by decide
  have hpath : readPath VERSION (escape m.source_path) = some m.source_path := by
    unfold readPath
    rw [if_neg hv1]
    exact unescape_escape m.source_path
  unfold parse_map
  rw [linesOf_render m h]
  simp only [splitOn_headerLine]
  simp [hversion, hrecords, joinWith_splitOn, escape_ne_nil _ h.path_nonempty, hpath,
    forgetSpans]

end Voltaic.Diag.Map
