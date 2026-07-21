# SelfCart Frontend Specification Document (FSD)

**Project:** SelfCart
**Version:** 1.0 (Production Ready MVP)
**Author:** Senior UI/UX Designer & Frontend Architect

---

# 1. Design Philosophy

SelfCart is **not** a banking app.

It is **not** an e-commerce app.

It is **not** a blockchain app.

It is a **premium retail shopping experience** where blockchain operates invisibly in the background to provide trusted receipt verification. The interface should feel simple, fast, and familiar while supporting the core journey of scanning products, paying with UPI, and receiving a tamper-proof receipt. 

Design Principles:

* Minimal
* Premium
* Trustworthy
* Fast
* Human
* Calm
* Zero visual clutter

---

# 2. Brand Personality

SelfCart should feel like a combination of

* Apple
* Linear
* Stripe
* Notion
* Arc Browser

Keywords

```
Minimal

Elegant

Premium

Modern

Fast

Trustworthy

Accessible
```

---

# 3. Design Language

Theme

Dark-first

Rounded corners

Soft shadows

Glass blur (minimal)

Large typography

Smooth animations

High contrast

---

# 4. Color Palette

## Primary

```
Primary Blue

#3B82F6
```

Used for

Buttons

Links

Highlights

---

## Accent

```
Emerald

#10B981
```

Used for

Success

Verified

Completed

---

## Background

```
#09090B
```

---

## Secondary Background

```
#111827
```

---

## Surface

```
#18181B
```

---

## Card

```
#20232A
```

---

## Border

```
#2E2E36
```

---

## Text Primary

```
#FFFFFF
```

---

## Text Secondary

```
#A1A1AA
```

---

## Error

```
#EF4444
```

---

## Warning

```
#F59E0B
```

---

## Success

```
#22C55E
```

---

## QR Verification

Green

```
#16A34A
```

---

Red

```
#DC2626
```

---

# 5. Typography

Primary Font

```
Inter
```

Reason

Modern

Readable

Excellent on mobile

---

Display Font

```
Space Grotesk
```

For

Landing Page

Large Headings

---

Weights

```
400

500

600

700

800
```

---

Sizes

```
H1

40

H2

32

H3

24

Body

16

Caption

14

Small

12
```

---

# 6. Spacing System

```
4

8

12

16

20

24

32

40

48

64
```

Never use arbitrary spacing.

---

# 7. Border Radius

Buttons

```
14
```

Cards

```
18
```

Inputs

```
12
```

Modal

```
24
```

Images

```
16
```

---

# 8. Elevation

Cards

```
0 8 24 rgba(0,0,0,.25)
```

Buttons

```
0 6 16 rgba(59,130,246,.3)
```

---

# 9. Grid

Mobile

```
12px margin
```

Tablet

```
24px
```

Desktop

```
48px
```

---

# 10. Buttons

## Primary

Background

Blue

White Text

Height

56px

Radius

14

Shadow

Yes

States

Normal

Pressed

Loading

Disabled

---

## Secondary

Transparent

Border

Gray

Text

White

---

## Success

Green

White text

---

## Danger

Red

White

---

# 11. Input Fields

Height

56

Radius

12

Border

Gray

Focus

Blue border

Label

Always visible

Helper Text

Below input

Error

Red border

---

# 12. Cards

Padding

20

Radius

18

Dark Surface

Soft Border

No heavy shadow

---

# 13. Bottom Navigation

Five tabs

```
Home

Scan

History

Profile

Settings
```

Center button

Scan

Large FAB

Blue

---

# 14. Product Card

Contains

Image

Name

Price

Quantity

Add Button

Shadow

Minimal

---

# 15. Cart

Sticky Bottom

```
Total

Checkout Button
```

---

# 16. QR Screen

Large QR

Centered

Receipt Number

Verified Badge

Download

Share

---

# 17. Exit Verification Screen

Green

Large Tick

```
Verified
```

---

Failure

Red

Cross

Reason

---

# 18. Animation

Use

Flutter Animation

Duration

```
200ms
```

Transitions

Fade

Slide

Scale

Never bounce.

---

# 19. Icons

Package

```
lucide_icons
```

or

```
HeroIcons
```

No mixed icon libraries.

---

# 20. Illustrations

Style

Minimal

Flat

3D gradients

No cartoons

---

# 21. Responsive Rules

Mobile First

Breakpoints

```
360

480

768

1024

1440
```

---

# 22. API Architecture

```text
Flutter

↓

Repository

↓

Service

↓

Dio

↓

Backend

↓

MongoDB
```

---

# 23. API Base URL

Development

```
http://localhost:5000/api
```

