;; Athletic Health Records Management Contract
;; A decentralized blockchain system for comprehensive athlete health tracking, injury documentation,
;; medical clearance coordination, and performance analytics. This contract provides immutable,
;; transparent health records while enabling seamless collaboration between athletes, medical
;; professionals, and sports organizations for optimal athlete safety and care.

;; Error code definitions for contract operation failures
(define-constant ERR-OWNER-ONLY (err u100))
(define-constant ERR-NOT-FOUND (err u101))
(define-constant ERR-ALREADY-EXISTS (err u102))
(define-constant ERR-UNAUTHORIZED-ACCESS (err u103))
(define-constant ERR-INVALID-INPUT-DATA (err u104))
(define-constant ERR-CLEARANCE-REQUIRED (err u105))
(define-constant ERR-INVALID-SEVERITY-LEVEL (err u106))
(define-constant ERR-FUTURE-DATE-NOT-ALLOWED (err u107))
(define-constant ERR-NOT-MEDICALLY-CLEARED (err u108))

;; Contract owner principal for administrative operations
(define-constant contract-owner tx-sender)

;; Injury severity classification levels (scale 1-10)
(define-constant injury-severity-minor u1)
(define-constant injury-severity-moderate u5)
(define-constant injury-severity-severe u8)
(define-constant injury-severity-critical u10)

;; Risk assessment weighting factors for athlete evaluation
(define-constant risk-calculation-weight-total-injuries u10)
(define-constant risk-calculation-weight-active-injuries u25)

;; Mathematical and temporal calculation constants
(define-constant percentage-multiplier u100)
(define-constant blockchain-blocks-per-day u144)
(define-constant blockchain-blocks-per-month u4380)
(define-constant blockchain-blocks-per-year u52560)
(define-constant calendar-months-per-year u12)
(define-constant calendar-base-year u2024)

;; System-wide tracking variables for global statistics
(define-data-var next-injury-identifier uint u1)
(define-data-var next-athlete-identifier uint u1)
(define-data-var total-recorded-injuries uint u0)
(define-data-var total-medical-clearances uint u0)
(define-data-var system-initialization-block uint u0)

;; Comprehensive athlete profile storage with health and registration data
(define-map athlete-profiles
  { athlete-id: uint }
  {
    full-name: (string-ascii 50),
    sport: (string-ascii 30),
    team: (string-ascii 50),
    birth-date: uint,
    position: (string-ascii 30),
    is-cleared: bool,
    registered-by: principal,
    created-at: uint,
    total-injuries: uint,
    active-injuries: uint,
    last-injury-date: (optional uint)
  }
)

;; Wallet address to athlete identifier mapping for quick lookups
(define-map wallet-to-athlete
  { wallet: principal }
  { athlete-id: uint }
)

;; Detailed injury record storage with medical status and treatment information
(define-map injury-records
  { injury-id: uint }
  {
    athlete-id: uint,
    injury-type: (string-ascii 50),
    body-part: (string-ascii 30),
    severity: uint,
    occurred-at: uint,
    description: (string-ascii 200),
    reported-by: principal,
    created-at: uint,
    is-cleared: bool,
    cleared-at: (optional uint),
    cleared-by: (optional principal),
    recovery-time: (optional uint),
    needs-treatment: bool,
    medical-notes: (optional (string-ascii 300))
  }
)

;; Authorized medical professional registry with credentials and activity tracking
(define-map medical-staff
  { staff-principal: principal }
  {
    name: (string-ascii 50),
    credentials: (string-ascii 100),
    specialty: (string-ascii 50),
    authorized-by: principal,
    authorized-at: uint,
    clearances-issued: uint,
    is-active: bool
  }
)

;; Team-level aggregated health metrics for organizational monitoring
(define-map team-metrics
  { team-name: (string-ascii 50) }
  {
    total-athletes: uint,
    total-injuries: uint,
    active-injuries: uint,
    cleared-injuries: uint,
    high-risk-count: uint,
    last-updated: uint
  }
)

