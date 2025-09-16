;; Decentralized Smart Parking Management System Smart Contract
;;
;; A comprehensive blockchain-based parking spot management platform enabling 
;; real-time reservations, automated payments, and decentralized ownership of parking spaces

;; Contract administration
(define-constant contract-administrator tx-sender)

;; Error constants
(define-constant ERR-UNAUTHORIZED-ACCESS (err u100))
(define-constant ERR-PARKING-SPOT-NOT-FOUND (err u101))
(define-constant ERR-PARKING-SPOT-ALREADY-OCCUPIED (err u102))
(define-constant ERR-PARKING-SPOT-NOT-CURRENTLY-OCCUPIED (err u103))
(define-constant ERR-INVALID-PAYMENT-AMOUNT (err u104))
(define-constant ERR-RESERVATION-ALREADY-EXISTS (err u105))
(define-constant ERR-RESERVATION-DOES-NOT-EXIST (err u106))
(define-constant ERR-RESERVATION-TIME-EXPIRED (err u107))
(define-constant ERR-INSUFFICIENT-USER-BALANCE (err u108))
(define-constant ERR-INVALID-TIME-PARAMETERS (err u109))
(define-constant ERR-PARKING-SPOT-DISABLED (err u110))
(define-constant ERR-CHECKOUT-ALREADY-COMPLETED (err u111))
(define-constant ERR-INVALID-SPOT-TYPE-SPECIFIED (err u112))
(define-constant ERR-INVALID-INPUT-PARAMETERS (err u113))

;; Parking spot categorization constants
(define-constant regular-parking-spot u1)
(define-constant handicap-accessible-spot u2)
(define-constant electric-vehicle-charging-spot u3)
(define-constant vip-premium-parking-spot u4)

;; System configuration variables
(define-data-var next-available-spot-identifier uint u1)
(define-data-var next-available-reservation-identifier uint u1)
(define-data-var next-available-session-identifier uint u1)
(define-data-var total-contract-balance uint u0)
(define-data-var standard-hourly-parking-rate uint u1000000)
(define-data-var overtime-penalty-rate-per-hour uint u500000)
(define-data-var maximum-reservation-duration-seconds uint u86400)

;; Core data structures for parking spot management
(define-map registered-parking-spots
  { spot-identifier: uint }
  {
    spot-owner-address: principal,
    physical-location-description: (string-ascii 100),
    parking-spot-category: uint,
    hourly-rate-in-microstx: uint,
    currently-occupied-status: bool,
    spot-operational-status: bool,
    current-occupant-address: (optional principal),
    occupancy-start-timestamp: (optional uint),
    active-reservation-identifier: (optional uint)
  }
)

;; Reservation tracking system
(define-map active-parking-reservations
  { reservation-identifier: uint }
  {
    reserving-user-address: principal,
    reserved-spot-identifier: uint,
    reservation-start-timestamp: uint,
    reservation-end-timestamp: uint,
    total-reservation-cost: uint,
    reservation-active-status: bool,
    reservation-utilized-status: bool
  }
)

;; User financial management
(define-map user-account-balances
  { user-address: principal }
  { current-balance-microstx: uint }
)

;; Parking session tracking for billing
(define-map completed-parking-sessions
  { session-identifier: uint }
  {
    session-user-address: principal,
    session-spot-identifier: uint,
    session-checkin-timestamp: uint,
    session-checkout-timestamp: (optional uint),
    total-session-cost: uint,
    session-completion-status: bool
  }
)

;; User activity and reputation tracking
(define-map user-parking-statistics
  { user-address: principal }
  {
    total-parking-sessions-completed: uint,
    total-amount-spent-microstx: uint,
    total-penalties-incurred-microstx: uint,
    user-reputation-score: uint
  }
)

;; Parking spot performance analytics
(define-map parking-spot-analytics
  { spot-identifier: uint }
  {
    total-sessions-hosted: uint,
    total-revenue-generated: uint,
    average-session-duration-seconds: uint,
    last-maintenance-timestamp: uint
  }
)

