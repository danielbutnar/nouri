/// The binge-eating screen's result, used only as a gate (0003 part 4.1):
/// never shown as a score, never a diagnosis. Only [negative] clears it.
enum BingeScreen { notAvailable, declined, negative, positive }

/// Whether the screen clears the gate: answered and negative.
bool bingeScreenCleared(BingeScreen s) => s == BingeScreen.negative;
