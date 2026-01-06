# BNS Lease Renewal Contract

## Overview
This Clarity contract stores and renews leases identified by `(subdomain, parent)` pairs. It enforces name and duration constraints, charges a renewal fee, and updates lease expiration when a valid renewal is performed.

## Constants
- Error codes: `ERR-NOT-FOUND`, `ERR-NOT-LESSEE`, `ERR-INVALID-NAME`, `ERR-EXPIRED`, `ERR-DURATION`, `ERR-UNAUTHORIZED`.
- Renewal parameters: `MIN-RENEWAL-BLOCKS`, `MAX-RENEWAL-BLOCKS`, `GRACE-PERIOD-BLOCKS`, `PRICE-PER-BLOCK`.

## Data
- `contract-owner`: `principal` stored as a data var, initialized to `tx-sender`.
- `leases` map:
  - Key: `{ subdomain: (buff 48), parent: (buff 48) }`
  - Value: `{ lessee: principal, expires: uint }`

## Public Functions
- `renew-lease(subdomain, parent, duration)`
  - Validates names and duration.
  - Loads the lease by `(subdomain, parent)`.
  - Requires caller to be the current `lessee` and the lease to be within the grace period.
  - Transfers `duration * PRICE-PER-BLOCK` from caller to `contract-owner`.
  - Updates `expires` to `max(stacks-block-height, expires) + duration`.
  - Prints a `renew` event and returns the new expiration.

## Read-Only Functions
- `get-lease(subdomain, parent)` returns the lease entry if present.
- `get-renewal-price(duration)` returns the renewal price or `ERR-DURATION`.

## Private Functions
- `is-valid-name(name)` checks that `name` length is at least 1.
- `is-valid-duration(duration)` enforces min/max renewal bounds.