;; Public read-only functions for data access

(define-read-only (get-parking-spot-details (spot-identifier uint))
  (map-get? registered-parking-spots { spot-identifier: spot-identifier })
)

(define-read-only (get-reservation-details (reservation-identifier uint))
  (map-get? active-parking-reservations { reservation-identifier: reservation-identifier })
)

(define-read-only (get-user-account-balance (user-address principal))
  (default-to u0 (get current-balance-microstx (map-get? user-account-balances { user-address: user-address })))
)

(define-read-only (get-current-blockchain-time)
  block-height
)

(define-read-only (calculate-parking-session-cost (spot-identifier uint) (duration-in-seconds uint))
  (match (map-get? registered-parking-spots { spot-identifier: spot-identifier })
    spot-information (let
      (
        (hourly-rate (get hourly-rate-in-microstx spot-information))
        (hours-rounded-up (/ (+ duration-in-seconds u3599) u3600))
      )
      (ok (* hours-rounded-up hourly-rate))
    )
    ERR-PARKING-SPOT-NOT-FOUND
  )
)

(define-read-only (check-spot-availability-for-timeframe (spot-identifier uint) (start-timestamp uint) (end-timestamp uint))
  (match (map-get? registered-parking-spots { spot-identifier: spot-identifier })
    spot-information (and
      (get spot-operational-status spot-information)
      (not (get currently-occupied-status spot-information))
      (is-none (get active-reservation-identifier spot-information))
    )
    false
  )
)

(define-read-only (get-user-parking-history (user-address principal))
  (map-get? user-parking-statistics { user-address: user-address })
)

(define-read-only (get-spot-performance-metrics (spot-identifier uint))
  (map-get? parking-spot-analytics { spot-identifier: spot-identifier })
)

(define-read-only (get-total-contract-funds)
  (var-get total-contract-balance)
)

(define-read-only (get-current-standard-hourly-rate)
  (var-get standard-hourly-parking-rate)
)

(define-read-only (get-current-penalty-rate)
  (var-get overtime-penalty-rate-per-hour)
)

(define-read-only (get-maximum-reservation-duration)
  (var-get maximum-reservation-duration-seconds)
)

;; Private utility functions for validation and calculations

(define-private (validate-spot-identifier (spot-identifier uint))
  (and (> spot-identifier u0) (<= spot-identifier u1000000))
)

(define-private (validate-reservation-identifier (reservation-identifier uint))
  (and (> reservation-identifier u0) (<= reservation-identifier u1000000))
)

(define-private (validate-location-string (location-description (string-ascii 100)))
  (and (> (len location-description) u0) (<= (len location-description) u100))
)

(define-private (validate-spot-category (category-type uint))
  (or (is-eq category-type regular-parking-spot)
      (is-eq category-type handicap-accessible-spot)
      (is-eq category-type electric-vehicle-charging-spot)
      (is-eq category-type vip-premium-parking-spot))
)

(define-private (update-user-activity-statistics (user-address principal) (session-cost uint) (penalty-amount uint))
  (let
    (
      (existing-statistics (default-to 
        { total-parking-sessions-completed: u0, total-amount-spent-microstx: u0, total-penalties-incurred-microstx: u0, user-reputation-score: u100 }
        (map-get? user-parking-statistics { user-address: user-address })
      ))
      (updated-session-count (+ (get total-parking-sessions-completed existing-statistics) u1))
      (updated-total-spent (+ (get total-amount-spent-microstx existing-statistics) session-cost))
      (updated-penalties (+ (get total-penalties-incurred-microstx existing-statistics) penalty-amount))
      (reputation-modifier (if (> penalty-amount u0) u95 u105))
      (calculated-reputation (/ (* (get user-reputation-score existing-statistics) reputation-modifier) u100))
      (final-reputation-score (if (> calculated-reputation u200) u200 calculated-reputation))
    )
    (map-set user-parking-statistics { user-address: user-address }
      {
        total-parking-sessions-completed: updated-session-count,
        total-amount-spent-microstx: updated-total-spent,
        total-penalties-incurred-microstx: updated-penalties,
        user-reputation-score: final-reputation-score
      }
    )
  )
)

