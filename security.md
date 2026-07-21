# SelfCart — Security & Access Document (SAD)

**Version:** 1.0 (MVP)

**Prepared By:** Senior Security Engineer

**Audience:** Founders, Developers, Product Team

---

# Executive Summary

Security is one of SelfCart's biggest competitive advantages.

Unlike most shopping apps, SelfCart is responsible for proving that a customer's receipt is genuine. That means if someone can fake a receipt, modify a transaction, or access another user's purchase history, the product immediately loses trust.

The guiding security principle is:

> **Trust nothing. Verify everything.**

Your product already makes one important security decision: **payments remain on familiar UPI providers, while blockchain is used only to create an immutable proof of the receipt.** This limits risk because SelfCart does not become a payment processor while still providing tamper-proof verification. 

---

# 1. Security Principles

Every request should answer four questions:

1. Who is making the request?
2. Are they allowed to do this?
3. Is the data valid?
4. Can this action be audited later?

If any answer is "No", reject the request.

---

# 2. Authentication Strategy

## Recommended Method

### Mobile Authentication

Use:

* Email + Password
* Phone Number + OTP (Phase 2)
* JWT Access Token
* Refresh Token

Why?

The shopper logs in once.

After that, authentication happens silently.

---

## Login Flow

```text
User Opens App

↓

Email

↓

Password

↓

Backend verifies credentials

↓

JWT Access Token

↓

Refresh Token

↓

Secure Storage

↓

Authenticated
```

---

## Token Storage

Never store tokens inside:

* Shared Preferences
* Local Storage
* Plain text files

Use:

Flutter Secure Storage

This encrypts tokens on the device.

---

## Password Rules

Minimum

12 characters

Must contain

* Uppercase
* Lowercase
* Number
* Special character

Passwords should never be stored directly.

Store only the bcrypt hash.

---

# 3. User Roles

There are four roles.

---

## 1. Shopper

Permissions

Can

* Register
* Login
* Scan products
* View products
* Create cart
* Pay
* View receipts
* View purchase history
* Generate QR

Cannot

* Modify products
* Edit prices
* Delete receipts
* Access other users' carts
* Verify another user's purchases
* Access admin dashboard

---

## 2. Exit Checker

Can

* Login
* Scan QR codes
* Verify receipt validity
* View verification result
* Record verification event

Cannot

* Change receipt contents
* Edit payment records
* Modify products
* Delete users
* Access financial reports

---

## 3. Store Manager

Can

* Manage store profile
* Add products
* Update prices
* Update inventory
* View store transactions
* View store analytics
* Manage authorized exit checkers

Cannot

* Access another store's products
* View another store's transactions
* Modify blockchain records
* Change platform settings

---

## 4. Platform Administrator

Can

* Manage stores
* Manage users
* Suspend accounts
* View system logs
* Configure platform settings
* Access audit reports

Cannot

* Modify blockchain receipt hashes
* View user passwords
* Forge receipts
* Alter payment history

---

# 4. Permission Matrix

| Feature           | Shopper | Exit Checker | Store Manager | Admin                  |
| ----------------- | ------- | ------------ | ------------- | ---------------------- |
| Login             | ✅       | ✅            | ✅             | ✅                      |
| Scan Products     | ✅       | ❌            | ❌             | ❌                      |
| View Cart         | ✅       | ❌            | ❌             | ❌                      |
| Pay               | ✅       | ❌            | ❌             | ❌                      |
| View Own Receipts | ✅       | ❌            | ❌             | ✅ (support/audit only) |
| Verify QR         | ❌       | ✅            | ✅             | ✅                      |
| Add Products      | ❌       | ❌            | ✅             | ✅                      |
| Edit Products     | ❌       | ❌            | ✅             | ✅                      |
| Delete Products   | ❌       | ❌            | ✅             | ✅                      |
| Manage Users      | ❌       | ❌            | ❌             | ✅                      |
| View System Logs  | ❌       | ❌            | ❌             | ✅                      |

---

# 5. Row-Level Security (RLS)

Even if you're using MongoDB (which doesn't have built-in RLS), implement these rules in your backend services.

## Users

A user may:

* Read their own profile
* Update their own profile

A user may NOT:

* Read another user's profile
* Modify another user's profile

---

## Cart

User can:

Read

```text
cart.userId == currentUser.id
```

Cannot

Read any other cart.

---

## Receipts

User can read only:

```text
receipt.userId == currentUser.id
```

No exceptions.

---

## Transactions

A shopper should only see their own transaction history.

A store manager should only see transactions for their own store.

An admin may view all transactions for support and auditing.

---

## Products

Everyone can:

Read products for a selected store.

Only the owning store manager (or admin) can:

* Create
* Update
* Delete products

---

## Store

Managers can edit only their assigned store.

Admins can manage all stores.

---

## Verification Records

Exit checkers:

Can create verification records.

Cannot modify old verification records.

Verification history should be append-only.

---

# 6. API Security Rules

Every protected endpoint must:

1. Verify JWT
2. Verify user role
3. Verify ownership (resource belongs to user)
4. Validate request body
5. Log sensitive actions

Never trust IDs coming from the client.

Always look up ownership on the server.

---

# 7. Blockchain Security

Never store:

* Private keys
* Secret phrases
* Wallet secrets

