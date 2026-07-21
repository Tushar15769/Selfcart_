This is exactly the kind of document a CTO would create before a team starts implementation. One architectural recommendation, however, differs slightly from your current document: your concept correctly keeps **payments on UPI** and uses **Stellar only for tamper-proof receipt verification**. I would preserve that separation because it reduces complexity, regulatory burden, and user friction while keeping blockchain focused on the problem it solves best. 

---

# SelfCart Technical Architecture Document (TAD)

**Project:** SelfCart

**Version:** MVP v1.0

**Architecture Style:** Mobile + Backend + Blockchain

---

# 1. High-Level Architecture

```text
                   CUSTOMER

               Flutter Mobile App
                       │
         ┌─────────────┼─────────────┐
         │             │             │
         ▼             ▼             ▼

   Authentication   Product API   Payment API

                Node.js Backend

         ┌─────────────┼─────────────┐
         ▼             ▼             ▼

     MongoDB       Stellar SDK   QR Generator

                       │
                       ▼

             Stellar Soroban Network

                       │
                       ▼

               Exit Verification App
```

---

# 2. Technology Stack

## Mobile Application

### Flutter

Why?

* Single codebase
* Android
* iOS
* Web support
* Excellent UI
* Strong barcode packages
* Fast development

---

## Programming Language

Dart

Reason

Native Flutter language.

---

## State Management

Riverpod

Reason

* Modern
* Scalable
* Testable
* Better than Provider for medium-to-large apps

---

## Navigation

GoRouter

Reason

* Deep linking
* Clean routes
* Authentication guards
* Web compatible

---

## Networking

Dio

Reason

* Interceptors
* Retry support
* Better error handling
* Logging

---

## Backend

Node.js

Reason

* Fast development
* Huge ecosystem
* Great Stellar SDK support
* Easy deployment

---

## Framework

Express.js

Reason

* Lightweight
* Stable
* Easy API development

---

## Database

MongoDB Atlas

Reason

* Flexible schema
* Fast iteration
* Good fit for evolving MVPs
* Excellent cloud service

---

## Authentication

JWT

Reason

* Stateless
* Easy mobile authentication
* Standard practice

---

## Blockchain

Stellar Soroban

Reason

* Low cost
* Fast
* Smart contracts
* Receipt verification
* Easy hash storage

---

## QR Code

qr_flutter

Reason

Fast QR generation.

---

## Barcode Scanner

mobile_scanner

Reason

Very reliable.

---

## Payment

UPI Intent

Reason

No wallet needed.

Works with

* Google Pay
* PhonePe
* BHIM
* Paytm

---

## Cloud Storage

Cloudinary

Reason

Store images

---

## Logging

Winston

---

## Validation

Zod

---

## API Testing

Postman

---

## Version Control

Git

GitHub

---

# 3. Complete Project Structure

```text
selfcart/

│
├── frontend/
│
├── backend/
│
├── contracts/
│
├── admin/
│
├── docs/
│
├── design/
│
├── scripts/
│
└── .github/
```

---

# Flutter Structure

```text
frontend/

lib/

    core/

        config/

        constants/

        services/

        network/

        routes/

        theme/

        utils/

        widgets/

    features/

        auth/

        scanner/

        cart/

        payment/

        receipt/

        history/

        profile/

        exit/

        store/

    models/

    providers/

    repository/

    screens/

    main.dart
```

---

# Backend Structure

```text
backend/

src/

    config/

    middleware/

    controllers/

    services/

    repositories/

    routes/

    models/

    blockchain/

    payment/

    receipt/

    qr/

    auth/

    validators/

    utils/

    database/

    types/

    app.ts

    server.ts
```

---

# Smart Contract

```text
contracts/

receipt_contract/

    src/

        lib.rs

        storage.rs

        types.rs

        errors.rs

        events.rs

        test.rs
```

---

# Admin Panel

```text
admin/

pages/

components/

services/

hooks/

styles/
```

---

# Database Design

---

# Users Collection

```text
User

_id

name

email

phone

passwordHash

profileImage

trustScore

role

createdAt

updatedAt
```

---

Relationship

One user

↓

Many receipts

↓

Many transactions

---

# Stores Collection

```text
Store

_id

name

address

city

owner

logo

status

createdAt
```

---

Relationship

One Store

↓

Many Products

---

# Products Collection

```text
Product

_id

barcode

name

description

price

image

category

stock

storeId

createdAt
```

