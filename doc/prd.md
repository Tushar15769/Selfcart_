# Product Requirements Document (PRD)

## SelfCart — Scan. Pay. Walk Out.

**Version:** 1.0 (MVP)
**Product Manager:** Pushkar & Team
**Status:** Product Definition
**Target Release:** 4-Day MVP Sprint

---

# 1. Executive Summary

## Product Vision

SelfCart is a mobile-first retail checkout platform that allows shoppers to scan products using their own phone, pay using normal UPI payment methods, and instantly receive a blockchain-verified digital receipt that cannot be altered or forged.

Instead of waiting in checkout queues, customers simply walk to the exit where their receipt is verified in seconds.

The goal is to eliminate checkout queues while increasing trust between customers and retailers through verifiable digital receipts. 

---

# 2. Problem Statement

Large retail stores continue to struggle with one major issue:

**Billing queues.**

Customers waste valuable time waiting for checkout.

This results in:

* Poor shopping experience
* Cart abandonment
* Reduced customer satisfaction
* Peak-hour congestion
* Increased staffing costs

Current self-checkout kiosks partially solve the queue problem but introduce a much larger problem:

Retailers cannot trust customers to scan every product honestly.

Receipts are also difficult to verify because traditional receipts can be lost, duplicated, or forged.

The market lacks a system that simultaneously provides:

* Fast checkout
* Secure receipt verification
* Customer convenience
* Retailer trust

SelfCart addresses all four. 

---

# 3. Product Vision

> Shopping should take minutes—not queues.

SelfCart enables shoppers to:

* Scan products
* View their cart in real time
* Pay normally using UPI
* Receive a blockchain-backed receipt
* Walk out confidently

without interacting with a cashier.

---

# 4. Mission

Create the world's simplest queue-free checkout experience that retailers can trust.

---

# 5. Target Users

## Primary Users

### Retail Customers

Age

18–45

Needs

* Faster checkout
* No waiting
* Digital receipts
* Secure payments

Pain Points

* Long queues
* Lost paper receipts
* Slow billing

---

### Retail Stores

Examples

* Supermarkets
* Grocery chains
* Department stores
* Electronics retailers

Needs

* Reduced staffing
* Faster checkout
* Fraud prevention
* Easy deployment

Pain Points

* Checkout congestion
* Shoplifting
* Billing delays
* High labor costs

---

### Exit Staff

Needs

* Verify purchases quickly
* Detect fraud instantly
* Reduce manual receipt checking

---

# 6. Value Proposition

For Customers

* No billing queues
* Use your own phone
* No new payment method
* Secure digital receipts
* Faster shopping

For Retailers

* Reduced checkout costs
* Improved customer satisfaction
* Tamper-proof receipt verification
* Lower fraud risk

---

# 7. Product Goals

### Business Goals

Reduce checkout time.

Increase customer satisfaction.

Reduce operational costs.

Improve retailer trust.

Create reusable receipt infrastructure.

---

### User Goals

Finish shopping faster.

Avoid queues.

Access digital receipts anytime.

Build trusted shopping history.

---

# 8. Success Metrics (KPIs)

## Customer Metrics

Average checkout time

Target

Under 60 seconds after shopping

---

Average scan success

Target

> 98%

---

Payment success

Target

> 95%

---

QR verification time

Target

<2 seconds

---

Customer satisfaction (CSAT)

Target

4.5/5

---

## Business Metrics

Daily active shoppers

Repeat users

Average shopping time

Number of completed transactions

Fraud detection rate

Store onboarding count

---

# 9. User Personas

## Persona 1

Busy Professional

"I don't want to waste ten minutes in line."

Needs

Quick checkout

Digital receipt

Fast payment

---

## Persona 2

College Student

Wants affordable shopping.

Uses UPI.

Prefers phone-based experiences.

---

## Persona 3

Store Manager

Needs

Reduce checkout staff

Reduce fraud

Increase customer throughput

---

# 10. Problem We Are Solving

We are NOT solving payments.

UPI already solves payments well.

We are solving:

* Checkout queues
* Receipt authenticity
* Trust between shoppers and retailers

Blockchain is used only to provide an immutable proof of the receipt, while payments continue through familiar UPI apps. 

---

# 11. Core Features

## Must Have (MVP)

### Authentication

* Signup
* Login
* Logout

---

### Store Selection

Choose current retail store.

---

### Barcode Scanner

Scan products.

---

### Product Details

Show

* Name
* Price
* Quantity
* Image

---

### Shopping Cart

Add

Remove

Quantity

Total

---

### Payment

UPI Payment

---

### Receipt Generation

Generate receipt after payment.

---

### Blockchain Receipt Verification