Inside:

* Flutter app
* GitHub
* Client-side code

Keep signing keys on the backend in secure environment variables.

Only store the receipt hash on-chain. Full receipt details remain in your database. 

---

# 8. Payment Security

SelfCart should never:

* Store card numbers
* Store UPI PINs
* Ask users for banking credentials

Payment providers handle payment.

SelfCart receives only the payment status and reference information.

---

# 9. Error Handling Guide

## Authentication Errors

### Invalid Email

Message

```text
We couldn't find an account with that email.
```

---

### Wrong Password

```text
Incorrect email or password.
```

Never reveal which field is incorrect.

---

### Expired Session

Automatically refresh the token.

If refresh fails:

Return user to login.

---

## Barcode Scanner

Barcode not found

```text
This product isn't available in this store.
```

---

Camera permission denied

```text
Please enable camera access to scan products.
```

Provide a settings shortcut.

---

Unreadable barcode

```text
Move closer or try scanning again.
```

---

## Cart Errors

Duplicate scan

Increase quantity instead of creating a new item.

---

Out of stock

Show:

```text
Only 2 items available.
```

---

Price changed while shopping

Refresh the cart and notify the user before payment.

---

## Payment Errors

UPI app missing

```text
No compatible UPI app was found.
```

---

Payment cancelled

```text
Your payment was cancelled. No money was charged.
```

---

Payment timeout

```text
We're confirming your payment. Please don't pay again.
```

---

Payment callback missing

Keep the transaction in a "Pending" state and reconcile it before allowing another payment attempt.

---

## Receipt Errors

Receipt generation failed

Do not leave the user guessing.

Show:

```text
Payment received. We're generating your receipt.
```

---

Blockchain write delayed

```text
Receipt is being verified. This usually takes a few seconds.
```

Do not issue a final "Verified" receipt until the blockchain confirmation process completes.

---

QR generation failed

Allow regeneration from purchase history.

---

## Exit Verification Errors

Receipt not found

Red screen.

```text
Receipt does not exist.
```

---

Receipt already used (if one-time exit validation is required)

Show:

```text
This receipt has already been verified.
```

---

Hash mismatch

Critical alert.

Do not allow exit.

Log the incident immediately.

---

Store mismatch

Example:

Receipt belongs to Store A

User exits Store B

Reject verification.

---

# 10. Edge Cases Before Launch

## Authentication

* Multiple login attempts
* Token expiration
* Password reset
* Logout from another device
* Account lockout after repeated failures

---

## Scanner

* Same barcode scanned repeatedly
* Damaged barcode
* Unsupported barcode type
* Camera unavailable
* Offline scanning attempt

---

## Cart

* Remove last item
* Quantity becomes zero
* Product removed from inventory while shopping
* Product price changes mid-session

---

## Payment

* User closes app during payment
* User pays twice
* User cancels payment
* Payment succeeds but callback is delayed
* Duplicate callback from payment provider
* Payment marked failed but later settles successfully

---

## Blockchain

* RPC server unavailable
* Network timeout
* Duplicate receipt submission
* Transaction confirmation delay
* Invalid contract response

---

## QR Verification

* Screenshot of QR
* Expired QR (if expiry is introduced later)
* QR from another store
* Corrupted QR image
* Offline checker device
* QR scanned multiple times

---

## Store Management

* Duplicate product barcode
* Negative pricing
* Invalid stock values
* Duplicate store registration

---

## User Experience

* Slow internet
* No internet
* App crash during checkout
* Device battery dies after payment
* User reinstalls the app
* User changes phone

---

## Fraud Prevention

* Manually edited API requests
* Modified mobile application
* Replay attacks (reusing old requests)
* Brute-force login attempts
* Automated barcode scanning scripts
* Attempts to forge or alter receipt data

---

# 11. Audit Logging

Record these events with timestamps and user IDs:

* Login success/failure
* Product scans
* Cart modifications
* Payment initiation
* Payment completion
* Receipt creation
* Receipt hash submission
* QR generation
* Exit verification
* Admin actions
* Product changes
* Role changes

Audit logs should be immutable and retained according to your business and legal requirements.

---

# 12. Security Checklist Before Production

### Authentication

* Passwords hashed with bcrypt (or Argon2)
* JWT expiry configured
* Refresh token rotation implemented
* Secure token storage on mobile

### API

* HTTPS only
* Input validation
* Authorization checks on every protected endpoint
* Rate limiting
* CORS configured correctly

### Database

* Least-privilege database credentials
* Backups enabled
* Indexes on security-critical lookups
* Ownership checks enforced in backend

### Blockchain

* No private keys in client code
* Receipt hashes only on-chain
* Transaction failures retried safely

### Infrastructure

* Secrets stored in environment variables or a secret manager
* Logging and monitoring enabled
* Health checks configured
* Automated backups tested

---

# Final Security Principle

The most important rule for SelfCart is:

> **The mobile app is never a trusted source.**

Treat everything sent from the app—including prices, totals, product lists, and receipt IDs—as untrusted. The backend should independently calculate totals, verify product data, validate payment status, generate the official receipt, and then anchor only the receipt hash on Stellar. That preserves the core trust model of SelfCart while ensuring the blockchain-backed receipt remains meaningful and resistant to tampering. 