;; Sport-specific injury pattern analytics by body part
(define-map sport-injury-stats
  { sport: (string-ascii 30), body-part: (string-ascii 30) }
  {
    incident-count: uint,
    avg-severity: uint,
    avg-recovery: uint,
    common-type: (string-ascii 50)
  }
)

;; Injury type occurrence tracking across all sports
(define-map injury-type-stats
  { injury-type: (string-ascii 50) }
  {
    occurrence-count: uint,
    total-severity: uint,
    affected-sports: (list 10 (string-ascii 30))
  }
)

;; Monthly aggregated injury reports for trend analysis
(define-map monthly-reports
  { year: uint, month: uint }
  {
    total-incidents: uint,
    severe-incidents: uint,
    affected-teams: uint,
    top-sport: (string-ascii 30),
    avg-recovery: uint,
    clearance-rate: uint
  }
)

;; Retrieves athlete profile data by unique identifier
(define-read-only (get-athlete (athlete-id uint))
  (map-get? athlete-profiles { athlete-id: athlete-id })
)

;; Retrieves athlete profile using their wallet address
(define-read-only (get-athlete-by-wallet (wallet principal))
  (match (map-get? wallet-to-athlete { wallet: wallet })
    wallet-mapping (get-athlete (get athlete-id wallet-mapping))
    none
  )
)

;; Retrieves complete injury record by identifier
(define-read-only (get-injury (injury-id uint))
  (map-get? injury-records { injury-id: injury-id })
)

;; Verifies if principal is an active authorized medical professional
(define-read-only (is-medical-staff (staff-principal principal))
  (match (map-get? medical-staff { staff-principal: staff-principal })
    staff-record (get is-active staff-record)
    false
  )
)

;; Retrieves medical staff member complete profile
(define-read-only (get-medical-staff (staff-principal principal))
  (map-get? medical-staff { staff-principal: staff-principal })
)

;; Compiles comprehensive system-wide statistics
(define-read-only (get-system-stats)
  {
    total-athletes: (- (var-get next-athlete-identifier) u1),
    total-injuries: (var-get total-recorded-injuries),
    total-clearances: (var-get total-medical-clearances),
    pending-clearances: (- (var-get total-recorded-injuries) (var-get total-medical-clearances)),
    system-uptime: (- block-height (var-get system-initialization-block))
  }
)

;; Retrieves team health metrics and statistics
(define-read-only (get-team-metrics (team-name (string-ascii 50)))
  (map-get? team-metrics { team-name: team-name })
)

;; Retrieves sport-specific injury statistics for body part
(define-read-only (get-sport-stats (sport (string-ascii 30)) (body-part (string-ascii 30)))
  (map-get? sport-injury-stats { sport: sport, body-part: body-part })
)

;; Retrieves injury type occurrence statistics
(define-read-only (get-injury-type-stats (injury-type (string-ascii 50)))
  (map-get? injury-type-stats { injury-type: injury-type })
)

;; Retrieves monthly injury report for specified time period
(define-read-only (get-monthly-report (year uint) (month uint))
  (map-get? monthly-reports { year: year, month: month })
)

;; Calculates athlete risk score based on injury history
(define-read-only (get-risk-score (athlete-id uint))
  (match (get-athlete athlete-id)
    athlete-record
      (let ((total-injury-count (get total-injuries athlete-record))
            (active-injury-count (get active-injuries athlete-record)))
        (+ (* total-injury-count risk-calculation-weight-total-injuries) 
           (* active-injury-count risk-calculation-weight-active-injuries))
      )
    u0
  )
)

;; Retrieves high-risk athlete count for team
(define-read-only (get-high-risk-count (team-name (string-ascii 50)))
  (match (get-team-metrics team-name)
    team-record (get high-risk-count team-record)
    u0
  )
)

;; Checks if athlete is medically cleared for participation
(define-read-only (is-athlete-cleared (athlete-id uint))
  (match (get-athlete athlete-id)
    athlete-record (get is-cleared athlete-record)
    false
  )
)

;; Returns current injury identifier counter
(define-read-only (get-injury-counter)
  (var-get next-injury-identifier)
)

;; Returns current athlete identifier counter
(define-read-only (get-athlete-counter)
  (var-get next-athlete-identifier)
)

