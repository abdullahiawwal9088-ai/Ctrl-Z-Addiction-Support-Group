;; title: real-world-undo-availability-checker
;; version: 1.0.0
;; summary: Confirms that sending emails, speaking words, and scissors are permanent
;; description: A smart contract that helps users understand the permanence of real-world actions
;;              by checking if specific actions can be undone and providing consequence assessments.

;; Constants for error codes
(define-constant ERR-NOT-FOUND u404)
(define-constant ERR-UNAUTHORIZED u401)
(define-constant ERR-INVALID-INPUT u400)
(define-constant ERR-ALREADY-EXISTS u409)

;; Constants for consequence levels
(define-constant CONSEQUENCE-LEVEL-LOW u1)
(define-constant CONSEQUENCE-LEVEL-MEDIUM u2)
(define-constant CONSEQUENCE-LEVEL-HIGH u3)
(define-constant CONSEQUENCE-LEVEL-EXTREME u4)

;; Contract deployer
(define-constant CONTRACT-OWNER tx-sender)

;; Data variables to track statistics
(define-data-var total-checks uint u0)
(define-data-var total-actions uint u0)
(define-data-var contract-active bool true)

;; Data map to store actions and their undo availability
(define-map action-registry
  { action-name: (string-ascii 50) }
  {
    can-undo: bool,
    consequence-level: uint,
    advice: (string-ascii 200),
    category: (string-ascii 30),
    permanent-reason: (string-ascii 150),
    added-by: principal,
    check-count: uint
  }
)

;; Data map to track user interaction history
(define-map user-checks
  { user: principal, action: (string-ascii 50) }
  {
    check-count: uint,
    first-check: uint,
    last-check: uint
  }
)

;; Data map to store user statistics
(define-map user-stats
  { user: principal }
  {
    total-checks: uint,
    high-consequence-checks: uint,
    last-activity: uint
  }
)

;; Initialize contract with common real-world actions
(define-private (initialize-actions)
  (begin
    (map-set action-registry 
      { action-name: "sending email" }
      {
        can-undo: false,
        consequence-level: CONSEQUENCE-LEVEL-HIGH,
        advice: "Think before you send! Once sent, emails live forever in inboxes.",
        category: "communication",
        permanent-reason: "Email protocols don't support true deletion from all systems",
        added-by: CONTRACT-OWNER,
        check-count: u0
      }
    )
    (map-set action-registry 
      { action-name: "speaking words" }
      {
        can-undo: false,
        consequence-level: CONSEQUENCE-LEVEL-EXTREME,
        advice: "Words have power. Once spoken, they echo in hearts and minds.",
        category: "communication",
        permanent-reason: "Sound waves cannot be recalled once they reach ears",
        added-by: CONTRACT-OWNER,
        check-count: u0
      }
    )
    (map-set action-registry 
      { action-name: "cutting hair" }
      {
        can-undo: false,
        consequence-level: CONSEQUENCE-LEVEL-MEDIUM,
        advice: "Hair grows back, but it takes time. Choose your style wisely.",
        category: "physical",
        permanent-reason: "Cut hair cannot be reattached - must regrow naturally",
        added-by: CONTRACT-OWNER,
        check-count: u0
      }
    )
    (map-set action-registry 
      { action-name: "breaking glass" }
      {
        can-undo: false,
        consequence-level: CONSEQUENCE-LEVEL-MEDIUM,
        advice: "Shattered pieces don't magically reassemble. Handle with care.",
        category: "physical",
        permanent-reason: "Molecular bonds are permanently severed in glass fracture",
        added-by: CONTRACT-OWNER,
        check-count: u0
      }
    )
    (map-set action-registry 
      { action-name: "aging" }
      {
        can-undo: false,
        consequence-level: CONSEQUENCE-LEVEL-EXTREME,
        advice: "Time moves forward only. Embrace each moment as it comes.",
        category: "temporal",
        permanent-reason: "Entropy increases irreversibly according to physics",
        added-by: CONTRACT-OWNER,
        check-count: u0
      }
    )
    (map-set action-registry 
      { action-name: "burning paper" }
      {
        can-undo: false,
        consequence-level: CONSEQUENCE-LEVEL-HIGH,
        advice: "Ashes to ashes. Chemical reactions are one-way streets.",
        category: "chemical",
        permanent-reason: "Combustion creates irreversible chemical changes",
        added-by: CONTRACT-OWNER,
        check-count: u0
      }
    )
    (var-set total-actions u6)
    true
  )
)

