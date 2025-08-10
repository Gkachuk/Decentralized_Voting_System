;; Decentralized Voting System
;; Transparent and secure voting platform with privacy protection

;; Constants
(define-constant ELECTION_ADMIN tx-sender)
(define-constant ERR_UNAUTHORIZED_ACCESS (err u300))
(define-constant ERR_ELECTION_NOT_FOUND (err u301))
(define-constant ERR_VOTING_CLOSED (err u302))
(define-constant ERR_ALREADY_VOTED (err u303))
(define-constant ERR_INVALID_CANDIDATE (err u304))
(define-constant ERR_INVALID_VOTER (err u305))
(define-constant ERR_ELECTION_ACTIVE (err u306))

;; Private Validation Helpers
(define-private (is-valid-principal (addr principal))
  (not (is-eq addr 'SP000000000000000000002Q6VF78))
)

(define-private (is-valid-description (desc (string-ascii 400)))
  (and (> (len desc) u0) (<= (len desc) u400))
)

;; Data Variables
(define-data-var next-election-id uint u1)
(define-data-var next-candidate-id uint u1)
(define-data-var minimum-voting-age uint u18)

;; Data Maps
(define-map elections
  { election-id: uint }
  {
    organizer: principal,
    election-title: (string-ascii 200),
    description: (string-ascii 400),
    start-block: uint,
    end-block: uint,
    election-type: uint, ;; 1=public, 2=private, 3=organizational
    voting-method: uint, ;; 1=single-choice, 2=multiple-choice, 3=ranked
    max-candidates: uint,
    total-votes: uint,
    is-active: bool,
    results-published: bool
  }
)

(define-map candidates
  { election-id: uint, candidate-id: uint }
  {
    candidate-name: (string-ascii 100),
    candidate-description: (string-ascii 300),
    platform-summary: (string-ascii 500),
    registration-block: uint,
    vote-count: uint,
    is-qualified: bool
  }
)

(define-map voter-registry
  { voter: principal }
  {
    voter-name: (string-ascii 100),
    registration-date: uint,
    voter-category: uint, ;; 1=citizen, 2=member, 3=stakeholder
    verification-status: bool,
    total-elections-participated: uint,
    reputation-score: uint
  }
)

(define-map vote-records
  { election-id: uint, voter: principal }
  {
    vote-timestamp: uint,
    vote-hash: (string-ascii 64), ;; Privacy-preserving hash
    is-verified: bool
  }
)

(define-map election-results
  { election-id: uint }
  {
    winner-candidate-id: uint,
    total-valid-votes: uint,
    voter-turnout-percentage: uint,
    result-timestamp: uint,
    result-hash: (string-ascii 64)
  }
)

;; Election Management
(define-public (create-election
  (election-title (string-ascii 200))
  (description (string-ascii 400))
  (start-block uint)
  (end-block uint)
  (election-type uint)
  (voting-method uint)
  (max-candidates uint))
  (let ((election-id (var-get next-election-id)))
    (asserts! (> (len election-title) u0) ERR_INVALID_CANDIDATE)
    (asserts! (is-valid-description description) ERR_INVALID_CANDIDATE)
    (asserts! (> end-block start-block) ERR_INVALID_CANDIDATE)
    (asserts! (and (>= election-type u1) (<= election-type u3)) ERR_INVALID_CANDIDATE)
    (asserts! (and (>= voting-method u1) (<= voting-method u3)) ERR_INVALID_CANDIDATE)
    (asserts! (> max-candidates u0) ERR_INVALID_CANDIDATE)
    
    (map-set elections
      { election-id: election-id }
      {
        organizer: tx-sender,
        election-title: election-title,
        description: description,
        start-block: start-block,
        end-block: end-block,
        election-type: election-type,
        voting-method: voting-method,
        max-candidates: max-candidates,
        total-votes: u0,
        is-active: true,
        results-published: false
      }
    )
    
    (var-set next-election-id (+ election-id u1))
    (ok election-id)
  )
)

(define-public (register-voter
  (voter principal)
  (voter-name (string-ascii 100))
  (voter-category uint))
  (let (
          (validated-voter (begin
                              (asserts! (is-valid-principal voter) ERR_INVALID_VOTER)
                              voter
                            ))
        )
      (begin
        (asserts! (is-eq tx-sender ELECTION_ADMIN) ERR_UNAUTHORIZED_ACCESS)
        (asserts! (> (len voter-name) u0) ERR_INVALID_VOTER)
        (asserts! (and (>= voter-category u1) (<= voter-category u3)) ERR_INVALID_VOTER)
        
        (map-set voter-registry
          { voter: validated-voter }
          {
            voter-name: voter-name,
            registration-date: stacks-block-height,
            voter-category: voter-category,
            verification-status: true,
            total-elections-participated: u0,
            reputation-score: u100
          }
        )
        (ok true)
      )
    )
  )

;; Query Functions
(define-read-only (get-election-details (election-id uint))
  (map-get? elections { election-id: election-id })
)

(define-read-only (get-candidate-info (election-id uint) (candidate-id uint))
  (map-get? candidates { election-id: election-id, candidate-id: candidate-id })
)

(define-read-only (has-voted (election-id uint) (voter principal))
  (is-some (map-get? vote-records { election-id: election-id, voter: voter }))
)

(define-read-only (is-registered-voter (voter principal))
  (match (map-get? voter-registry { voter: voter })
    voter-data (get verification-status voter-data)
    false
  )
)
