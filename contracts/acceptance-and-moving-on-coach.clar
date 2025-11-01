;; title: acceptance-and-moving-on-coach
;; version: 1.0.0
;; summary: Provides affirmations for living with consequences
;; description: A supportive smart contract that helps users accept permanent consequences
;;              through affirmations, progress tracking, and milestone achievements.

;; Error constants
(define-constant ERR-NOT-FOUND u404)
(define-constant ERR-UNAUTHORIZED u401)
(define-constant ERR-INVALID-INPUT u400)
(define-constant ERR-ALREADY-CLAIMED u409)
(define-constant ERR-NOT-ELIGIBLE u403)

;; Milestone thresholds
(define-constant MILESTONE-BEGINNER u5)
(define-constant MILESTONE-INTERMEDIATE u15)
(define-constant MILESTONE-ADVANCED u30)
(define-constant MILESTONE-MASTER u50)
(define-constant MILESTONE-ENLIGHTENED u100)

;; Affirmation categories
(define-constant CATEGORY-ACCEPTANCE u1)
(define-constant CATEGORY-GROWTH u2)
(define-constant CATEGORY-RESILIENCE u3)
(define-constant CATEGORY-MINDFULNESS u4)
(define-constant CATEGORY-FORGIVENESS u5)

;; Contract owner
(define-constant CONTRACT-OWNER tx-sender)

;; Data variables for contract state
(define-data-var total-affirmations-given uint u0)
(define-data-var total-users uint u0)
(define-data-var total-milestones-reached uint u0)
(define-data-var affirmation-count uint u0)

;; User progress tracking
(define-map user-progress
  { user: principal }
  {
    affirmations-received: uint,
    current-streak: uint,
    longest-streak: uint,
    last-affirmation-block: uint,
    total-reflection-points: uint,
    acceptance-level: uint,
    joined-at: uint
  }
)

;; Milestone achievements
(define-map user-milestones
  { user: principal, milestone: uint }
  {
    achieved: bool,
    achieved-at: uint,
    celebration-message: (string-ascii 150)
  }
)

;; User reflections and notes
(define-map user-reflections
  { user: principal, reflection-id: uint }
  {
    text: (string-ascii 300),
    category: uint,
    created-at: uint,
    helpful-count: uint
  }
)

;; Affirmation library
(define-map affirmation-library
  { affirmation-id: uint }
  {
    text: (string-ascii 200),
    category: uint,
    times-given: uint,
    helpfulness-score: uint
  }
)

;; Community support metrics
(define-map community-stats
  { category: uint }
  {
    total-affirmations: uint,
    active-users: uint
  }
)

;; Initialize affirmations library
(define-private (initialize-affirmations)
  (begin
    (map-set affirmation-library
      { affirmation-id: u1 }
      {
        text: "It's okay to make mistakes. They help you grow stronger and wiser.",
        category: CATEGORY-GROWTH,
        times-given: u0,
        helpfulness-score: u0
      }
    )
    (map-set affirmation-library
      { affirmation-id: u2 }
      {
        text: "You cannot change the past, but you can shape your future with wisdom.",
        category: CATEGORY-ACCEPTANCE,
        times-given: u0,
        helpfulness-score: u0
      }
    )
    (map-set affirmation-library
      { affirmation-id: u3 }
      {
        text: "Every moment is a chance to start fresh. Your past doesn't define you.",
        category: CATEGORY-RESILIENCE,
        times-given: u0,
        helpfulness-score: u0
      }
    )
    (map-set affirmation-library
      { affirmation-id: u4 }
      {
        text: "Forgive yourself. You did the best you could with what you knew then.",
        category: CATEGORY-FORGIVENESS,
        times-given: u0,
        helpfulness-score: u0
      }
    )
    (map-set affirmation-library
      { affirmation-id: u5 }
      {
        text: "Life happens one moment at a time. Be present, be aware, be at peace.",
        category: CATEGORY-MINDFULNESS,
        times-given: u0,
        helpfulness-score: u0
      }
    )
    (map-set affirmation-library
      { affirmation-id: u6 }
      {
        text: "Regret is a teacher, not a prison. Learn the lesson and move forward.",
        category: CATEGORY-GROWTH,
        times-given: u0,
        helpfulness-score: u0
      }
    )
    (map-set affirmation-library
      { affirmation-id: u7 }
      {
        text: "You are more than your mistakes. You are your capacity to learn and love.",
        category: CATEGORY-ACCEPTANCE,
        times-given: u0,
        helpfulness-score: u0
      }
    )
    (map-set affirmation-library
      { affirmation-id: u8 }
      {
        text: "The only way out is through. Embrace the journey of healing.",
        category: CATEGORY-RESILIENCE,
        times-given: u0,
        helpfulness-score: u0
      }
    )
    (var-set affirmation-count u8)
    true
  )
)

