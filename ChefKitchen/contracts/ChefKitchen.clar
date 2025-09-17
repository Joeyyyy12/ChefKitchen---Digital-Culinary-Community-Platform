;; ChefKitchen - Digital Culinary Community Platform
;; A blockchain-based platform for cooking techniques, dish logs,
;; and chef community rewards

;; Contract constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-unauthorized (err u103))
(define-constant err-invalid-input (err u104))

;; Token constants
(define-constant token-name "ChefKitchen Flavor Token")
(define-constant token-symbol "CFT")
(define-constant token-decimals u6)
(define-constant token-max-supply u51000000000) ;; 51k tokens with 6 decimals

;; Reward amounts (in micro-tokens)
(define-constant reward-cook u2100000) ;; 2.1 CFT
(define-constant reward-technique u3500000) ;; 3.5 CFT
(define-constant reward-milestone u8400000) ;; 8.4 CFT

;; Data variables
(define-data-var total-supply uint u0)
(define-data-var next-technique-id uint u1)
(define-data-var next-dish-id uint u1)

;; Token balances
(define-map token-balances principal uint)

;; Chef profiles
(define-map chef-profiles
  principal
  {
    username: (string-ascii 24),
    cuisine-type: (string-ascii 12), ;; "french", "italian", "asian", "fusion", "pastry"
    dishes-cooked: uint,
    techniques-shared: uint,
    skill-level: uint, ;; 1-5
    total-prep-time: uint, ;; minutes
    join-date: uint
  }
)

;; Cooking techniques
(define-map cooking-techniques
  uint
  {
    technique-name: (string-ascii 14),
    difficulty: (string-ascii 8), ;; "basic", "intermediate", "advanced"
    category: (string-ascii 10), ;; "knife", "heat", "sauce", "baking", "prep"
    equipment: (string-ascii 14),
    time-required: uint, ;; minutes
    temperature: uint, ;; celsius (0 if not applicable)
    instructor: principal,
    usage-count: uint,
    average-rating: uint
  }
)

;; Dish logs
(define-map dish-logs
  uint
  {
    technique-id: uint,
    chef: principal,
    dish-name: (string-ascii 14),
    prep-time: uint, ;; minutes
    cook-temp: uint, ;; celsius
    servings: uint,
    taste-rating: uint, ;; 1-5
    presentation: uint, ;; 1-5
    dish-notes: (string-ascii 40),
    cook-date: uint,
    successful: bool
  }
)

;; Technique reviews
(define-map technique-reviews
  { technique-id: uint, reviewer: principal }
  {
    rating: uint, ;; 1-10
    review-text: (string-ascii 40),
    clarity: (string-ascii 6), ;; "clear", "ok", "confusing"
    review-date: uint,
    fire-votes: uint
  }
)

;; Chef milestones
(define-map chef-milestones
  { chef: principal, milestone: (string-ascii 12) }
  {
    achievement-date: uint,
    dish-count: uint
  }
)

;; Helper function to get or create profile
(define-private (get-or-create-profile (chef principal))
  (match (map-get? chef-profiles chef)
    profile profile
    {
      username: "",
      cuisine-type: "fusion",
      dishes-cooked: u0,
      techniques-shared: u0,
      skill-level: u1,
      total-prep-time: u0,
      join-date: stacks-block-height
    }
  )
)

;; Token functions
(define-read-only (get-name)
  (ok token-name)
)

(define-read-only (get-symbol)
  (ok token-symbol)
)

(define-read-only (get-decimals)
  (ok token-decimals)
)

(define-read-only (get-balance (user principal))
  (ok (default-to u0 (map-get? token-balances user)))
)

(define-private (mint-tokens (recipient principal) (amount uint))
  (let (
    (current-balance (default-to u0 (map-get? token-balances recipient)))
    (new-balance (+ current-balance amount))
    (new-total-supply (+ (var-get total-supply) amount))
  )
    (asserts! (<= new-total-supply token-max-supply) err-invalid-input)
    (map-set token-balances recipient new-balance)
    (var-set total-supply new-total-supply)
    (ok amount)
  )
)

