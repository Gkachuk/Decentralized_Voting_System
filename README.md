

# Decentralized Voting System

A blockchain-based voting platform offering transparent elections, secure voter verification, and privacy-preserving ballot storage.

## Key Features

* **Election Management** — Create public, private, or organizational elections with custom start/end blocks, voting methods, and candidate limits.
* **Voter Registry** — Admin-controlled registration with verification, categories, and reputation scoring.
* **Candidate Profiles** — Store names, descriptions, platforms, and qualification status.
* **Private Voting** — Store vote hashes instead of plain ballots to protect voter identity.
* **Result Publication** — Publish winner, turnout, and verifiable result hashes.

## Core Data

* **Elections** — Metadata, type, method, status, votes.
* **Candidates** — Details, platform, vote count.
* **Voter Registry** — Verification, category, participation history.
* **Vote Records** — Timestamps, hashes, verification flags.
* **Results** — Winner ID, valid votes, turnout %.

## Functions

* `create-election` — Create a new election.
* `register-voter` — Admin-only voter registration.
* `get-election-details` — View election info.
* `get-candidate-info` — View candidate info.
* `has-voted` — Check if a voter has voted.
* `is-registered-voter` — Verify voter registration.

## Error Codes

`u300` Unauthorized | `u301` Election not found | `u302` Voting closed | `u303` Already voted | `u304` Invalid candidate | `u305` Invalid voter | `u306` Election active