(define-private (update-spot-performance-analytics (spot-identifier uint) (revenue-amount uint) (session-duration uint))
  (let
    (
      (existing-analytics (default-to 
        { total-sessions-hosted: u0, total-revenue-generated: u0, average-session-duration-seconds: u0, last-maintenance-timestamp: u0 }
        (map-get? parking-spot-analytics { spot-identifier: spot-identifier })
      ))
      (updated-session-count (+ (get total-sessions-hosted existing-analytics) u1))
      (updated-revenue (+ (get total-revenue-generated existing-analytics) revenue-amount))
      (updated-average-duration (/ (+ (* (get average-session-duration-seconds existing-analytics) (get total-sessions-hosted existing-analytics)) session-duration) updated-session-count))
    )
    (map-set parking-spot-analytics { spot-identifier: spot-identifier }
      {
        total-sessions-hosted: updated-session-count,
        total-revenue-generated: updated-revenue,
        average-session-duration-seconds: updated-average-duration,
        last-maintenance-timestamp: (get last-maintenance-timestamp existing-analytics)
      }
    )
  )
)

;; Public functions for parking spot management

(define-public (register-new-parking-spot (location-description (string-ascii 100)) (spot-category uint) (hourly-rate-microstx uint))
  (let
    (
      (new-spot-identifier (var-get next-available-spot-identifier))
    )
    (asserts! (validate-location-string location-description) ERR-INVALID-INPUT-PARAMETERS)
    (asserts! (validate-spot-category spot-category) ERR-INVALID-SPOT-TYPE-SPECIFIED)
    (asserts! (> hourly-rate-microstx u0) ERR-INVALID-PAYMENT-AMOUNT)
    
    (map-set registered-parking-spots { spot-identifier: new-spot-identifier }
      {
        spot-owner-address: tx-sender,
        physical-location-description: location-description,
        parking-spot-category: spot-category,
        hourly-rate-in-microstx: hourly-rate-microstx,
        currently-occupied-status: false,
        spot-operational-status: true,
        current-occupant-address: none,
        occupancy-start-timestamp: none,
        active-reservation-identifier: none
      }
    )
    
    (var-set next-available-spot-identifier (+ new-spot-identifier u1))
    (ok new-spot-identifier)
  )
)

(define-public (modify-parking-spot-settings (spot-identifier uint) (new-hourly-rate uint) (operational-status bool))
  (begin
    (asserts! (validate-spot-identifier spot-identifier) ERR-INVALID-INPUT-PARAMETERS)
    (asserts! (> new-hourly-rate u0) ERR-INVALID-PAYMENT-AMOUNT)
    
    (match (map-get? registered-parking-spots { spot-identifier: spot-identifier })
      spot-information (begin
        (asserts! (is-eq tx-sender (get spot-owner-address spot-information)) ERR-UNAUTHORIZED-ACCESS)
        
        (map-set registered-parking-spots { spot-identifier: spot-identifier }
          (merge spot-information { 
            hourly-rate-in-microstx: new-hourly-rate,
            spot-operational-status: operational-status
          })
        )
        (ok true)
      )
      ERR-PARKING-SPOT-NOT-FOUND
    )
  )
)

;; User balance management functions

(define-public (add-funds-to-account (deposit-amount uint))
  (let
    (
      (current-user-balance (get-user-account-balance tx-sender))
    )
    (asserts! (> deposit-amount u0) ERR-INVALID-PAYMENT-AMOUNT)
    
    (try! (stx-transfer? deposit-amount tx-sender (as-contract tx-sender)))
    
    (map-set user-account-balances { user-address: tx-sender }
      { current-balance-microstx: (+ current-user-balance deposit-amount) }
    )
    
    (var-set total-contract-balance (+ (var-get total-contract-balance) deposit-amount))
    
    (ok true)
  )
)