;; Add cooking technique
(define-public (add-cooking-technique (technique-name (string-ascii 14)) (difficulty (string-ascii 8)) (category (string-ascii 10)) (equipment (string-ascii 14)) (time-required uint) (temperature uint))
  (let (
    (technique-id (var-get next-technique-id))
    (profile (get-or-create-profile tx-sender))
  )
    (asserts! (> (len technique-name) u0) err-invalid-input)
    (asserts! (> time-required u0) err-invalid-input)
    (asserts! (<= temperature u300) err-invalid-input)
    
    (map-set cooking-techniques technique-id {
      technique-name: technique-name,
      difficulty: difficulty,
      category: category,
      equipment: equipment,
      time-required: time-required,
      temperature: temperature,
      instructor: tx-sender,
      usage-count: u0,
      average-rating: u0
    })
    
    ;; Update profile
    (map-set chef-profiles tx-sender
      (merge profile {techniques-shared: (+ (get techniques-shared profile) u1)})
    )
    
    ;; Award technique sharing tokens
    (try! (mint-tokens tx-sender reward-technique))
    
    (var-set next-technique-id (+ technique-id u1))
    (print {action: "cooking-technique-added", technique-id: technique-id, instructor: tx-sender})
    (ok technique-id)
  )
)

;; Log dish cooking
(define-public (log-dish (technique-id uint) (dish-name (string-ascii 14)) (prep-time uint) (cook-temp uint) (servings uint) (taste-rating uint) (presentation uint) (dish-notes (string-ascii 40)) (successful bool))
  (let (
    (dish-id (var-get next-dish-id))
    (technique (unwrap! (map-get? cooking-techniques technique-id) err-not-found))
    (profile (get-or-create-profile tx-sender))
  )
    (asserts! (> (len dish-name) u0) err-invalid-input)
    (asserts! (> prep-time u0) err-invalid-input)
    (asserts! (> servings u0) err-invalid-input)
    (asserts! (and (>= taste-rating u1) (<= taste-rating u5)) err-invalid-input)
    (asserts! (and (>= presentation u1) (<= presentation u5)) err-invalid-input)
    
    (map-set dish-logs dish-id {
      technique-id: technique-id,
      chef: tx-sender,
      dish-name: dish-name,
      prep-time: prep-time,
      cook-temp: cook-temp,
      servings: servings,
      taste-rating: taste-rating,
      presentation: presentation,
      dish-notes: dish-notes,
      cook-date: stacks-block-height,
      successful: successful
    })
    
    ;; Update technique usage if successful
    (if successful
      (map-set cooking-techniques technique-id
        (merge technique {usage-count: (+ (get usage-count technique) u1)})
      )
      true
    )
    
    ;; Update profile
    (if successful
      (begin
        (map-set chef-profiles tx-sender
          (merge profile {
            dishes-cooked: (+ (get dishes-cooked profile) u1),
            total-prep-time: (+ (get total-prep-time profile) prep-time),
            skill-level: (+ (get skill-level profile) (/ (+ taste-rating presentation) u10))
          })
        )
        (try! (mint-tokens tx-sender reward-cook))
        true
      )
      (begin
        (try! (mint-tokens tx-sender (/ reward-cook u3)))
        true
      )
    )
    
    (var-set next-dish-id (+ dish-id u1))
    (print {action: "dish-logged", dish-id: dish-id, technique-id: technique-id})
    (ok dish-id)
  )
)

