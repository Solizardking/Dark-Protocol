import Lean

namespace DarkAmountEncoding

/-- Mathematical model, not extracted or translated Rust. Each Nat is a byte value. -/
def bigEndian : Nat → Nat → List Nat
  | 0, _ => []
  | n+1, amount => bigEndian n (amount / 256) ++ [amount % 256]

def decode (bytes : List Nat) : Nat :=
  bytes.foldl (fun acc byte => acc * 256 + byte) 0

def encode (amount : UInt64) : List Nat :=
  List.replicate 24 0 ++ bigEndian 8 amount.toNat

def bn254ScalarModulus : Nat :=
  21888242871839275222246405745257275088548364400416034343698204186575808495617

theorem bigEndian_length (n a : Nat) : (bigEndian n a).length = n := by
  induction n generalizing a with
  | zero => rfl
  | succ n ih => simp [bigEndian, ih]

theorem bigEndian_byte (n a b : Nat) (h : b ∈ bigEndian n a) : b < 256 := by
  induction n generalizing a with
  | zero => simp [bigEndian] at h
  | succ n ih =>
    simp [bigEndian] at h
    cases h with
    | inl hl => exact ih _ hl
    | inr hr => rw [hr]; exact Nat.mod_lt _ (by decide)

theorem decode_bigEndian (n a : Nat) (h : a < 256 ^ n) : decode (bigEndian n a) = a := by
  induction n generalizing a with
  | zero => simp at h; simp [bigEndian, decode, show a = 0 by omega]
  | succ n ih =>
    have hd : a / 256 < 256 ^ n := by
      apply (Nat.div_lt_iff_lt_mul (by decide)).2
      simpa [Nat.pow_succ] using h
    change decode (bigEndian n (a / 256) ++ [a % 256]) = a
    simp only [decode, List.foldl_append, List.foldl_cons, List.foldl_nil]
    have r := ih _ hd
    unfold decode at r
    rw [r]
    simpa [Nat.mul_comm, Nat.add_comm] using (Nat.mod_add_div a 256)

private theorem zeroPadFold (n : Nat) :
    (List.replicate n (0 : Nat)).foldl (fun acc byte => acc * 256 + byte) 0 = 0 := by
  induction n with
  | zero => rfl
  | succ n ih => simpa [List.replicate_succ] using ih

theorem encoded_width (amount : UInt64) : (encode amount).length = 32 := by
  simp [encode, bigEndian_length]

theorem encoded_bytes (amount : UInt64) (byte : Nat) (h : byte ∈ encode amount) :
    byte < 256 := by
  rcases List.mem_append.mp h with hz | hb
  · exact (List.mem_replicate.mp hz).2 ▸ (by decide : (0 : Nat) < 256)
  · exact bigEndian_byte _ _ _ hb

theorem encoded_roundtrip (amount : UInt64) : decode (encode amount) = amount.toNat := by
  have h : amount.toNat < 256 ^ 8 := amount.toBitVec.isLt
  simpa [encode, decode, List.foldl_append, zeroPadFold] using decode_bigEndian _ _ h

theorem encoded_canonical (amount : UInt64) : decode (encode amount) < bn254ScalarModulus := by
  rw [encoded_roundtrip]
  exact Nat.lt_trans amount.toBitVec.isLt (by decide)

end DarkAmountEncoding