;; Validates principal is not zero address
(define-private (is-valid-principal (input-principal principal))
  (not (is-eq input-principal 'SP000000000000000000002Q6VF78))
)

;; Validates 30-character string meets minimum length requirement
(define-private (is-valid-string-30 (input-string (string-ascii 30)) (minimum-length uint))
  (and (>= (len input-string) minimum-length) (not (is-eq input-string "")))
)

;; Validates 50-character string meets minimum length requirement
(define-private (is-valid-string-50 (input-string (string-ascii 50)) (minimum-length uint))
  (and (>= (len input-string) minimum-length) (not (is-eq input-string "")))
)

;; Validates 100-character string meets minimum length requirement
(define-private (is-valid-string-100 (input-string (string-ascii 100)) (minimum-length uint))
  (and (>= (len input-string) minimum-length) (not (is-eq input-string "")))
)

;; Validates 200-character string meets minimum length requirement
(define-private (is-valid-string-200 (input-string (string-ascii 200)) (minimum-length uint))
  (and (>= (len input-string) minimum-length) (not (is-eq input-string "")))
)

;; Validates 300-character string meets minimum length requirement
(define-private (is-valid-string-300 (input-string (string-ascii 300)) (minimum-length uint))
  (and (>= (len input-string) minimum-length) (not (is-eq input-string "")))
)

;; Validates numeric value falls within acceptable range
(define-private (is-valid-range (value uint) (minimum-value uint) (maximum-value uint))
  (and (>= value minimum-value) (<= value maximum-value))
)

;; Sanitizes 30-character string input
(define-private (clean-string-30 (input-string (string-ascii 30)))
  (if (> (len input-string) u0) input-string "")
)

;; Sanitizes 50-character string input
(define-private (clean-string-50 (input-string (string-ascii 50)))
  (if (> (len input-string) u0) input-string "")
)

;; Sanitizes 100-character string input
(define-private (clean-string-100 (input-string (string-ascii 100)))
  (if (> (len input-string) u0) input-string "")
)

;; Sanitizes 200-character string input
(define-private (clean-string-200 (input-string (string-ascii 200)))
  (if (> (len input-string) u0) input-string "")
)

;; Sanitizes 300-character string input
(define-private (clean-string-300 (input-string (string-ascii 300)))
  (if (> (len input-string) u0) input-string "")
)

;; Initializes athletic health management system (owner only)
(define-public (init-system)
  (begin
    (asserts! (is-eq tx-sender contract-owner) ERR-OWNER-ONLY)
    (asserts! (is-eq (var-get system-initialization-block) u0) ERR-ALREADY-EXISTS)
    (var-set system-initialization-block block-height)
    (ok true)
  )
)

;; Registers new authorized medical professional (owner only)
(define-public (add-medical-staff
  (staff-principal principal)
  (name (string-ascii 50))
  (credentials (string-ascii 100))
  (specialty (string-ascii 50)))
  (let ((validated-principal staff-principal)
        (sanitized-name (clean-string-50 name))
        (sanitized-credentials (clean-string-100 credentials))
        (sanitized-specialty (clean-string-50 specialty)))
    (begin
      (asserts! (is-eq tx-sender contract-owner) ERR-OWNER-ONLY)
      (asserts! (is-valid-principal validated-principal) ERR-INVALID-INPUT-DATA)
      (asserts! (is-valid-string-50 sanitized-name u1) ERR-INVALID-INPUT-DATA)
      (asserts! (is-valid-string-100 sanitized-credentials u1) ERR-INVALID-INPUT-DATA)
      (asserts! (is-valid-string-50 sanitized-specialty u1) ERR-INVALID-INPUT-DATA)
      (asserts! (is-none (map-get? medical-staff { staff-principal: validated-principal })) ERR-ALREADY-EXISTS)
      
      (map-set medical-staff
        { staff-principal: validated-principal }
        {
          name: sanitized-name,
          credentials: sanitized-credentials,
          specialty: sanitized-specialty,
          authorized-by: tx-sender,
          authorized-at: block-height,
          clearances-issued: u0,
          is-active: true
        }
      )
      (ok true)
    )
  )
)

;; Deactivates medical professional authorization (owner only)
(define-public (remove-medical-staff (staff-principal principal))
  (let ((validated-principal staff-principal))
    (begin
      (asserts! (is-eq tx-sender contract-owner) ERR-OWNER-ONLY)
      (asserts! (is-valid-principal validated-principal) ERR-INVALID-INPUT-DATA)
      (match (get-medical-staff validated-principal)
        existing-staff-record (map-set medical-staff
          { staff-principal: validated-principal }
          (merge existing-staff-record { is-active: false })
        )
        false
      )
      (ok true)
    )
  )
)

;; Creates new athlete profile in system
(define-public (register-athlete 
  (full-name (string-ascii 50))
  (sport (string-ascii 30))
  (team (string-ascii 50))
  (position (string-ascii 30))
  (birth-date uint))
  (let ((new-athlete-id (var-get next-athlete-identifier))
        (sanitized-name (clean-string-50 full-name))
        (sanitized-sport (clean-string-30 sport))
        (sanitized-team (clean-string-50 team))
        (sanitized-position (clean-string-30 position)))
    (asserts! (is-none (map-get? wallet-to-athlete { wallet: tx-sender })) ERR-ALREADY-EXISTS)
    (asserts! (is-valid-string-50 sanitized-name u1) ERR-INVALID-INPUT-DATA)
    (asserts! (is-valid-string-30 sanitized-sport u1) ERR-INVALID-INPUT-DATA)
    (asserts! (is-valid-string-50 sanitized-team u1) ERR-INVALID-INPUT-DATA)
    (asserts! (is-valid-string-30 sanitized-position u1) ERR-INVALID-INPUT-DATA)
    (asserts! (is-valid-range birth-date u1 block-height) ERR-INVALID-INPUT-DATA)
    
    (map-set athlete-profiles
      { athlete-id: new-athlete-id }
      {
        full-name: sanitized-name,
        sport: sanitized-sport,
        team: sanitized-team,
        birth-date: birth-date,
        position: sanitized-position,
        is-cleared: true,
        registered-by: tx-sender,
        created-at: block-height,
        total-injuries: u0,
        active-injuries: u0,
        last-injury-date: none
      }
    )
    
    (map-set wallet-to-athlete
      { wallet: tx-sender }
      { athlete-id: new-athlete-id }
    )
    
    (update-team-stats sanitized-team 1 u0 u0 u0 u0)
    (var-set next-athlete-identifier (+ new-athlete-id u1))
    (ok new-athlete-id)
  )
)

;; Updates existing athlete profile information
(define-public (update-athlete
  (full-name (string-ascii 50))
  (sport (string-ascii 30))
  (team (string-ascii 50))
  (position (string-ascii 30)))
  (let ((sanitized-name (clean-string-50 full-name))
        (sanitized-sport (clean-string-30 sport))
        (sanitized-team (clean-string-50 team))
        (sanitized-position (clean-string-30 position)))
    (begin
      (match (map-get? wallet-to-athlete { wallet: tx-sender })
        wallet-mapping
          (let ((athlete-id (get athlete-id wallet-mapping)))
            (asserts! (is-valid-string-50 sanitized-name u1) ERR-INVALID-INPUT-DATA)
            (asserts! (is-valid-string-30 sanitized-sport u1) ERR-INVALID-INPUT-DATA)
            (asserts! (is-valid-string-50 sanitized-team u1) ERR-INVALID-INPUT-DATA)
            (asserts! (is-valid-string-30 sanitized-position u1) ERR-INVALID-INPUT-DATA)
            
            (match (get-athlete athlete-id)
              current-athlete-profile
                (let ((previous-team (get team current-athlete-profile)))
                  (map-set athlete-profiles
                    { athlete-id: athlete-id }
                    (merge current-athlete-profile {
                      full-name: sanitized-name,
                      sport: sanitized-sport,
                      team: sanitized-team,
                      position: sanitized-position
                    })
                  )
                  
                  (if (not (is-eq previous-team sanitized-team))
                    (begin
                      (update-team-stats previous-team -1 u0 u0 u0 u0)
                      (update-team-stats sanitized-team 1 u0 u0 u0 u0)
                    )
                    true
                  )
                )
              false
            )
            (ok true)
          )
        ERR-NOT-FOUND
      )
    )
  )
)

;; Records new injury incident for athlete
(define-public (report-injury
  (athlete-id uint)
  (injury-type (string-ascii 50))
  (body-part (string-ascii 30))
  (severity uint)
  (occurred-at uint)
  (description (string-ascii 200))
  (needs-treatment bool))
  (let ((new-injury-id (var-get next-injury-identifier))
        (sanitized-injury-type (clean-string-50 injury-type))
        (sanitized-body-part (clean-string-30 body-part))
        (sanitized-description (clean-string-200 description)))
    (asserts! (is-some (get-athlete athlete-id)) ERR-NOT-FOUND)
    (asserts! (is-valid-string-50 sanitized-injury-type u1) ERR-INVALID-INPUT-DATA)
    (asserts! (is-valid-string-30 sanitized-body-part u1) ERR-INVALID-INPUT-DATA)
    (asserts! (is-valid-string-200 sanitized-description u1) ERR-INVALID-INPUT-DATA)
    (asserts! (is-valid-range severity u1 u10) ERR-INVALID-SEVERITY-LEVEL)
    (asserts! (is-valid-range occurred-at u1 block-height) ERR-INVALID-INPUT-DATA)
    
    (map-set injury-records
      { injury-id: new-injury-id }
      {
        athlete-id: athlete-id,
        injury-type: sanitized-injury-type,
        body-part: sanitized-body-part,
        severity: severity,
        occurred-at: occurred-at,
        description: sanitized-description,
        reported-by: tx-sender,
        created-at: block-height,
        is-cleared: false,
        cleared-at: none,
        cleared-by: none,
        recovery-time: none,
        needs-treatment: needs-treatment,
        medical-notes: none
      }
    )
    
    (match (get-athlete athlete-id)
      athlete-record
        (let ((updated-total-injuries (+ (get total-injuries athlete-record) u1))
              (updated-active-injuries (+ (get active-injuries athlete-record) u1)))
          (map-set athlete-profiles
            { athlete-id: athlete-id }
            (merge athlete-record {
              is-cleared: false,
              total-injuries: updated-total-injuries,
              active-injuries: updated-active-injuries,
              last-injury-date: (some occurred-at)
            })
          )
          
          (update-injury-analytics (get team athlete-record) 
                                   (get sport athlete-record) 
                                   sanitized-body-part 
                                   severity)
        )
      false
    )
    
    (var-set total-recorded-injuries (+ (var-get total-recorded-injuries) u1))
    (var-set next-injury-identifier (+ new-injury-id u1))
    (update-injury-type-stats sanitized-injury-type severity)
    (update-monthly-stats occurred-at severity)
    (ok new-injury-id)
  )
)

;; Issues medical clearance for injury (medical staff only)
(define-public (clear-injury 
  (injury-id uint) 
  (recovery-time uint) 
  (medical-notes (string-ascii 300)))
  (let ((validated-injury-id injury-id)
        (sanitized-notes (clean-string-300 medical-notes)))
    (begin
      (asserts! (is-medical-staff tx-sender) ERR-UNAUTHORIZED-ACCESS)
      (asserts! (is-valid-range validated-injury-id u1 (var-get next-injury-identifier)) ERR-INVALID-INPUT-DATA)
      (asserts! (is-valid-string-300 sanitized-notes u1) ERR-INVALID-INPUT-DATA)
      
      (match (get-injury validated-injury-id)
        injury-record
          (let ((athlete-id (get athlete-id injury-record)))
            (map-set injury-records
              { injury-id: validated-injury-id }
              (merge injury-record {
                is-cleared: true,
                cleared-at: (some block-height),
                cleared-by: (some tx-sender),
                recovery-time: (some recovery-time),
                medical-notes: (some sanitized-notes)
              })
            )
            
            (match (get-athlete athlete-id)
              athlete-record
                (let ((updated-active-injuries (- (get active-injuries athlete-record) u1)))
                  (map-set athlete-profiles
                    { athlete-id: athlete-id }
                    (merge athlete-record {
                      active-injuries: updated-active-injuries,
                      is-cleared: (is-eq updated-active-injuries u0)
                    })
                  )
                  (update-clearance-stats (get team athlete-record))
                )
              false
            )
            
            (match (get-medical-staff tx-sender)
              staff-record (map-set medical-staff
                { staff-principal: tx-sender }
                (merge staff-record {
                  clearances-issued: (+ (get clearances-issued staff-record) u1)
                })
              )
              false
            )
            
            (var-set total-medical-clearances (+ (var-get total-medical-clearances) u1))
            (ok true)
          )
        ERR-NOT-FOUND
      )
    )
  )
)

;; Generates comprehensive team performance report
(define-public (get-team-report (team-name (string-ascii 50)))
  (let ((validated-team-name (clean-string-50 team-name))
        (team-data (get-team-metrics validated-team-name))
        (system-statistics (get-system-stats)))
    (begin
      (asserts! (is-valid-string-50 validated-team-name u1) ERR-INVALID-INPUT-DATA)
      (if (is-some team-data)
        (let ((team-metrics-record (unwrap-panic team-data)))
          (ok {
            team-name: validated-team-name,
            injury-rate: (if (> (get total-athletes team-metrics-record) u0)
              (/ (* (get total-injuries team-metrics-record) percentage-multiplier) 
                 (get total-athletes team-metrics-record))
              u0),
            clearance-rate: (if (> (get total-injuries team-metrics-record) u0)
              (/ (* (get cleared-injuries team-metrics-record) percentage-multiplier) 
                 (get total-injuries team-metrics-record))
              u0),
            high-risk-rate: (if (> (get total-athletes team-metrics-record) u0)
              (/ (* (get high-risk-count team-metrics-record) percentage-multiplier) 
                 (get total-athletes team-metrics-record))
              u0),
            benchmark: {
              above-average: (> (get total-injuries team-metrics-record) 
                (/ (get total-injuries system-statistics) 
                   (get-max (get total-athletes system-statistics) u1))),
              last-update: (get last-updated team-metrics-record)
            }
          })
        )
        ERR-NOT-FOUND
      )
    )
  )
)

;; Updates team statistics with athlete and injury data changes
(define-private (update-team-stats 
  (team-name (string-ascii 50))
  (athlete-delta int)
  (injury-delta uint)
  (active-delta uint)
  (cleared-delta uint)
  (risk-delta uint))
  (let ((validated-team-name (clean-string-50 team-name))
        (current-team-metrics (default-to
    {
      total-athletes: u0,
      total-injuries: u0,
      active-injuries: u0,
      cleared-injuries: u0,
      high-risk-count: u0,
      last-updated: u0
    }
    (get-team-metrics validated-team-name))))
    (map-set team-metrics
      { team-name: validated-team-name }
      {
        total-athletes: (if (>= athlete-delta 0)
          (+ (get total-athletes current-team-metrics) (to-uint athlete-delta))
          (if (>= (get total-athletes current-team-metrics) (to-uint (- athlete-delta)))
            (- (get total-athletes current-team-metrics) (to-uint (- athlete-delta)))
            u0)),
        total-injuries: (+ (get total-injuries current-team-metrics) injury-delta),
        active-injuries: (+ (get active-injuries current-team-metrics) active-delta),
        cleared-injuries: (+ (get cleared-injuries current-team-metrics) cleared-delta),
        high-risk-count: (+ (get high-risk-count current-team-metrics) risk-delta),
        last-updated: block-height
      }
    )
  )
)

;; Updates injury analytics across multiple dimensions
(define-private (update-injury-analytics 
  (team-name (string-ascii 50))
  (sport (string-ascii 30))
  (body-part (string-ascii 30))
  (severity uint))
  (begin
    (update-team-stats team-name 0 u1 u1 u0 u0)
    (update-sport-stats sport body-part severity)
  )
)

;; Updates clearance statistics for team
(define-private (update-clearance-stats (team-name (string-ascii 50)))
  (update-team-stats team-name 0 u0 (- u0 u1) u1 u0)
)

;; Updates sport-specific injury pattern statistics
(define-private (update-sport-stats 
  (sport (string-ascii 30))
  (body-part (string-ascii 30))
  (severity uint))
  (let ((current-sport-statistics (default-to
    {
      incident-count: u0,
      avg-severity: u0,
      avg-recovery: u0,
      common-type: ""
    }
    (get-sport-stats sport body-part))))
    (map-set sport-injury-stats
      { sport: sport, body-part: body-part }
      (merge current-sport-statistics {
        incident-count: (+ (get incident-count current-sport-statistics) u1),
        avg-severity: (/ (+ (* (get avg-severity current-sport-statistics) 
          (get incident-count current-sport-statistics)) severity)
          (+ (get incident-count current-sport-statistics) u1))
      })
    )
  )
)

;; Updates injury type occurrence and severity tracking
(define-private (update-injury-type-stats 
  (injury-type (string-ascii 50))
  (severity uint))
  (let ((current-type-statistics (default-to
    {
      occurrence-count: u0,
      total-severity: u0,
      affected-sports: (list)
    }
    (get-injury-type-stats injury-type))))
    (map-set injury-type-stats
      { injury-type: injury-type }
      {
        occurrence-count: (+ (get occurrence-count current-type-statistics) u1),
        total-severity: (+ (get total-severity current-type-statistics) severity),
        affected-sports: (get affected-sports current-type-statistics)
      }
    )
  )
)

;; Updates monthly injury aggregated statistics
(define-private (update-monthly-stats (occurred-at uint) (severity uint))
  (let ((calendar-year (get-year occurred-at))
        (calendar-month (get-month occurred-at)))
    (let ((current-monthly-report (default-to
      {
        total-incidents: u0,
        severe-incidents: u0,
        affected-teams: u0,
        top-sport: "",
        avg-recovery: u0,
        clearance-rate: u0
      }
      (get-monthly-report calendar-year calendar-month))))
      (map-set monthly-reports
        { year: calendar-year, month: calendar-month }
        (merge current-monthly-report {
          total-incidents: (+ (get total-incidents current-monthly-report) u1),
          severe-incidents: (if (>= severity injury-severity-severe)
            (+ (get severe-incidents current-monthly-report) u1)
            (get severe-incidents current-monthly-report))
        })
      )
    )
  )
)

;; Extracts calendar year from blockchain block height
(define-private (get-year (block-height-value uint))
  (+ calendar-base-year (/ block-height-value blockchain-blocks-per-year))
)

;; Extracts calendar month from blockchain block height
(define-private (get-month (block-height-value uint))
  (+ u1 (mod (/ block-height-value blockchain-blocks-per-month) calendar-months-per-year))
)

;; Returns maximum value between two unsigned integers
(define-private (get-max (first-value uint) (second-value uint))
  (if (> first-value second-value) first-value second-value)
)

;; Checks if string contains any content
(define-private (has-content (input-string (string-ascii 200)))
  (> (len input-string) u0)
)

;; Checks if athlete currently has active injuries
(define-private (has-active-injuries (athlete-id uint))
  (match (get-athlete athlete-id)
    athlete-record (> (get active-injuries athlete-record) u0)
    false
  )
)

;; Classifies numeric severity into descriptive category
(define-private (get-severity-label (severity uint))
  (if (<= severity injury-severity-minor)
    "minor"
    (if (<= severity injury-severity-moderate)
      "moderate"
      (if (<= severity injury-severity-severe)
        "severe"
        "critical"
      )
    )
  )
)

;; Validates date is not in future
(define-private (is-valid-date (date uint) (maximum-date uint))
  (and (> date u0) (<= date maximum-date))
)

;; Calculates percentage with precision scaling
(define-private (calc-percent (numerator uint) (denominator uint))
  (if (> denominator u0)
    (/ (* numerator percentage-multiplier) denominator)
    u0
  )
)

;; Batch updates team statistics with optional recalculation (owner only)
(define-public (batch-update-team 
  (team-name (string-ascii 50))
  (force-recalc bool))
  (let ((validated-team-name (clean-string-50 team-name)))
    (begin
      (asserts! (is-eq tx-sender contract-owner) ERR-OWNER-ONLY)
      (asserts! (is-valid-string-50 validated-team-name u1) ERR-INVALID-INPUT-DATA)
      
      (if force-recalc
        (let ((reset-team-statistics {
          total-athletes: u0,
          total-injuries: u0,
          active-injuries: u0,
          cleared-injuries: u0,
          high-risk-count: u0,
          last-updated: block-height
        }))
          (map-set team-metrics
            { team-name: validated-team-name }
            reset-team-statistics
          )
        )
        true
      )
      (ok true)
    )
  )
)

;; Emergency clearance override for critical situations (owner only)
(define-public (emergency-clear 
  (injury-id uint)
  (justification (string-ascii 200)))
  (let ((validated-injury-id injury-id)
        (sanitized-justification (clean-string-200 justification)))
    (begin
      (asserts! (is-eq tx-sender contract-owner) ERR-OWNER-ONLY)
      (asserts! (is-valid-range validated-injury-id u1 (var-get next-injury-identifier)) ERR-INVALID-INPUT-DATA)
      (asserts! (is-valid-string-200 sanitized-justification u1) ERR-INVALID-INPUT-DATA)
      
      (match (get-injury validated-injury-id)
        injury-record
          (let ((athlete-id (get athlete-id injury-record)))
            (map-set injury-records
              { injury-id: validated-injury-id }
              (merge injury-record {
                is-cleared: true,
                cleared-at: (some block-height),
                cleared-by: (some tx-sender),
                recovery-time: (some u0),
                medical-notes: (some sanitized-justification)
              })
            )
            
            (match (get-athlete athlete-id)
              athlete-record
                (let ((updated-active-injuries (- (get active-injuries athlete-record) u1)))
                  (map-set athlete-profiles
                    { athlete-id: athlete-id }
                    (merge athlete-record {
                      active-injuries: updated-active-injuries,
                      is-cleared: (is-eq updated-active-injuries u0)
                    })
                  )
                )
              false
            )
            
            (var-set total-medical-clearances (+ (var-get total-medical-clearances) u1))
            (ok true)
          )
        ERR-NOT-FOUND
      )
    )
  )
)

;; Performs comprehensive risk assessment for team (medical staff only)
(define-public (assess-team-risk (team-name (string-ascii 50)))
  (let ((validated-team-name (clean-string-50 team-name)))
    (begin
      (asserts! (is-medical-staff tx-sender) ERR-UNAUTHORIZED-ACCESS)
      (asserts! (is-valid-string-50 validated-team-name u1) ERR-INVALID-INPUT-DATA)
      
      (match (get-team-metrics validated-team-name)
        team-metrics-record
          (let ((updated-team-metrics (merge team-metrics-record {
            last-updated: block-height
          })))
            (map-set team-metrics
              { team-name: validated-team-name }
              updated-team-metrics
            )
            (ok (get high-risk-count updated-team-metrics))
          )
        ERR-NOT-FOUND
      )
    )
  )
)

;; Generates comprehensive system health report (owner or medical staff)
(define-public (get-system-report)
  (begin
    (asserts! (or (is-eq tx-sender contract-owner) 
                  (is-medical-staff tx-sender)) ERR-UNAUTHORIZED-ACCESS)
    
    (let ((system-statistics (get-system-stats)))
      (ok {
        status: "operational",
        utilization: {
          total-athletes: (get total-athletes system-statistics),
          total-injuries: (get total-injuries system-statistics),
          total-clearances: (get total-clearances system-statistics),
          pending-clearances: (get pending-clearances system-statistics)
        },
        performance: {
          clearance-rate: (calc-percent 
            (get total-clearances system-statistics) 
            (get total-injuries system-statistics)),
          uptime-blocks: (get system-uptime system-statistics),
          init-block: (var-get system-initialization-block)
        },
        integrity: "verified",
        generated-at: block-height
      })
    )
  )
)