;; Write technique review
(define-public (write-review (technique-id uint) (rating uint) (review-text (string-ascii 40)) (clarity (string-ascii 6)))
  (let (
    (technique (unwrap! (map-get? cooking-techniques technique-id) err-not-found))
    (profile (get-or-create-profile tx-sender))
  )
    (asserts! (and (>= rating u1) (<= rating u10)) err-invalid-input)
    (asserts! (> (len review-text) u0) err-invalid-input)
    (asserts! (is-none (map-get? technique-reviews {technique-id: technique-id, reviewer: tx-sender})) err-already-exists)
    
    (map-set technique-reviews {technique-id: technique-id, reviewer: tx-sender} {
      rating: rating,
      review-text: review-text,
      clarity: clarity,
      review-date: stacks-block-height,
      fire-votes: u0
    })
    
    ;; Update technique average rating (simplified calculation)
    (let (
      (current-avg (get average-rating technique))
      (usage-count (get usage-count technique))
      (new-avg (if (> usage-count u0)
                 (/ (+ (* current-avg usage-count) rating) (+ usage-count u1))
                 rating))
    )
      (map-set cooking-techniques technique-id (merge technique {average-rating: new-avg}))
    )
    
    (print {action: "review-written", technique-id: technique-id, reviewer: tx-sender})
    (ok true)
  )
)

;; Vote review fire
(define-public (vote-fire (technique-id uint) (reviewer principal))
  (let (
    (review (unwrap! (map-get? technique-reviews {technique-id: technique-id, reviewer: reviewer}) err-not-found))
  )
    (asserts! (not (is-eq tx-sender reviewer)) err-unauthorized)
    
    (map-set technique-reviews {technique-id: technique-id, reviewer: reviewer}
      (merge review {fire-votes: (+ (get fire-votes review) u1)})
    )
    
    (print {action: "review-voted-fire", technique-id: technique-id, reviewer: reviewer})
    (ok true)
  )
)

;; Update cuisine type
(define-public (update-cuisine-type (new-cuisine-type (string-ascii 12)))
  (let (
    (profile (get-or-create-profile tx-sender))
  )
    (asserts! (> (len new-cuisine-type) u0) err-invalid-input)
    
    (map-set chef-profiles tx-sender (merge profile {cuisine-type: new-cuisine-type}))
    
    (print {action: "cuisine-type-updated", chef: tx-sender, type: new-cuisine-type})
    (ok true)
  )
)

;; Claim milestone
(define-public (claim-milestone (milestone (string-ascii 12)))
  (let (
    (profile (get-or-create-profile tx-sender))
  )
    (asserts! (is-none (map-get? chef-milestones {chef: tx-sender, milestone: milestone})) err-already-exists)
    
    ;; Check milestone requirements
    (let (
      (milestone-met
        (if (is-eq milestone "cook-95") (>= (get dishes-cooked profile) u95)
        (if (is-eq milestone "teacher-18") (>= (get techniques-shared profile) u18)
        false)))
    )
      (asserts! milestone-met err-unauthorized)
      
      ;; Record milestone
      (map-set chef-milestones {chef: tx-sender, milestone: milestone} {
        achievement-date: stacks-block-height,
        dish-count: (get dishes-cooked profile)
      })
      
      ;; Award milestone tokens
      (try! (mint-tokens tx-sender reward-milestone))
      
      (print {action: "milestone-claimed", chef: tx-sender, milestone: milestone})
      (ok true)
    )
  )
)

;; Update username
(define-public (update-username (new-username (string-ascii 24)))
  (let (
    (profile (get-or-create-profile tx-sender))
  )
    (asserts! (> (len new-username) u0) err-invalid-input)
    (map-set chef-profiles tx-sender (merge profile {username: new-username}))
    (print {action: "username-updated", chef: tx-sender})
    (ok true)
  )
)

;; Read-only functions
(define-read-only (get-chef-profile (chef principal))
  (map-get? chef-profiles chef)
)

(define-read-only (get-cooking-technique (technique-id uint))
  (map-get? cooking-techniques technique-id)
)

(define-read-only (get-dish-log (dish-id uint))
  (map-get? dish-logs dish-id)
)

(define-read-only (get-technique-review (technique-id uint) (reviewer principal))
  (map-get? technique-reviews {technique-id: technique-id, reviewer: reviewer})
)

(define-read-only (get-milestone (chef principal) (milestone (string-ascii 12)))
  (map-get? chef-milestones {chef: chef, milestone: milestone})
)