---

Relationship

Many Products

↓

One Store

---

# Cart Collection

```text
Cart

_id

userId

storeId

items

subtotal

total

status

createdAt
```

---

# Cart Item

```text
itemId

productId

quantity

price
```

---

# Transaction Collection

```text
Transaction

_id

userId

storeId

paymentId

receiptId

amount

paymentMethod

status

createdAt
```

---

# Receipt Collection

```text
Receipt

_id

transactionId

userId

storeId

receiptHash

blockchainHash

stellarTransactionId

qrCode

verified

createdAt
```

---

# Exit Verification

```text
Verification

_id

receiptId

verifiedBy

verificationStatus

verifiedAt

location
```

---

# Trust Score

```text
TrustScore

_id

userId

score

successfulPurchases

mismatches

lastUpdated
```

---

# Loyalty

```text
Loyalty

_id

userId

points

history
```

---

# Relationships

```text
User

↓

Cart

↓

Transaction

↓

Receipt

↓

Verification
```

---

Store

↓

Products

↓

Transactions

---

# Database ER Diagram

```text
User

│

├── Cart

│

├── Transactions

│

└── Receipts

Store

│

├── Products

│

└── Transactions

Transaction

│

└── Receipt

Receipt

│

└── Verification
```

---

# API Layers

```text
Presentation Layer

↓

Controllers

↓

Services

↓

Repositories

↓

MongoDB
```

---

# Blockchain Layer

```text
Payment Success

↓

Generate Receipt

↓

Create SHA256 Hash

↓

Call Soroban Contract

↓

Store Hash

↓

Receive Transaction ID

↓

Save in MongoDB

↓

Generate QR

↓

Return Receipt
```

This follows your product direction of storing a receipt fingerprint on Stellar after a successful payment, while leaving the payment itself on UPI. 

---

# Security

JWT

↓

HTTPS

↓

Password Hashing (bcrypt)

↓

Helmet

↓

Rate Limiter

↓

Input Validation

↓

Request Logging

↓

CORS

---

# Environment Variables

## Backend

```env
NODE_ENV=development
PORT=5000

MONGODB_URI=

JWT_SECRET=
JWT_REFRESH_SECRET=

CORS_ORIGIN=

CLIENT_URL=

STELLAR_NETWORK=testnet
STELLAR_RPC_URL=
STELLAR_CONTRACT_ID=
STELLAR_SECRET_KEY=

UPI_MERCHANT_ID=
PAYMENT_PROVIDER=
PAYMENT_CALLBACK_URL=

CLOUDINARY_CLOUD_NAME=
CLOUDINARY_API_KEY=
CLOUDINARY_API_SECRET=

LOG_LEVEL=info
```

---

## Flutter

```env
API_BASE_URL=

STELLAR_NETWORK=testnet

GOOGLE_MAPS_API_KEY=

SENTRY_DSN=
```

---

# Deployment Architecture

```text
Flutter App

↓

Firebase Hosting (Web)

Android APK

↓

Railway

↓

MongoDB Atlas

↓

Stellar Testnet

↓

Cloudinary
```

---

# Scalability Strategy

**Application**

* Stateless backend
* Horizontal scaling
* Load balancer ready

**Database**

* MongoDB indexes on barcode, userId, receiptHash, transactionId, storeId
* Compound indexes for transaction history queries

**Blockchain**

* Store only receipt hashes on-chain
* Keep full receipt data in MongoDB
* Queue blockchain writes if traffic spikes

**Caching**

* Redis (Phase 2) for product catalog and session-related caching

---

# Logging & Monitoring

* Winston for structured server logs
* Morgan for HTTP request logs
* Sentry for crash reporting
* Health endpoint (`/health`) for uptime monitoring

---

# CI/CD Pipeline

1. Pull Request opened
2. Run linting
3. Run unit tests
4. Run Flutter tests
5. Build backend
6. Build Flutter app
7. Deploy to staging
8. Manual approval
9. Deploy to production

---

# Recommended Git Branch Strategy

```text
main
│
├── develop
│
├── frontend
│
├── backend
│
├── blockchain
│
├── admin
│
└── hotfix/*
```

For a two-person team, work on feature branches off `develop` (for example, `feature/scanner`, `feature/payment`) and merge into `develop` through pull requests. Merge `develop` into `main` only when you've completed a tested milestone. This minimizes merge conflicts while allowing both of you to work in parallel.
