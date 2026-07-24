use soroban_sdk::contracterror;

/// All error codes the SelfCart receipt contract can return.
///
/// Values are stable — never reorder or reuse a number once deployed,
/// as on-chain clients may depend on the numeric codes.
#[contracterror]
#[derive(Copy, Clone, Debug, Eq, PartialEq, PartialOrd, Ord)]
#[repr(u32)]
pub enum ContractError {
    /// `initialize()` was called more than once.
    AlreadyInitialized = 1,

    /// A receipt with the same `receipt_id` already exists in storage.
    AlreadyExists = 2,

    /// The supplied `receipt_id` is empty (zero-length string).
    InvalidReceiptId = 3,

    /// `grand_total` must be greater than zero.
    InvalidTotal = 4,

    /// `item_count` must be greater than zero.
    InvalidItemCount = 5,

    /// No receipt found for the given `receipt_id`.
    ReceiptNotFound = 6,
}