(define-public (withdraw-funds-from-account (withdrawal-amount uint))
  (let
    (
      (current-user-balance (get-user-account-balance tx-sender))
    )
    (asserts! (<= withdrawal-amount current-user-balance) ERR-INSUFFICIENT-USER-BALANCE)
    (asserts! (> withdrawal-amount u0) ERR-INVALID-PAYMENT-AMOUNT)
    
    (map-set user-account-balances { user-address: tx-sender }
      { current-balance-microstx: (- current-user-balance withdrawal-amount) }
    )
    
    (var-set total-contract-balance (- (var-get total-contract-balance) withdrawal-amount))
    
    (as-contract (stx-transfer? withdrawal-amount tx-sender tx-sender))
  )
)

;; Reservation management system

(define-public (create-parking-reservation (spot-identifier uint) (reservation-start-time uint) (reservation-duration-seconds uint))
  (let
    (
      (new-reservation-identifier (var-get next-available-reservation-identifier))
      (reservation-end-time (+ reservation-start-time reservation-duration-seconds))
      (cost-calculation (calculate-parking-session-cost spot-identifier reservation-duration-seconds))
    )
    (asserts! (validate-spot-identifier spot-identifier) ERR-INVALID-INPUT-PARAMETERS)
    (asserts! (<= reservation-duration-seconds (var-get maximum-reservation-duration-seconds)) ERR-INVALID-TIME-PARAMETERS)
    (asserts! (>= reservation-start-time (get-current-blockchain-time)) ERR-INVALID-TIME-PARAMETERS)
    (asserts! (check-spot-availability-for-timeframe spot-identifier reservation-start-time reservation-end-time) ERR-PARKING-SPOT-ALREADY-OCCUPIED)
    
    (match cost-calculation
      total-reservation-cost (begin
        (asserts! (>= (get-user-account-balance tx-sender) total-reservation-cost) ERR-INSUFFICIENT-USER-BALANCE)
        
        (map-set user-account-balances { user-address: tx-sender }
          { current-balance-microstx: (- (get-user-account-balance tx-sender) total-reservation-cost) }
        )
        
        (map-set active-parking-reservations { reservation-identifier: new-reservation-identifier }
          {
            reserving-user-address: tx-sender,
            reserved-spot-identifier: spot-identifier,
            reservation-start-timestamp: reservation-start-time,
            reservation-end-timestamp: reservation-end-time,
            total-reservation-cost: total-reservation-cost,
            reservation-active-status: true,
            reservation-utilized-status: false
          }
        )
        
        (match (map-get? registered-parking-spots { spot-identifier: spot-identifier })
          spot-information (map-set registered-parking-spots { spot-identifier: spot-identifier }
            (merge spot-information { active-reservation-identifier: (some new-reservation-identifier) })
          )
          false
        )
        
        (var-set next-available-reservation-identifier (+ new-reservation-identifier u1))
        (ok new-reservation-identifier)
      )
      error-response (err error-response)
    )
  )
)

(define-public (cancel-existing-reservation (reservation-identifier uint))
  (begin
    (asserts! (validate-reservation-identifier reservation-identifier) ERR-INVALID-INPUT-PARAMETERS)
    
    (match (map-get? active-parking-reservations { reservation-identifier: reservation-identifier })
      reservation-details (begin
        (asserts! (is-eq tx-sender (get reserving-user-address reservation-details)) ERR-UNAUTHORIZED-ACCESS)
        (asserts! (get reservation-active-status reservation-details) ERR-RESERVATION-DOES-NOT-EXIST)
        (asserts! (not (get reservation-utilized-status reservation-details)) ERR-RESERVATION-DOES-NOT-EXIST)
        
        (let
          (
            (current-timestamp (get-current-blockchain-time))
            (reservation-start (get reservation-start-timestamp reservation-details))
            (original-cost (get total-reservation-cost reservation-details))
            (refund-amount (if (> reservation-start current-timestamp)
                             (/ (* original-cost u80) u100)
                             u0))
          )
          
          (if (> refund-amount u0)
            (map-set user-account-balances { user-address: tx-sender }
              { current-balance-microstx: (+ (get-user-account-balance tx-sender) refund-amount) }
            )
            true
          )
          
          (map-set active-parking-reservations { reservation-identifier: reservation-identifier }
            (merge reservation-details { reservation-active-status: false })
          )
          
          (match (map-get? registered-parking-spots { spot-identifier: (get reserved-spot-identifier reservation-details) })
            spot-information (map-set registered-parking-spots { spot-identifier: (get reserved-spot-identifier reservation-details) }
              (merge spot-information { active-reservation-identifier: none })
            )
            false
          )
          
          (ok refund-amount)
        )
      )
      ERR-RESERVATION-DOES-NOT-EXIST
    )
  )
)