;; Public function to get a daily affirmation
(define-public (get-affirmation)
  (let
    (
      (user tx-sender)
      (current-block stacks-block-height)
      (user-data (default-to 
                   {
                     affirmations-received: u0,
                     current-streak: u0,
                     longest-streak: u0,
                     last-affirmation-block: u0,
                     total-reflection-points: u0,
                     acceptance-level: u1,
                     joined-at: current-block
                   }
                   (map-get? user-progress { user: user })))
      (is-new-user (is-eq (get affirmations-received user-data) u0))
      (affirmation-id (+ (mod current-block (var-get affirmation-count)) u1))
      (affirmation-data (unwrap! (map-get? affirmation-library { affirmation-id: affirmation-id }) 
                                 (err ERR-NOT-FOUND)))
      (new-affirmations-count (+ (get affirmations-received user-data) u1))
      (blocks-since-last (- current-block (get last-affirmation-block user-data)))
      (streak-maintained (and (> blocks-since-last u0) (<= blocks-since-last u150)))
      (new-streak (if streak-maintained 
                     (+ (get current-streak user-data) u1)
                     u1))
      (new-longest-streak (if (> new-streak (get longest-streak user-data))
                             new-streak
                             (get longest-streak user-data)))
    )
    (begin
      ;; Update user progress
      (map-set user-progress
        { user: user }
        {
          affirmations-received: new-affirmations-count,
          current-streak: new-streak,
          longest-streak: new-longest-streak,
          last-affirmation-block: current-block,
          total-reflection-points: (+ (get total-reflection-points user-data) u10),
          acceptance-level: (calculate-acceptance-level new-affirmations-count),
          joined-at: (get joined-at user-data)
        }
      )
      ;; Update affirmation usage stats
      (map-set affirmation-library
        { affirmation-id: affirmation-id }
        (merge affirmation-data { times-given: (+ (get times-given affirmation-data) u1) })
      )
      ;; Increment global counters
      (var-set total-affirmations-given (+ (var-get total-affirmations-given) u1))
      (if is-new-user
        (var-set total-users (+ (var-get total-users) u1))
        true
      )
      ;; Check for milestone achievements
      (check-and-award-milestone user new-affirmations-count)
      ;; Return success with affirmation
      (ok {
        affirmation: (get text affirmation-data),
        category: (get category affirmation-data),
        your-progress: new-affirmations-count,
        current-streak: new-streak,
        acceptance-level: (calculate-acceptance-level new-affirmations-count)
      })
    )
  )
)

;; Public function to record a personal reflection
(define-public (record-reflection (text (string-ascii 300)) (category uint))
  (let
    (
      (user tx-sender)
      (user-data (unwrap! (map-get? user-progress { user: user }) (err ERR-NOT-FOUND)))
      (reflection-id (get affirmations-received user-data))
    )
    (begin
      (asserts! (<= category CATEGORY-FORGIVENESS) (err ERR-INVALID-INPUT))
      (asserts! (>= category CATEGORY-ACCEPTANCE) (err ERR-INVALID-INPUT))
      (map-set user-reflections
        { user: user, reflection-id: reflection-id }
        {
          text: text,
          category: category,
          created-at: stacks-block-height,
          helpful-count: u0
        }
      )
      (map-set user-progress
        { user: user }
        (merge user-data { total-reflection-points: (+ (get total-reflection-points user-data) u25) })
      )
      (ok true)
    )
  )
)

;; Public function to add custom affirmation (admin only)
(define-public (add-affirmation (text (string-ascii 200)) (category uint))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) (err ERR-UNAUTHORIZED))
    (asserts! (<= category CATEGORY-FORGIVENESS) (err ERR-INVALID-INPUT))
    (asserts! (>= category CATEGORY-ACCEPTANCE) (err ERR-INVALID-INPUT))
    (let
      (
        (new-id (+ (var-get affirmation-count) u1))
      )
      (map-set affirmation-library
        { affirmation-id: new-id }
        {
          text: text,
          category: category,
          times-given: u0,
          helpfulness-score: u0
        }
      )
      (var-set affirmation-count new-id)
      (ok new-id)
    )
  )
)

