;; Housing Allocation Manager Smart Contract
;; Manages affordable housing lottery with eligibility verification and fair selection

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-not-eligible (err u103))
(define-constant err-invalid-params (err u104))
(define-constant err-unit-unavailable (err u105))
(define-constant err-lottery-not-active (err u106))
(define-constant err-already-allocated (err u107))

;; Data Variables
(define-data-var total-applicants uint u0)
(define-data-var total-units uint u0)
(define-data-var lottery-active bool false)
(define-data-var current-lottery-id uint u0)
(define-data-var income-threshold uint u50000) ;; Annual income threshold in cents
(define-data-var waitlist-count uint u0)

;; Data Maps

;; Applicant Information
(define-map applicants
  principal
  {
    applicant-id: uint,
    annual-income: uint,
    household-size: uint,
    registration-date: uint,
    is-eligible: bool,
    eligibility-score: uint,
    has-previous-assistance: bool,
    residency-verified: bool,
    application-status: (string-ascii 20)
  }
)

;; Housing Units
(define-map housing-units
  uint
  {
    unit-address: (string-ascii 100),
    bedrooms: uint,
    monthly-rent: uint,
    is-available: bool,
    allocated-to: (optional principal),
    allocation-date: uint,
    unit-type: (string-ascii 20),
    location: (string-ascii 50)
  }
)

;; Lottery Draws
(define-map lottery-draws
  uint
  {
    draw-date: uint,
    total-participants: uint,
    winners-selected: uint,
    draw-seed: uint,
    status: (string-ascii 20)
  }
)

;; Lottery Participants
(define-map lottery-participants
  { lottery-id: uint, participant: principal }
  {
    entry-number: uint,
    priority-tier: uint,
    entry-timestamp: uint,
    is-winner: bool,
    unit-assigned: (optional uint)
  }
)

(define-map lottery-entry-count uint uint)

;; Waitlist
(define-map waitlist
  principal
  {
    position: uint,
    added-date: uint,
    priority-score: uint,
    expiration-date: uint,
    contact-info: (string-ascii 50),
    status: (string-ascii 20)
  }
)

;; Allocation History
(define-map allocation-history
  uint
  {
    unit-id: uint,
    applicant: principal,
    allocation-date: uint,
    lottery-id: uint,
    notes: (string-ascii 100)
  }
)

(define-data-var allocation-counter uint u0)

;; Read-Only Functions

(define-read-only (get-applicant-info (applicant principal))
  (ok (map-get? applicants applicant))
)

(define-read-only (get-housing-unit (unit-id uint))
  (ok (map-get? housing-units unit-id))
)

(define-read-only (get-lottery-draw (lottery-id uint))
  (ok (map-get? lottery-draws lottery-id))
)

(define-read-only (get-lottery-participant (lottery-id uint) (participant principal))
  (ok (map-get? lottery-participants { lottery-id: lottery-id, participant: participant }))
)

(define-read-only (get-waitlist-info (applicant principal))
  (ok (map-get? waitlist applicant))
)

(define-read-only (get-allocation-record (allocation-id uint))
  (ok (map-get? allocation-history allocation-id))
)

(define-read-only (get-total-applicants)
  (ok (var-get total-applicants))
)

(define-read-only (get-total-units)
  (ok (var-get total-units))
)

(define-read-only (is-lottery-active)
  (ok (var-get lottery-active))
)

(define-read-only (get-income-threshold)
  (ok (var-get income-threshold))
)

(define-read-only (get-waitlist-count)
  (ok (var-get waitlist-count))
)

;; Public Functions

;; Register Applicant
(define-public (register-applicant 
    (annual-income uint)
    (household-size uint)
    (has-previous-assistance bool)
    (residency-verified bool)
  )
  (let
    (
      (applicant-id (+ (var-get total-applicants) u1))
      (is-eligible (and 
        (<= annual-income (var-get income-threshold))
        (> household-size u0)
        residency-verified
      ))
      (eligibility-score (calculate-eligibility-score annual-income household-size has-previous-assistance))
    )
    (asserts! (is-none (map-get? applicants tx-sender)) err-already-exists)
    (asserts! (> household-size u0) err-invalid-params)
    
    (map-set applicants tx-sender {
      applicant-id: applicant-id,
      annual-income: annual-income,
      household-size: household-size,
      registration-date: block-height,
      is-eligible: is-eligible,
      eligibility-score: eligibility-score,
      has-previous-assistance: has-previous-assistance,
      residency-verified: residency-verified,
      application-status: "registered"
    })
    
    (var-set total-applicants applicant-id)
    (ok applicant-id)
  )
)