Production

```
https://api.selfcart.com/api
```

---

# 24. Authentication APIs

## Signup

POST

```
/auth/signup
```

Request

```json
{
  "name":"Pushkar",
  "email":"pushkar@email.com",
  "password":"******"
}
```

Response

```json
{
  "token":"",
  "user":{}
}
```

---

## Login

POST

```
/auth/login
```

Response

```json
{
  "token":"",
  "refreshToken":"",
  "user":{}
}
```

---

## Refresh Token

POST

```
/auth/refresh
```

---

# 25. Product APIs

Get Products

```
GET

/products
```

---

Product Detail

```
GET

/products/:id
```

---

Search

```
GET

/products/search?q=
```

---

# 26. Cart APIs

```
POST

/cart/add
```

---

```
PUT

/cart/update
```

---

```
DELETE

/cart/remove
```

---

```
GET

/cart
```

---

# 27. Payment APIs

Create Payment

```
POST

/payment/create
```

Body

```json
{
    "amount":550,
    "storeId":""
}
```

Response

```json
{
    "upiIntent":"",
    "paymentId":""
}
```

After the payment provider confirms success, the backend should generate the receipt and begin the blockchain verification flow. 

---

Payment Callback

```
POST

/payment/webhook
```

Backend Only

---

# 28. Receipt APIs

```
POST

/receipt/generate
```

---

```
GET

/receipt/:id
```

---

```
GET

/receipt/history
```

---

# 29. Blockchain APIs

Verify Receipt

```
POST

/blockchain/verify
```

Response

```json
{
    "verified":true,
    "transactionHash":"..."
}
```

---

Hash Receipt

```
POST

/blockchain/hash
```

---

# 30. QR APIs

Generate

```
POST

/qr/generate
```

---

Verify

```
POST

/qr/verify
```

---

# 31. Exit APIs

```
POST

/exit/check
```

Response

```json
{
    "status":"verified",
    "receipt":"..."
}
```

---

# 32. Third-Party Services

## MongoDB Atlas

Purpose

Database

Stores

* Users
* Products
* Stores
* Receipts
* Transactions

No direct frontend access.

Backend only.

---

## Stellar Soroban

Purpose

Receipt verification

Stores

Receipt Hash

Returns

Transaction Hash

The frontend should never interact with Soroban directly. It should call your backend, which writes the receipt hash after payment and returns the verification details. 

---

## Cloudinary

Purpose

Store Images

Used for

Store logos

Product images

Profile images

Frontend upload flow:

1. Request signed upload details from backend.
2. Upload image to Cloudinary.
3. Save returned image URL through backend.

---

## Google Maps (Optional)

Purpose

Store locations

Maps

Directions

Nearby Stores

Frontend calls:

* Place search
* Map rendering

---

## Firebase Cloud Messaging (FCM)

Purpose

Push notifications

Events:

* Payment completed
* Receipt ready
* Verification updates
* Promotional notifications (future)

---

## Sentry

Purpose

Crash reporting

Capture:

* App crashes
* Unhandled exceptions
* Network failures

---

## UPI Payment Flow

The frontend launches a UPI intent (or your chosen provider's flow) using the payment information returned by the backend.

Typical flow:

1. `POST /payment/create`
2. Receive payment reference / UPI intent
3. Launch UPI app
4. Payment provider confirms payment to backend
5. Backend generates receipt
6. Backend anchors receipt hash on Stellar
7. Frontend polls or receives confirmation
8. Display QR code

---

# 33. Network Layer Standards

* Use `Dio` with a single shared client.
* Attach JWT automatically via interceptor.
* Retry idempotent requests (e.g., product fetch) up to two times.
* Do **not** retry payment creation automatically.
* Standardize error models for all APIs.

---

# 34. Loading & Empty States

Every screen should define:

* Loading skeleton
* Empty state
* Error state
* Retry action

Never show a blank screen.

---

# 35. Accessibility

* Minimum touch target: **48 × 48 px**
* WCAG AA color contrast
* Dynamic text support
* Screen reader labels for all actionable controls
* Do not rely on color alone for status (e.g., pair green with a check icon)

---

# 36. Frontend Engineering Standards

* Feature-first folder structure
* Reusable components
* No business logic inside widgets
* Repository pattern for data access
* Riverpod for state management
* Consistent theming through a centralized design system
* Shared API models generated or maintained consistently

---

# Final UX Principle

Every screen should reinforce the same promise:

> **Scan → Pay → Walk Out**

If a design element does not make that journey faster, clearer, or more trustworthy, it should not be part of the MVP. This keeps the interface aligned with the core SelfCart experience described in your product vision. 