;; Read-only function to get user progress
(define-read-only (get-user-progress (user principal))
  (map-get? user-progress { user: user })
)

;; Read-only function to get milestone status
(define-read-only (get-milestone-status (user principal) (milestone uint))
  (map-get? user-milestones { user: user, milestone: milestone })
)

;; Read-only function to get user reflection
(define-read-only (get-user-reflection (user principal) (reflection-id uint))
  (map-get? user-reflections { user: user, reflection-id: reflection-id })
)

;; Read-only function to get global statistics
(define-read-only (get-global-stats)
  {
    total-affirmations-given: (var-get total-affirmations-given),
    total-users: (var-get total-users),
    total-milestones-reached: (var-get total-milestones-reached),
    available-affirmations: (var-get affirmation-count)
  }
)

;; Read-only function to get affirmation by ID
(define-read-only (get-affirmation-by-id (affirmation-id uint))
  (map-get? affirmation-library { affirmation-id: affirmation-id })
)

;; Read-only function to get acceptance level name
(define-read-only (get-acceptance-level-name (level uint))
  (if (is-eq level u1)
    "Beginner - Starting the journey"
    (if (is-eq level u2)
      "Explorer - Finding your path"
      (if (is-eq level u3)
        "Seeker - Embracing growth"
        (if (is-eq level u4)
          "Sage - Wisdom in acceptance"
          (if (is-eq level u5)
            "Master - Living in peace"
            "Unknown level"
          )
        )
      )
    )
  )
)

;; Private function to calculate acceptance level
(define-private (calculate-acceptance-level (total-affirmations uint))
  (if (< total-affirmations MILESTONE-BEGINNER)
    u1
    (if (< total-affirmations MILESTONE-INTERMEDIATE)
      u2
      (if (< total-affirmations MILESTONE-ADVANCED)
        u3
        (if (< total-affirmations MILESTONE-MASTER)
          u4
          u5
        )
      )
    )
  )
)

;; Private function to check and award milestones
(define-private (check-and-award-milestone (user principal) (count uint))
  (let
    (
      (milestone-to-check (if (is-eq count MILESTONE-BEGINNER)
                            (some MILESTONE-BEGINNER)
                            (if (is-eq count MILESTONE-INTERMEDIATE)
                              (some MILESTONE-INTERMEDIATE)
                              (if (is-eq count MILESTONE-ADVANCED)
                                (some MILESTONE-ADVANCED)
                                (if (is-eq count MILESTONE-MASTER)
                                  (some MILESTONE-MASTER)
                                  (if (is-eq count MILESTONE-ENLIGHTENED)
                                    (some MILESTONE-ENLIGHTENED)
                                    none
                                  )
                                )
                              )
                            )))
    )
    (match milestone-to-check
      milestone-value
      (let
        (
          (existing-milestone (map-get? user-milestones { user: user, milestone: milestone-value }))
        )
        (if (is-none existing-milestone)
          (begin
            (map-set user-milestones
              { user: user, milestone: milestone-value }
              {
                achieved: true,
                achieved-at: stacks-block-height,
                celebration-message: (get-milestone-message milestone-value)
              }
            )
            (var-set total-milestones-reached (+ (var-get total-milestones-reached) u1))
            true
          )
          true
        )
      )
      true
    )
  )
)

;; Private function to get milestone message
(define-private (get-milestone-message (milestone uint))
  (if (is-eq milestone MILESTONE-BEGINNER)
    "First steps matter! You're building a foundation of self-acceptance."
    (if (is-eq milestone MILESTONE-INTERMEDIATE)
      "You're making real progress! Growth comes from consistent effort."
      (if (is-eq milestone MILESTONE-ADVANCED)
        "Amazing journey! You're developing deep wisdom and resilience."
        (if (is-eq milestone MILESTONE-MASTER)
          "Master level achieved! You embody the spirit of acceptance."
          "Enlightened one! You've reached the peak of self-acceptance."
        )
      )
    )
  )
)

;; Initialize the contract with affirmations
(initialize-affirmations)
