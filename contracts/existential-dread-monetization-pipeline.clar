;; Existential Dread Monetization Pipeline
;; A revolutionary smart contract that transforms quarter-life crises into valuable LinkedIn content
;; Complete with authenticity scoring and engagement metrics

;; Constants
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_UNAUTHORIZED (err u100))
(define-constant ERR_CRISIS_NOT_FOUND (err u101))
(define-constant ERR_ALREADY_PROCESSED (err u102))
(define-constant ERR_INSUFFICIENT_DREAD (err u103))
(define-constant ERR_INVALID_CATEGORY (err u104))
(define-constant ERR_CONTENT_EXISTS (err u105))
(define-constant ERR_INVALID_ENGAGEMENT (err u106))

;; Crisis Categories
(define-constant QUARTER_LIFE u1)
(define-constant CAREER_DOUBT u2)
(define-constant IMPOSTOR_SYNDROME u3)
(define-constant CREATIVE_BLOCK u4)
(define-constant EXISTENTIAL_VOID u5)

;; Data Variables
(define-data-var total-crises-processed uint u0)
(define-data-var total-content-generated uint u0)
(define-data-var platform-revenue uint u0)
(define-data-var authenticity-threshold uint u50)

;; Data Maps
(define-map crisis-registry
  { crisis-id: uint }
  {
    creator: principal,
    category: uint,
    dread-level: uint,
    description: (string-ascii 500),
    timestamp: uint,
    processed: bool,
    authenticity-score: uint
  }
)

(define-map generated-content
  { content-id: uint }
  {
    crisis-id: uint,
    creator: principal,
    content-type: (string-ascii 50),
    title: (string-ascii 200),
    body: (string-ascii 1000),
    engagement-score: uint,
    monetization-value: uint,
    timestamp: uint
  }
)

(define-map user-stats
  { user: principal }
  {
    total-crises: uint,
    total-content: uint,
    total-earnings: uint,
    authenticity-rating: uint,
    last-crisis: uint
  }
)

(define-map engagement-metrics
  { content-id: uint }
  {
    views: uint,
    likes: uint,
    comments: uint,
    shares: uint,
    viral-potential: uint
  }
)

;; Public Functions

;; Submit a new existential crisis for processing
(define-public (submit-crisis (category uint) (dread-level uint) (description (string-ascii 500)))
  (let
    (
      (crisis-id (+ (var-get total-crises-processed) u1))
      (current-user tx-sender)
      (authenticity (calculate-authenticity-score dread-level category))
    )
    (asserts! (and (>= category u1) (<= category u5)) ERR_INVALID_CATEGORY)
    (asserts! (and (>= dread-level u1) (<= dread-level u100)) ERR_INSUFFICIENT_DREAD)
    (asserts! (>= authenticity (var-get authenticity-threshold)) ERR_INSUFFICIENT_DREAD)
    
    (map-set crisis-registry
      { crisis-id: crisis-id }
      {
        creator: current-user,
        category: category,
        dread-level: dread-level,
        description: description,
        timestamp: stacks-block-height,
        processed: false,
        authenticity-score: authenticity
      }
    )
    
    (update-user-stats current-user crisis-id)
    (var-set total-crises-processed crisis-id)
    
    (ok crisis-id)
  )
)

;; Generate LinkedIn content from crisis
(define-public (generate-content (crisis-id uint) (content-type (string-ascii 50)))
  (let
    (
      (crisis-data (unwrap! (map-get? crisis-registry { crisis-id: crisis-id }) ERR_CRISIS_NOT_FOUND))
      (content-id (+ (var-get total-content-generated) u1))
      (monetization-value (calculate-monetization-value (get dread-level crisis-data) (get category crisis-data)))
    )
    (asserts! (is-eq tx-sender (get creator crisis-data)) ERR_UNAUTHORIZED)
    (asserts! (not (get processed crisis-data)) ERR_ALREADY_PROCESSED)
    
    (let
      (
        (generated-title (generate-crisis-title (get category crisis-data) (get dread-level crisis-data)))
        (generated-body (generate-crisis-content (get description crisis-data) (get category crisis-data)))
        (engagement-score (predict-engagement (get authenticity-score crisis-data) (get dread-level crisis-data)))
      )
      
      (map-set generated-content
        { content-id: content-id }
        {
          crisis-id: crisis-id,
          creator: tx-sender,
          content-type: content-type,
          title: generated-title,
          body: generated-body,
          engagement-score: engagement-score,
          monetization-value: monetization-value,
          timestamp: stacks-block-height
        }
      )
      
      (map-set crisis-registry
        { crisis-id: crisis-id }
        (merge crisis-data { processed: true })
      )
      
      (var-set total-content-generated content-id)
      (var-set platform-revenue (+ (var-get platform-revenue) monetization-value))
      
      (ok content-id)
    )
  )
)

;; Update engagement metrics
(define-public (update-engagement (content-id uint) (views uint) (likes uint) (comments uint) (shares uint))
  (let
    (
      (content-data (unwrap! (map-get? generated-content { content-id: content-id }) ERR_CRISIS_NOT_FOUND))
      (viral-score (calculate-viral-potential views likes comments shares))
    )
    (asserts! (is-eq tx-sender (get creator content-data)) ERR_UNAUTHORIZED)
    
    (map-set engagement-metrics
      { content-id: content-id }
      {
        views: views,
        likes: likes,
        comments: comments,
        shares: shares,
        viral-potential: viral-score
      }
    )
    
    (ok viral-score)
  )
)

