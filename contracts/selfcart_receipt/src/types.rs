use soroban_sdk::{contracttype, Address, BytesN, String};

// ---------------------------------------------------------------------------
// Storage keys
// ---------------------------------------------------------------------------

/// Enumeration of all storage keys used by this contract.
///
/// Using an enum as a key (rather than a raw string) prevents key collisions
/// and makes storage layout explicit and auditable.
#[contracttype]
pub enum DataKey {
    /// Marks the contract as initialised; presence == true.
    Initialized,

    /// The receipt record keyed by its unique string ID.
    Receipt(String),
}

// ---------------------------------------------------------------------------
// Domain types
// ---------------------------------------------------------------------------

/// An immutable on-chain record of a completed SelfCart purchase.
///
/// Amounts are stored as `u64` representing the smallest currency unit
/// (e.g. paise for INR). Callers must convert before display.
#[contracttype]
#[derive(Clone, Debug, Eq, PartialEq)]
pub struct Receipt {
    /// Unique receipt identifier, e.g. `RCPT-20240101-0001`.
    pub receipt_id: String,

    /// SHA-256 hash of the full receipt JSON stored off-chain.
    pub receipt_hash: BytesN<32>,

    /// Unix timestamp (seconds) when the purchase was made.
    pub timestamp: u64,

    /// Grand total in the smallest currency unit (e.g. paise).
    pub grand_total: u64,

    /// Total number of distinct line items in the order.
    pub item_count: u32,

    /// Stellar address of the purchasing customer.
    pub customer_wallet: Address,

    /// `true` = paid / finalised; `false` = voided / reversed.
    pub status: bool,
}
