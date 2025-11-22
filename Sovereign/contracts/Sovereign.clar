;; Sovereign - Bitcoin-Backed Autonomous Governance Framework on Stacks
;; A smart contract for decentralized community governance with proposal voting and treasury management

;; Constants
(define-constant SOVEREIGN-OWNER tx-sender)
(define-constant VOTING-PERIOD u1008) ;; ~7 days in blocks
(define-constant MIN-GOVERNANCE-STAKE u1000000) ;; Minimum tokens to create resolution
(define-constant ERR-FORBIDDEN (err u100))
(define-constant ERR-INVALID-RESOLUTION (err u101))
(define-constant ERR-VOTING-CONCLUDED (err u102))
(define-constant ERR-VOTER-ALREADY-VOTED (err u103))
(define-constant ERR-INSUFFICIENT-STAKE (err u104))
(define-constant ERR-INVALID-RESOLUTION-TYPE (err u105))

;; Data Maps
(define-map community-resolutions
  { resolution-id: uint }
  {
    submitter: principal,
    resolution-subject: (string-ascii 256),
    resolution-details: (string-ascii 1024),
    affirmative-votes: uint,
    negative-votes: uint,
    creation-block: uint,
    expiration-block: uint,
    outcome: (string-ascii 16),
    resolution-category: (string-ascii 32),
    auxiliary-data: (optional (buff 256))
  }
)

(define-map voter-activity
  { resolution-id: uint, voter: principal }
  { voter-position: (string-ascii 8), voter-stake-power: uint }
)

(define-map member-holdings
  { member: principal }
  { staked-tokens: uint, stake-start-block: uint }
)

(define-map community-treasury
  { account: principal }
  { reserves: uint }
)

;; Data Variables
(define-data-var resolution-counter uint u0)
(define-data-var total-community-stake uint u0)

;; Get next resolution ID
(define-private (get-next-resolution-id)
  (let ((counter (var-get resolution-counter)))
    (var-set resolution-counter (+ counter u1))
    counter
  )
)

;; Submit a new community resolution
(define-public (submit-resolution (subject (string-ascii 256)) (details (string-ascii 1024)) (category (string-ascii 32)))
  (let (
    (submitter-stake (default-to u0 (get staked-tokens (map-get? member-holdings { member: tx-sender }))))
    (res-id (get-next-resolution-id))
    (expiration (+ burn-block-height VOTING-PERIOD))
  )
    (asserts! (>= submitter-stake MIN-GOVERNANCE-STAKE) ERR-INSUFFICIENT-STAKE)
    (asserts! (or (is-eq category "allocation") (is-eq category "governance-rule") (is-eq category "system-enhancement")) ERR-INVALID-RESOLUTION-TYPE)
    (map-insert community-resolutions
      { resolution-id: res-id }
      {
        submitter: tx-sender,
        resolution-subject: subject,
        resolution-details: details,
        affirmative-votes: u0,
        negative-votes: u0,
        creation-block: burn-block-height,
        expiration-block: expiration,
        outcome: "active",
        resolution-category: category,
        auxiliary-data: none
      }
    )
    (ok res-id)
  )
)

;; Deposit tokens to participate in governance
(define-public (deposit-governance-stake (amount uint))
  (let ((current-holdings (default-to u0 (get staked-tokens (map-get? member-holdings { member: tx-sender })))))
    (try! (stx-transfer? amount tx-sender (as-contract tx-sender)))
    (map-set member-holdings
      { member: tx-sender }
      { staked-tokens: (+ current-holdings amount), stake-start-block: burn-block-height }
    )
    (var-set total-community-stake (+ (var-get total-community-stake) amount))
    (ok true)
  )
)

;; Cast a vote on an active resolution
(define-public (cast-resolution-vote (resolution-id uint) (position (string-ascii 8)))
  (let (
    (resolution (unwrap! (map-get? community-resolutions { resolution-id: resolution-id }) ERR-INVALID-RESOLUTION))
    (member-stake (default-to u0 (get staked-tokens (map-get? member-holdings { member: tx-sender }))))
    (existing-voter-record (map-get? voter-activity { resolution-id: resolution-id, voter: tx-sender }))
  )
    (asserts! (is-eq (get outcome resolution) "active") ERR-VOTING-CONCLUDED)
    (asserts! (< burn-block-height (get expiration-block resolution)) ERR-VOTING-CONCLUDED)
    (asserts! (is-none existing-voter-record) ERR-VOTER-ALREADY-VOTED)
    (asserts! (> member-stake u0) ERR-INSUFFICIENT-STAKE)
    (asserts! (or (is-eq position "affirm") (is-eq position "negate")) ERR-INVALID-RESOLUTION)
    
    (if (is-eq position "affirm")
      (map-set community-resolutions
        { resolution-id: resolution-id }
        (merge resolution { affirmative-votes: (+ (get affirmative-votes resolution) member-stake) })
      )
      (map-set community-resolutions
        { resolution-id: resolution-id }
        (merge resolution { negative-votes: (+ (get negative-votes resolution) member-stake) })
      )
    )
    
    (map-insert voter-activity
      { resolution-id: resolution-id, voter: tx-sender }
      { voter-position: position, voter-stake-power: member-stake }
    )
    (ok true)
  )
)

;; Conclude voting and determine resolution outcome
(define-public (conclude-resolution-voting (resolution-id uint))
  (let ((resolution (unwrap! (map-get? community-resolutions { resolution-id: resolution-id }) ERR-INVALID-RESOLUTION)))
    (asserts! (>= burn-block-height (get expiration-block resolution)) ERR-VOTING-CONCLUDED)
    (asserts! (is-eq (get outcome resolution) "active") ERR-INVALID-RESOLUTION)
    
    (if (> (get affirmative-votes resolution) (get negative-votes resolution))
      (map-set community-resolutions
        { resolution-id: resolution-id }
        (merge resolution { outcome: "adopted" })
      )
      (map-set community-resolutions
        { resolution-id: resolution-id }
        (merge resolution { outcome: "declined" })
      )
    )
    (ok true)
  )
)

;; Withdraw governance tokens
(define-public (withdraw-governance-stake (amount uint))
  (let ((holdings (unwrap! (map-get? member-holdings { member: tx-sender }) ERR-INSUFFICIENT-STAKE)))
    (asserts! (>= (get staked-tokens holdings) amount) ERR-INSUFFICIENT-STAKE)
    (try! (stx-transfer? amount (as-contract tx-sender) tx-sender))
    (map-set member-holdings
      { member: tx-sender }
      { staked-tokens: (- (get staked-tokens holdings) amount), stake-start-block: (get stake-start-block holdings) }
    )
    (var-set total-community-stake (- (var-get total-community-stake) amount))
    (ok true)
  )
)

;; Read-only functions
(define-read-only (query-resolution (resolution-id uint))
  (map-get? community-resolutions { resolution-id: resolution-id })
)

(define-read-only (query-voter-activity (resolution-id uint) (voter principal))
  (map-get? voter-activity { resolution-id: resolution-id, voter: voter })
)

(define-read-only (query-member-holdings (member principal))
  (map-get? member-holdings { member: member })
)

(define-read-only (query-total-staked-tokens)
  (var-get total-community-stake)
)

(define-read-only (query-resolution-count)
  (var-get resolution-counter)
)