Store receipt hash on Stellar.

---

### QR Code

Generate QR after payment.

---

### Purchase History

See previous receipts.

---

### Exit Checker

Verify QR.

Show

Green

or

Red

---

## Nice-to-Have (Post-MVP)

* AI shopping assistant
* Voice scanning
* Offline mode
* Smart recommendations
* Multi-store loyalty
* Analytics dashboard
* Store heatmaps
* Expense reports
* Family accounts
* Wishlist
* Smart cart sharing
* Coupon engine
* Dynamic pricing
* Inventory prediction
* OCR barcode fallback
* Apple Watch support
* Wear OS support

---

# 12. User Journey

## Step 1

User opens app.

↓

Login

↓

Choose store.

↓

Scanner opens.

↓

Scan barcode.

↓

Cart updates.

↓

Continue shopping.

↓

Review cart.

↓

Click Pay.

↓

UPI payment.

↓

Backend verifies payment.

↓

Receipt generated.

↓

Receipt hash written to Stellar.

↓

QR generated.

↓

User walks to exit.

↓

Exit staff scans QR.

↓

Blockchain verification.

↓

Green Tick.

↓

Shopping completed.

This reflects the intended end-to-end flow defined in the product concept. 

---

# 13. MVP Scope

The MVP includes only the capabilities required to demonstrate the core value proposition:

* User authentication
* Store selection
* Barcode scanning
* Cart management
* UPI payment initiation
* Receipt generation
* Receipt hashing and anchoring on Stellar
* QR generation
* Exit verification
* Transaction history

---

# 14. What We Are NOT Building in V1

To keep the MVP achievable and focused, Version 1 intentionally excludes:

* Native cryptocurrency payments
* Multi-language support
* Customer-to-customer transfers
* Home delivery
* Inventory management for retailers
* ERP integrations
* Loyalty redemption marketplace
* AI-powered shopping recommendations
* Smart shopping lists
* Subscription plans
* Promotional campaigns
* Social shopping
* Coupon discovery
* Product reviews
* In-app chat
* Offline-first synchronization
* Multi-store comparison
* Advanced analytics for retailers
* iOS App Store release (if only Android/web demo is needed initially)
* Wearables and IoT integrations

---

# 15. Technical Requirements

## Mobile

* Flutter

## Backend

* Node.js
* Express

## Database

* MongoDB Atlas

## Authentication

* JWT

## Payments

* UPI integration (or demo-compatible payment flow)

## Blockchain

* Stellar Soroban
* Receipt hash anchoring
* Receipt verification

## QR

* QR generation
* QR scanning

---

# 16. Non-Functional Requirements

* App launch time under 3 seconds
* Responsive UI
* Secure authentication
* Encrypted API communication (HTTPS)
* Scalable backend architecture
* Reliable receipt verification
* Graceful error handling
* Audit logging for receipt operations

---

# 17. Risks

| Risk                         | Impact                       | Mitigation                                                   |
| ---------------------------- | ---------------------------- | ------------------------------------------------------------ |
| Barcode scanning errors      | Incorrect cart               | Product lookup validation and rescan flow                    |
| Network outages              | Failed verification          | Retry logic and clear user messaging                         |
| Payment callback failures    | Incomplete transactions      | Idempotent transaction processing                            |
| Blockchain transaction delay | Receipt verification latency | Queue writes and confirm status before issuing final receipt |
| Fraud attempts               | Store loss                   | Exit QR verification against blockchain-backed receipt       |

---

# 18. Launch Criteria

The MVP is considered ready when:

* A user can sign up and log in.
* A shopper can select a store.
* Products can be scanned and added to a cart.
* A payment flow completes successfully.
* A digital receipt is generated.
* The receipt hash is recorded on Stellar.
* A QR code is generated from the verified receipt.
* The exit verification app validates the receipt successfully.
* Users can view previous purchase history.
* The complete journey—from entering the store to leaving with a verified receipt—works without manual intervention. 

---

# 19. Future Roadmap (Post-MVP)

**Phase 2**

* Cross-retailer loyalty program
* Trust score implementation
* Retailer dashboard
* Store onboarding portal

**Phase 3**

* AI shopping assistant
* Advanced fraud detection
* Retail analytics
* Personalized offers
* Enterprise integrations

**Phase 4**

* Nationwide retailer network
* White-label platform for chains
* Global payment support
* Multi-country expansion

---

## Product Principle

Every feature should answer one question:

> **Does it make shopping faster while preserving retailer trust?**

If the answer is **yes**, it belongs in SelfCart. If not, it should wait for a future release. This principle keeps Version 1 focused on delivering the product's core promise: **Scan. Pay. Walk Out.**