;; Public function to check if an action can be undone
(define-public (check-undo-availability (action (string-ascii 50)))
  (let 
    (
      (action-data (map-get? action-registry { action-name: action }))
      (current-block stacks-block-height)
      (user tx-sender)
    )
    (if (is-some action-data)
      (let
        (
          (unwrapped-data (unwrap-panic action-data))
          (new-check-count (+ (get check-count unwrapped-data) u1))
          (user-check-data (default-to { check-count: u0, first-check: current-block, last-check: current-block }
                                       (map-get? user-checks { user: user, action: action })))
        )
        (begin
          ;; Update action check count
          (map-set action-registry 
            { action-name: action }
            (merge unwrapped-data { check-count: new-check-count })
          )
          ;; Update user check history
          (map-set user-checks
            { user: user, action: action }
            (merge user-check-data 
              { 
                check-count: (+ (get check-count user-check-data) u1),
                last-check: current-block 
              }
            )
          )
          ;; Update user statistics
          (update-user-stats user (get consequence-level unwrapped-data))
          ;; Increment total checks
          (var-set total-checks (+ (var-get total-checks) u1))
          ;; Return the action data
          (ok {
            can-undo: (get can-undo unwrapped-data),
            consequence-level: (get consequence-level unwrapped-data),
            advice: (get advice unwrapped-data),
            category: (get category unwrapped-data),
            permanent-reason: (get permanent-reason unwrapped-data),
            times-checked: new-check-count
          })
        )
      )
      (err ERR-NOT-FOUND)
    )
  )
)

;; Public function to add a new action (admin only)
(define-public (add-action 
    (action (string-ascii 50))
    (can-undo bool)
    (consequence-level uint)
    (advice (string-ascii 200))
    (category (string-ascii 30))
    (permanent-reason (string-ascii 150))
  )
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) (err ERR-UNAUTHORIZED))
    (asserts! (is-none (map-get? action-registry { action-name: action })) (err ERR-ALREADY-EXISTS))
    (asserts! (<= consequence-level CONSEQUENCE-LEVEL-EXTREME) (err ERR-INVALID-INPUT))
    (asserts! (>= consequence-level CONSEQUENCE-LEVEL-LOW) (err ERR-INVALID-INPUT))
    (map-set action-registry
      { action-name: action }
      {
        can-undo: can-undo,
        consequence-level: consequence-level,
        advice: advice,
        category: category,
        permanent-reason: permanent-reason,
        added-by: tx-sender,
        check-count: u0
      }
    )
    (var-set total-actions (+ (var-get total-actions) u1))
    (ok true)
  )
)

;; Read-only function to get action details
(define-read-only (get-action-details (action (string-ascii 50)))
  (map-get? action-registry { action-name: action })
)

;; Read-only function to get user check history
(define-read-only (get-user-check-history (user principal) (action (string-ascii 50)))
  (map-get? user-checks { user: user, action: action })
)

;; Read-only function to get user statistics
(define-read-only (get-user-stats (user principal))
  (map-get? user-stats { user: user })
)

;; Read-only function to get contract statistics
(define-read-only (get-contract-stats)
  {
    total-checks: (var-get total-checks),
    total-actions: (var-get total-actions),
    contract-active: (var-get contract-active)
  }
)

;; Read-only function to check if action exists
(define-read-only (action-exists (action (string-ascii 50)))
  (is-some (map-get? action-registry { action-name: action }))
)

;; Read-only function to get consequence level description
(define-read-only (get-consequence-description (level uint))
  (if (is-eq level CONSEQUENCE-LEVEL-LOW)
    "Low - Minor inconvenience, easily manageable"
    (if (is-eq level CONSEQUENCE-LEVEL-MEDIUM)
      "Medium - Noticeable impact, requires adaptation"
      (if (is-eq level CONSEQUENCE-LEVEL-HIGH)
        "High - Significant consequences, hard to work around"
        (if (is-eq level CONSEQUENCE-LEVEL-EXTREME)
          "Extreme - Life-changing impact, acceptance is key"
          "Unknown consequence level"
        )
      )
    )
  )
)

;; Private function to update user statistics
(define-private (update-user-stats (user principal) (consequence-level uint))
  (let
    (
      (current-stats (default-to 
                       { total-checks: u0, high-consequence-checks: u0, last-activity: u0 }
                       (map-get? user-stats { user: user })))
      (is-high-consequence (>= consequence-level CONSEQUENCE-LEVEL-HIGH))
    )
    (map-set user-stats
      { user: user }
      {
        total-checks: (+ (get total-checks current-stats) u1),
        high-consequence-checks: (if is-high-consequence 
                                   (+ (get high-consequence-checks current-stats) u1)
                                   (get high-consequence-checks current-stats)),
        last-activity: stacks-block-height
      }
    )
  )
)

;; Initialize the contract with predefined actions
(initialize-actions)