;; Helper function to calculate eligibility score
(define-private (calculate-eligibility-score (income uint) (household-size uint) (previous-assistance bool))
  (let
    (
      (income-score (if (<= income u30000) u40 (if (<= income u40000) u30 u20)))
      (household-score (* household-size u10))
      (assistance-penalty (if previous-assistance u10 u0))
    )
    (- (+ income-score household-score) assistance-penalty)
  )
)

;; Add Housing Unit
(define-public (add-housing-unit
    (unit-address (string-ascii 100))
    (bedrooms uint)
    (monthly-rent uint)
    (unit-type (string-ascii 20))
    (location (string-ascii 50))
  )
  (let
    (
      (unit-id (+ (var-get total-units) u1))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    
    (map-set housing-units unit-id {
      unit-address: unit-address,
      bedrooms: bedrooms,
      monthly-rent: monthly-rent,
      is-available: true,
      allocated-to: none,
      allocation-date: u0,
      unit-type: unit-type,
      location: location
    })
    
    (var-set total-units unit-id)
    (ok unit-id)
  )
)

;; Start Lottery
(define-public (start-lottery)
  (let
    (
      (lottery-id (+ (var-get current-lottery-id) u1))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (not (var-get lottery-active)) err-already-exists)
    
    (map-set lottery-draws lottery-id {
      draw-date: block-height,
      total-participants: u0,
      winners-selected: u0,
      draw-seed: block-height,
      status: "active"
    })
    
    (var-set lottery-active true)
    (var-set current-lottery-id lottery-id)
    (ok lottery-id)
  )
)

;; Enter Lottery
(define-public (enter-lottery (priority-tier uint))
  (let
    (
      (applicant-data (unwrap! (map-get? applicants tx-sender) err-not-found))
      (lottery-id (var-get current-lottery-id))
      (entry-count (default-to u0 (map-get? lottery-entry-count lottery-id)))
      (new-entry-number (+ entry-count u1))
    )
    (asserts! (var-get lottery-active) err-lottery-not-active)
    (asserts! (get is-eligible applicant-data) err-not-eligible)
    (asserts! (is-none (map-get? lottery-participants { lottery-id: lottery-id, participant: tx-sender })) err-already-exists)
    
    (map-set lottery-participants
      { lottery-id: lottery-id, participant: tx-sender }
      {
        entry-number: new-entry-number,
        priority-tier: priority-tier,
        entry-timestamp: block-height,
        is-winner: false,
        unit-assigned: none
      }
    )
    
    (map-set lottery-entry-count lottery-id new-entry-number)
    
    ;; Update lottery draw
    (let
      (
        (lottery-data (unwrap! (map-get? lottery-draws lottery-id) err-not-found))
      )
      (map-set lottery-draws lottery-id
        (merge lottery-data {
          total-participants: (+ (get total-participants lottery-data) u1)
        })
      )
    )
    
    (ok new-entry-number)
  )
)

;; Conduct Lottery Draw
(define-public (conduct-draw (winner principal) (unit-id uint))
  (let
    (
      (lottery-id (var-get current-lottery-id))
      (participant-data (unwrap! (map-get? lottery-participants { lottery-id: lottery-id, participant: winner }) err-not-found))
      (unit-data (unwrap! (map-get? housing-units unit-id) err-not-found))
      (lottery-data (unwrap! (map-get? lottery-draws lottery-id) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (var-get lottery-active) err-lottery-not-active)
    (asserts! (get is-available unit-data) err-unit-unavailable)
    
    ;; Mark participant as winner
    (map-set lottery-participants
      { lottery-id: lottery-id, participant: winner }
      (merge participant-data {
        is-winner: true,
        unit-assigned: (some unit-id)
      })
    )
    
    ;; Allocate unit
    (map-set housing-units unit-id
      (merge unit-data {
        is-available: false,
        allocated-to: (some winner),
        allocation-date: block-height
      })
    )
    
    ;; Update lottery stats
    (map-set lottery-draws lottery-id
      (merge lottery-data {
        winners-selected: (+ (get winners-selected lottery-data) u1)
      })
    )
    
    ;; Record allocation
    (let
      (
        (allocation-id (+ (var-get allocation-counter) u1))
      )
      (map-set allocation-history allocation-id {
        unit-id: unit-id,
        applicant: winner,
        allocation-date: block-height,
        lottery-id: lottery-id,
        notes: "Lottery winner allocation"
      })
      (var-set allocation-counter allocation-id)
    )
    
    ;; Update applicant status
    (let
      (
        (applicant-data (unwrap! (map-get? applicants winner) err-not-found))
      )
      (map-set applicants winner
        (merge applicant-data {
          application-status: "allocated"
        })
      )
    )
    
    (ok true)
  )
)

;; End Lottery
(define-public (end-lottery)
  (let
    (
      (lottery-id (var-get current-lottery-id))
      (lottery-data (unwrap! (map-get? lottery-draws lottery-id) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (var-get lottery-active) err-lottery-not-active)
    
    (map-set lottery-draws lottery-id
      (merge lottery-data {
        status: "completed"
      })
    )
    
    (var-set lottery-active false)
    (ok true)
  )
)

;; Add to Waitlist
(define-public (add-to-waitlist (contact-info (string-ascii 50)))
  (let
    (
      (applicant-data (unwrap! (map-get? applicants tx-sender) err-not-found))
      (position (+ (var-get waitlist-count) u1))
      (expiration (+ block-height u52560)) ;; Approximately 1 year
    )
    (asserts! (get is-eligible applicant-data) err-not-eligible)
    (asserts! (is-none (map-get? waitlist tx-sender)) err-already-exists)
    
    (map-set waitlist tx-sender {
      position: position,
      added-date: block-height,
      priority-score: (get eligibility-score applicant-data),
      expiration-date: expiration,
      contact-info: contact-info,
      status: "active"
    })
    
    (var-set waitlist-count position)
    (ok position)
  )
)

;; Update Waitlist Position
(define-public (update-waitlist-position (applicant principal) (new-position uint))
  (let
    (
      (waitlist-data (unwrap! (map-get? waitlist applicant) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    
    (map-set waitlist applicant
      (merge waitlist-data {
        position: new-position
      })
    )
    
    (ok true)
  )
)

;; Remove from Waitlist
(define-public (remove-from-waitlist)
  (let
    (
      (waitlist-data (unwrap! (map-get? waitlist tx-sender) err-not-found))
    )
    (map-set waitlist tx-sender
      (merge waitlist-data {
        status: "removed"
      })
    )
    
    (ok true)
  )
)

;; Update Eligibility Status
(define-public (update-eligibility (applicant principal) (is-eligible bool))
  (let
    (
      (applicant-data (unwrap! (map-get? applicants applicant) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    
    (map-set applicants applicant
      (merge applicant-data {
        is-eligible: is-eligible
      })
    )
    
    (ok true)
  )
)

;; Update Income Threshold
(define-public (set-income-threshold (new-threshold uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (var-set income-threshold new-threshold)
    (ok true)
  )
)

;; Deallocate Unit (for reallocation)
(define-public (deallocate-unit (unit-id uint))
  (let
    (
      (unit-data (unwrap! (map-get? housing-units unit-id) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    
    (map-set housing-units unit-id
      (merge unit-data {
        is-available: true,
        allocated-to: none,
        allocation-date: u0
      })
    )
    
    (ok true)
  )
)


;; title: housing-allocation-manager
;; version:
;; summary:
;; description:

;; traits
;;

;; token definitions
;;

;; constants
;;

;; data vars
;;

;; data maps
;;

;; public functions
;;

;; read only functions
;;

;; private functions
;;

