use soroban_sdk::{Env, String};

use crate::error::ContractError;
use crate::types::{DataKey, Receipt};

// ---------------------------------------------------------------------------
// Initialisation flag
// ---------------------------------------------------------------------------

/// Returns `true` if the contract has already been initialised.
pub fn is_initialized(env: &Env) -> bool {
    env.storage().persistent().has(&DataKey::Initialized)
}

/// Persists the initialisation sentinel.
pub fn set_initialized(env: &Env) {
    env.storage()
        .persistent()
        .set(&DataKey::Initialized, &true);
}

// ---------------------------------------------------------------------------
// Receipt CRUD
// ---------------------------------------------------------------------------

/// Persist a receipt to persistent storage.
///
/// The caller is responsible for checking for duplicates before calling this.
pub fn store_receipt(env: &Env, receipt: &Receipt) {
    let key = DataKey::Receipt(receipt.receipt_id.clone());
    env.storage().persistent().set(&key, receipt);
}

/// Retrieve a receipt by `receipt_id`.
///
/// Returns [`ContractError::ReceiptNotFound`] if no entry exists.
pub fn load_receipt(env: &Env, receipt_id: &String) -> Result<Receipt, ContractError> {
    let key = DataKey::Receipt(receipt_id.clone());
    env.storage()
        .persistent()
        .get(&key)
        .ok_or(ContractError::ReceiptNotFound)
}

/// Returns `true` if a receipt with `receipt_id` exists in persistent storage.
pub fn receipt_exists(env: &Env, receipt_id: &String) -> bool {
    let key = DataKey::Receipt(receipt_id.clone());
    env.storage().persistent().has(&key)
}