;; Claim earnings from viral content
(define-public (claim-earnings (content-id uint))
  (let
    (
      (content-data (unwrap! (map-get? generated-content { content-id: content-id }) ERR_CRISIS_NOT_FOUND))
      (engagement-data (unwrap! (map-get? engagement-metrics { content-id: content-id }) ERR_CRISIS_NOT_FOUND))
      (earnings (calculate-earnings (get monetization-value content-data) (get viral-potential engagement-data)))
    )
    (asserts! (is-eq tx-sender (get creator content-data)) ERR_UNAUTHORIZED)
    
    (let
      (
        (current-stats (default-to 
          { total-crises: u0, total-content: u0, total-earnings: u0, authenticity-rating: u50, last-crisis: u0 }
          (map-get? user-stats { user: tx-sender })
        ))
      )
      (map-set user-stats
        { user: tx-sender }
        (merge current-stats { total-earnings: (+ (get total-earnings current-stats) earnings) })
      )
    )
    
    (ok earnings)
  )
)

;; Read-only Functions

;; Get crisis details
(define-read-only (get-crisis (crisis-id uint))
  (map-get? crisis-registry { crisis-id: crisis-id })
)

;; Get generated content
(define-read-only (get-content (content-id uint))
  (map-get? generated-content { content-id: content-id })
)

;; Get user statistics
(define-read-only (get-user-stats (user principal))
  (map-get? user-stats { user: user })
)

;; Get platform statistics
(define-read-only (get-platform-stats)
  {
    total-crises: (var-get total-crises-processed),
    total-content: (var-get total-content-generated),
    platform-revenue: (var-get platform-revenue),
    authenticity-threshold: (var-get authenticity-threshold)
  }
)

;; Private Functions

;; Calculate authenticity score based on dread level and category
(define-private (calculate-authenticity-score (dread-level uint) (category uint))
  (let
    (
      (base-score (* dread-level u2))
      (category-modifier (if (is-eq category EXISTENTIAL_VOID) u20 u10))
    )
    (if (> (+ base-score category-modifier) u100)
      u100
      (+ base-score category-modifier)
    )
  )
)

;; Calculate monetization value
(define-private (calculate-monetization-value (dread-level uint) (category uint))
  (let
    (
      (base-value (* dread-level u5))
      (category-multiplier (if (is-eq category QUARTER_LIFE) u3 u2))
    )
    (* base-value category-multiplier)
  )
)

;; Generate crisis title based on category
(define-private (generate-crisis-title (category uint) (dread-level uint))
  (if (is-eq category QUARTER_LIFE)
    "Why I'm 25 and Still Don't Know What I'm Doing (And That's Actually Okay)"
    (if (is-eq category CAREER_DOUBT)
      "I Quit My Job to Find Myself and Here's What I Learned"
      (if (is-eq category IMPOSTOR_SYNDROME)
        "The Day I Realized Everyone is Just Winging It (Including Me)"
        (if (is-eq category CREATIVE_BLOCK)
          "How My Creative Crisis Became My Greatest Breakthrough"
          "Staring Into the Void: A Millennial's Guide to Existential Dread"
        )
      )
    )
  )
)

;; Generate crisis content
(define-private (generate-crisis-content (description (string-ascii 500)) (category uint))
  (if (is-eq category QUARTER_LIFE)
    "Let me be vulnerable for a moment. Last week, I had a complete breakdown in aisle 7 of Target. Why? Because I realized I'm 25 and still eating cereal for dinner. But here's the plot twist - that breakdown was exactly what I needed. Sometimes our lowest moments become our launching pads. #authenticity #growth"
    "I used to think having my life figured out by 30 was mandatory. Spoiler alert: it's not. In this post, I share my journey from corporate confusion to authentic living, and why your quarter-life crisis might be your quarter-life calling. The comments section is going to be therapeutic. #vulnerability #careerchange"
  )
)

;; Predict engagement score
(define-private (predict-engagement (authenticity-score uint) (dread-level uint))
  (let
    (
      (base-engagement (* authenticity-score u2))
      (dread-bonus (if (> dread-level u80) u50 u20))
    )
    (+ base-engagement dread-bonus)
  )
)

;; Calculate viral potential
(define-private (calculate-viral-potential (views uint) (likes uint) (comments uint) (shares uint))
  (let
    (
      (engagement-rate (if (> views u0) (/ (* (+ likes comments shares) u100) views) u0))
      (viral-threshold u15)
    )
    (if (> engagement-rate viral-threshold) 
      (+ engagement-rate u50)
      engagement-rate
    )
  )
)

;; Calculate earnings based on performance
(define-private (calculate-earnings (base-value uint) (viral-potential uint))
  (let
    (
      (multiplier (if (> viral-potential u50) u5 u2))
    )
    (* base-value multiplier)
  )
)

;; Update user statistics
(define-private (update-user-stats (user principal) (crisis-id uint))
  (let
    (
      (current-stats (default-to 
        { total-crises: u0, total-content: u0, total-earnings: u0, authenticity-rating: u50, last-crisis: u0 }
        (map-get? user-stats { user: user })
      ))
    )
    (map-set user-stats
      { user: user }
      {
        total-crises: (+ (get total-crises current-stats) u1),
        total-content: (get total-content current-stats),
        total-earnings: (get total-earnings current-stats),
        authenticity-rating: (get authenticity-rating current-stats),
        last-crisis: crisis-id
      }
    )
  )
)

