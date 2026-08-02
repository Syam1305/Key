/// The keyboard's current shift state — off, single-shift (one
/// character then reverts), or caps-lock (stays on). Lives in
/// `domain/entities/` alongside [KeyType] for the same reason: it's a
/// pure concept `KeyboardController` owns and reasons about, not tied to
/// how the layout data happens to be stored.
enum ShiftState { off, on, capsLock }