;; Parking session management

(define-public (begin-parking-session (spot-identifier uint))
  (begin
    (asserts! (validate-spot-identifier spot-identifier) ERR-INVALID-INPUT-PARAMETERS)
    
    (match (map-get? registered-parking-spots { spot-identifier: spot-identifier })
      spot-information (begin
        (asserts! (get spot-operational-status spot-information) ERR-PARKING-SPOT-DISABLED)
        (asserts! (not (get currently-occupied-status spot-information)) ERR-PARKING-SPOT-ALREADY-OCCUPIED)
        
        (let
          (
            (current-timestamp (get-current-blockchain-time))
            (new-session-identifier (var-get next-available-session-identifier))
            (spot-has-reservation (is-some (get active-reservation-identifier spot-information)))
          )
          
          (if spot-has-reservation
            (match (get active-reservation-identifier spot-information)
              reservation-id (match (map-get? active-parking-reservations { reservation-identifier: reservation-id })
                reservation-info (begin
                  (asserts! (is-eq tx-sender (get reserving-user-address reservation-info)) ERR-UNAUTHORIZED-ACCESS)
                  (asserts! (get reservation-active-status reservation-info) ERR-RESERVATION-TIME-EXPIRED)
                  (asserts! (<= (get reservation-start-timestamp reservation-info) current-timestamp) ERR-INVALID-TIME-PARAMETERS)
                  (asserts! (>= (get reservation-end-timestamp reservation-info) current-timestamp) ERR-RESERVATION-TIME-EXPIRED)
                  
                  (map-set active-parking-reservations { reservation-identifier: reservation-id }
                    (merge reservation-info { reservation-utilized-status: true })
                  )
                  true
                )
                false
              )
              true
            )
            true
          )
          
          (map-set completed-parking-sessions { session-identifier: new-session-identifier }
            {
              session-user-address: tx-sender,
              session-spot-identifier: spot-identifier,
              session-checkin-timestamp: current-timestamp,
              session-checkout-timestamp: none,
              total-session-cost: u0,
              session-completion-status: false
            }
          )
          
          (map-set registered-parking-spots { spot-identifier: spot-identifier }
            (merge spot-information {
              currently-occupied-status: true,
              current-occupant-address: (some tx-sender),
              occupancy-start-timestamp: (some current-timestamp)
            })
          )
          
          (var-set next-available-session-identifier (+ new-session-identifier u1))
          (ok new-session-identifier)
        )
      )
      ERR-PARKING-SPOT-NOT-FOUND
    )
  )
)

