//! # SelfCart Receipt Contract
//!
//! An immutable blockchain receipt registry built on Stellar Soroban.
//!
//! ## Responsibilities
//!
//! * Store receipt **metadata** (not full receipt JSON) permanently on-chain.
//! * Enforce uniqueness — a receipt ID may only ever be written once.
//! * Provide read-only retrieval and existence checks.
//!
//! ## Storage layout
//!
//! All entries use **persistent** storage (survives ledger state expiry).
//!
//! | Key                      | Value    |
//! |--------------------------|----------|
//! | `DataKey::Initialized`   | `bool`   |
//! | `DataKey::Receipt(id)`   | `Receipt`|

#![no_std]

mod error;
mod storage;
mod types;

#[cfg(test)]
mod test;

use soroban_sdk::{contract, contractimpl, Address, BytesN, Env, String};

pub use error::ContractError;
pub use types::Receipt;

use storage::{
    is_initialized, load_receipt, receipt_exists as check_exists, set_initialized,
    store_receipt as persist,
};

// ---------------------------------------------------------------------------
// Contract entry point
// ---------------------------------------------------------------------------

#[contract]
pub struct SelfCartReceiptContract;

#[contractimpl]
impl SelfCartReceiptContract {
    // -----------------------------------------------------------------------
    // initialize
    // -----------------------------------------------------------------------

    /// Initialise the contract.
    ///
    /// Must be called exactly once after deployment.  Subsequent calls return
    /// [`ContractError::AlreadyInitialized`].
    pub fn initialize(env: Env) -> Result<(), ContractError> {
        if is_initialized(&env) {
            return Err(ContractError::AlreadyInitialized);
        }
        set_initialized(&env);
        Ok(())
    }

    // -----------------------------------------------------------------------
    // store_receipt
    // -----------------------------------------------------------------------

    /// Persist a new receipt on-chain.
    ///
    /// # Arguments
    ///
    /// * `receipt_id`       — Unique human-readable ID, e.g. `RCPT-20240101-0001`.
    /// * `receipt_hash`     — SHA-256 of the full receipt JSON stored off-chain.
    /// * `timestamp`        — Unix timestamp (seconds) of purchase.
    /// * `grand_total`      — Purchase total in the smallest currency unit (e.g. paise).
    /// * `item_count`       — Number of distinct line items.
    /// * `customer_wallet`  — Buyer's Stellar address.
    ///
    /// # Errors
    ///
    /// | Error                  | Condition                              |
    /// |------------------------|----------------------------------------|
    /// | `InvalidReceiptId`     | `receipt_id` is an empty string        |
    /// | `InvalidTotal`         | `grand_total == 0`                     |
    /// | `InvalidItemCount`     | `item_count == 0`                      |
    /// | `AlreadyExists`        | A receipt with this ID already exists  |
    ///
    /// # Returns
    ///
    /// `true` on success.
    pub fn store_receipt(
        env: Env,
        receipt_id: String,
        receipt_hash: BytesN<32>,
        timestamp: u64,
        grand_total: u64,
        item_count: u32,
        customer_wallet: Address,
    ) -> Result<bool, ContractError> {
        // --- Input validation -----------------------------------------------

        if receipt_id.len() == 0 {
            return Err(ContractError::InvalidReceiptId);
        }

        if grand_total == 0 {
            return Err(ContractError::InvalidTotal);
        }

        if item_count == 0 {
            return Err(ContractError::InvalidItemCount);
        }

        // --- Duplicate guard ------------------------------------------------

        if check_exists(&env, &receipt_id) {
            return Err(ContractError::AlreadyExists);
        }

        // --- Persist --------------------------------------------------------

        let receipt = Receipt {
            receipt_id,
            receipt_hash,
            timestamp,
            grand_total,
            item_count,
            customer_wallet,
            status: true, // newly stored receipts are always "paid / finalised"
        };

        persist(&env, &receipt);

        Ok(true)
    }

    // -----------------------------------------------------------------------
    // get_receipt
    // -----------------------------------------------------------------------

    /// Retrieve a receipt by its unique ID.
    ///
    /// # Errors
    ///
    /// Returns [`ContractError::ReceiptNotFound`] if no receipt with this ID
    /// has been stored.
    pub fn get_receipt(env: Env, receipt_id: String) -> Result<Receipt, ContractError> {
        load_receipt(&env, &receipt_id)
    }

    // -----------------------------------------------------------------------
    // receipt_exists
    // -----------------------------------------------------------------------

    /// Returns `true` if a receipt with `receipt_id` exists in persistent storage.
    pub fn receipt_exists(env: Env, receipt_id: String) -> bool {
        check_exists(&env, &receipt_id)
    }
}
