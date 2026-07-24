#![cfg(test)]

use soroban_sdk::{testutils::Address as _, Address, BytesN, Env, String};

use crate::{SelfCartReceiptContract, SelfCartReceiptContractClient};

// ---------------------------------------------------------------------------
// Test helpers
// ---------------------------------------------------------------------------

/// Creates a fresh environment, registers the contract, and returns a client.
///
/// `mock_all_auths()` is called so that `Address::require_auth()` calls inside
/// the contract do not need real signatures in unit tests.
fn setup() -> (Env, SelfCartReceiptContractClient<'static>) {
    let env = Env::default();
    env.mock_all_auths();
    let contract_id = env.register(SelfCartReceiptContract, ());
    let client = SelfCartReceiptContractClient::new(&env, &contract_id);
    (env, client)
}

/// Produces a zeroed 32-byte hash — sufficient for tests that do not verify
/// the hash contents.
fn zero_hash(env: &Env) -> BytesN<32> {
    BytesN::from_array(env, &[0u8; 32])
}

/// Converts a Rust `&str` to a Soroban `String`.
fn sid(env: &Env, s: &str) -> String {
    String::from_str(env, s)
}

// ---------------------------------------------------------------------------
// initialize()
// ---------------------------------------------------------------------------

#[test]
fn test_initialize_succeeds() {
    let (_, client) = setup();
    client.initialize();
    // No panic — success.
}

#[test]
#[should_panic]
fn test_double_initialize_panics() {
    let (_, client) = setup();
    client.initialize();
    client.initialize(); // Must panic with AlreadyInitialized.
}

// ---------------------------------------------------------------------------
// store_receipt() — happy path
// ---------------------------------------------------------------------------

#[test]
fn test_store_receipt_returns_true() {
    let (env, client) = setup();
    client.initialize();

    let wallet = Address::generate(&env);
    let result = client.store_receipt(
        &sid(&env, "RCPT-20240101-0001"),
        &zero_hash(&env),
        &1_700_000_000_u64,
        &29_900_u64,
        &3_u32,
        &wallet,
    );

    assert!(result, "store_receipt should return true on success");
}

// ---------------------------------------------------------------------------
// store_receipt() — validation guards
// ---------------------------------------------------------------------------

#[test]
#[should_panic]
fn test_invalid_receipt_id_empty_panics() {
    let (env, client) = setup();
    client.initialize();

    let wallet = Address::generate(&env);
    // Empty receipt_id must be rejected.
    client.store_receipt(
        &sid(&env, ""),
        &zero_hash(&env),
        &1_700_000_000_u64,
        &10_000_u64,
        &1_u32,
        &wallet,
    );
}

#[test]
#[should_panic]
fn test_invalid_total_zero_panics() {
    let (env, client) = setup();
    client.initialize();

    let wallet = Address::generate(&env);
    // grand_total == 0 must be rejected.
    client.store_receipt(
        &sid(&env, "RCPT-20240101-0002"),
        &zero_hash(&env),
        &1_700_000_000_u64,
        &0_u64, // invalid
        &1_u32,
        &wallet,
    );
}

#[test]
#[should_panic]
fn test_invalid_item_count_zero_panics() {
    let (env, client) = setup();
    client.initialize();

    let wallet = Address::generate(&env);
    // item_count == 0 must be rejected.
    client.store_receipt(
        &sid(&env, "RCPT-20240101-0003"),
        &zero_hash(&env),
        &1_700_000_000_u64,
        &10_000_u64,
        &0_u32, // invalid
        &wallet,
    );
}

// ---------------------------------------------------------------------------
// store_receipt() — duplicate guard
// ---------------------------------------------------------------------------

#[test]
#[should_panic]
fn test_duplicate_receipt_id_panics() {
    let (env, client) = setup();
    client.initialize();

    let wallet = Address::generate(&env);
    let id = sid(&env, "RCPT-20240101-0004");

    client.store_receipt(&id, &zero_hash(&env), &1_700_000_000_u64, &10_000_u64, &1_u32, &wallet);
    // Second call with the same ID must be rejected.
    client.store_receipt(&id, &zero_hash(&env), &1_700_000_000_u64, &10_000_u64, &1_u32, &wallet);
}

// ---------------------------------------------------------------------------
// get_receipt()
// ---------------------------------------------------------------------------

#[test]
fn test_get_receipt_returns_correct_fields() {
    let (env, client) = setup();
    client.initialize();

    let wallet = Address::generate(&env);
    let id = sid(&env, "RCPT-20240101-0005");
    let hash = BytesN::from_array(&env, &[0xAB_u8; 32]);

    client.store_receipt(&id, &hash, &1_700_000_001_u64, &55_000_u64, &2_u32, &wallet);

    let receipt = client.get_receipt(&id);

    assert_eq!(receipt.grand_total, 55_000);
    assert_eq!(receipt.item_count, 2);
    assert_eq!(receipt.timestamp, 1_700_000_001);
    assert_eq!(receipt.customer_wallet, wallet);
    assert!(receipt.status, "Newly stored receipt should have status = true");
    assert_eq!(receipt.receipt_hash, hash);
}

// ---------------------------------------------------------------------------
// get_receipt() — not found
// ---------------------------------------------------------------------------

#[test]
#[should_panic]
fn test_get_receipt_not_found_panics() {
    let (env, client) = setup();
    client.initialize();

    // A receipt that was never stored.
    client.get_receipt(&sid(&env, "RCPT-NONEXISTENT-9999"));
}

// ---------------------------------------------------------------------------
// receipt_exists()
// ---------------------------------------------------------------------------

#[test]
fn test_receipt_exists_true_after_store() {
    let (env, client) = setup();
    client.initialize();

    let wallet = Address::generate(&env);
    let id = sid(&env, "RCPT-20240101-0006");

    client.store_receipt(&id, &zero_hash(&env), &1_700_000_000_u64, &12_000_u64, &1_u32, &wallet);

    assert!(client.receipt_exists(&id));
}

#[test]
fn test_receipt_exists_false_when_not_stored() {
    let (env, client) = setup();
    client.initialize();

    assert!(!client.receipt_exists(&sid(&env, "RCPT-MISSING-0000")));
}

// ---------------------------------------------------------------------------
// Multiple receipts coexist independently
// ---------------------------------------------------------------------------

#[test]
fn test_multiple_receipts_stored_independently() {
    let (env, client) = setup();
    client.initialize();

    let w1 = Address::generate(&env);
    let w2 = Address::generate(&env);

    let id1 = sid(&env, "RCPT-20240201-0001");
    let id2 = sid(&env, "RCPT-20240201-0002");

    client.store_receipt(&id1, &zero_hash(&env), &1_700_000_000_u64, &1_000_u64, &1_u32, &w1);
    client.store_receipt(&id2, &zero_hash(&env), &1_700_000_001_u64, &2_000_u64, &2_u32, &w2);

    let r1 = client.get_receipt(&id1);
    let r2 = client.get_receipt(&id2);

    assert_eq!(r1.grand_total, 1_000);
    assert_eq!(r2.grand_total, 2_000);
    assert_eq!(r1.customer_wallet, w1);
    assert_eq!(r2.customer_wallet, w2);
}