(define-public (complete-parking-session (spot-identifier uint))
  (begin
    (asserts! (validate-spot-identifier spot-identifier) ERR-INVALID-INPUT-PARAMETERS)
    
    (match (map-get? registered-parking-spots { spot-identifier: spot-identifier })
      spot-information (begin
        (asserts! (get currently-occupied-status spot-information) ERR-PARKING-SPOT-NOT-CURRENTLY-OCCUPIED)
        (asserts! (is-eq (some tx-sender) (get current-occupant-address spot-information)) ERR-UNAUTHORIZED-ACCESS)
        
        (let
          (
            (checkout-timestamp (get-current-blockchain-time))
            (checkin-timestamp (unwrap! (get occupancy-start-timestamp spot-information) ERR-INVALID-TIME-PARAMETERS))
            (session-duration (- checkout-timestamp checkin-timestamp))
            (cost-calculation (calculate-parking-session-cost spot-identifier session-duration))
            (spot-owner-address (get spot-owner-address spot-information))
          )
          
          (match cost-calculation
            total-session-cost (begin
              (let
                (
                  (user-current-balance (get-user-account-balance tx-sender))
                  (penalty-charge (if (> total-session-cost user-current-balance) 
                                   (* (var-get overtime-penalty-rate-per-hour) (/ (- total-session-cost user-current-balance) (get hourly-rate-in-microstx spot-information)))
                                   u0))
                  (final-total-cost (+ total-session-cost penalty-charge))
                  (owner-revenue-share (/ (* total-session-cost u90) u100))
                  (platform-commission (- total-session-cost owner-revenue-share))
                )
                
                (if (>= user-current-balance final-total-cost)
                  (begin
                    (map-set user-account-balances { user-address: tx-sender }
                      { current-balance-microstx: (- user-current-balance final-total-cost) }
                    )
                    
                    (map-set user-account-balances { user-address: spot-owner-address }
                      { current-balance-microstx: (+ (get-user-account-balance spot-owner-address) owner-revenue-share) }
                    )
                  )
                  (begin
                    (map-set user-account-balances { user-address: tx-sender }
                      { current-balance-microstx: u0 }
                    )
                    
                    (let ((partial-owner-payment (/ (* user-current-balance u90) u100)))
                      (map-set user-account-balances { user-address: spot-owner-address }
                        { current-balance-microstx: (+ (get-user-account-balance spot-owner-address) partial-owner-payment) }
                      )
                    )
                  )
                )
                
                (map-set registered-parking-spots { spot-identifier: spot-identifier }
                  (merge spot-information {
                    currently-occupied-status: false,
                    current-occupant-address: none,
                    occupancy-start-timestamp: none,
                    active-reservation-identifier: none
                  })
                )
                
                (update-user-activity-statistics tx-sender final-total-cost penalty-charge)
                (update-spot-performance-analytics spot-identifier total-session-cost session-duration)
                
                (ok { total-cost: final-total-cost, session-duration: session-duration, penalty-applied: penalty-charge })
              )
            )
            error-response (err error-response)
          )
        )
      )
      ERR-PARKING-SPOT-NOT-FOUND
    )
  )
)

;; Administrative functions

(define-public (emergency-spot-unlock (spot-identifier uint))
  (begin
    (asserts! (is-eq tx-sender contract-administrator) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (validate-spot-identifier spot-identifier) ERR-INVALID-INPUT-PARAMETERS)
    
    (match (map-get? registered-parking-spots { spot-identifier: spot-identifier })
      spot-information (begin
        (map-set registered-parking-spots { spot-identifier: spot-identifier }
          (merge spot-information {
            currently-occupied-status: false,
            current-occupant-address: none,
            occupancy-start-timestamp: none,
            active-reservation-identifier: none
          })
        )
        (ok true)
      )
      ERR-PARKING-SPOT-NOT-FOUND
    )
  )
)

(define-public (update-system-pricing (new-hourly-rate uint) (new-penalty-rate uint))
  (begin
    (asserts! (is-eq tx-sender contract-administrator) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (> new-hourly-rate u0) ERR-INVALID-PAYMENT-AMOUNT)
    (asserts! (> new-penalty-rate u0) ERR-INVALID-PAYMENT-AMOUNT)
    
    (var-set standard-hourly-parking-rate new-hourly-rate)
    (var-set overtime-penalty-rate-per-hour new-penalty-rate)
    (ok true)
  )
)

(define-public (configure-reservation-limits (maximum-duration-seconds uint))
  (begin
    (asserts! (is-eq tx-sender contract-administrator) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (> maximum-duration-seconds u0) ERR-INVALID-TIME-PARAMETERS)
    
    (var-set maximum-reservation-duration-seconds maximum-duration-seconds)
    (ok true)
  )
)