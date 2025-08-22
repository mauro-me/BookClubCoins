
;; title: BookClubCoins
;; version: 1.0.0
;; summary: A token reward distribution smart contract for reading completion and review rewards
;; description: BookClubCoins enables book clubs to reward members with tokens for completing books and writing reviews

;; traits
;; SIP-010 fungible token trait implementation (trait reference removed for simplicity)

;; token definitions
(define-fungible-token bookclub-coin)

;; constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-OWNER-ONLY (err u100))
(define-constant ERR-NOT-TOKEN-OWNER (err u101))
(define-constant ERR-INSUFFICIENT-BALANCE (err u102))
(define-constant ERR-BOOK-NOT-FOUND (err u103))
(define-constant ERR-ALREADY-COMPLETED (err u104))
(define-constant ERR-ALREADY-REVIEWED (err u105))
(define-constant ERR-INVALID-AMOUNT (err u106))
(define-constant ERR-TRANSFER-FAILED (err u107))

;; Token metadata
(define-constant TOKEN-NAME "BookClub Coin")
(define-constant TOKEN-SYMBOL "BCC")
(define-constant TOKEN-DECIMALS u6)
(define-constant TOKEN-URI u"https://bookclubcoins.com/metadata")

;; Reward amounts (in micro-tokens, 6 decimals)
(define-constant BOOK-COMPLETION-REWARD u1000000) ;; 1 BCC
(define-constant BOOK-REVIEW-REWARD u500000) ;; 0.5 BCC
(define-constant BONUS-REVIEW-REWARD u250000) ;; 0.25 BCC for quality reviews

;; data vars
(define-data-var token-supply uint u0)
(define-data-var next-book-id uint u1)

;; data maps
(define-map books 
  { book-id: uint }
  { 
    title: (string-ascii 100),
    author: (string-ascii 50),
    club-owner: principal,
    completion-reward: uint,
    review-reward: uint,
    active: bool
  }
)

(define-map book-completions
  { book-id: uint, reader: principal }
  { completed: bool, completion-date: uint }
)

(define-map book-reviews
  { book-id: uint, reviewer: principal }
  { 
    reviewed: bool, 
    review-date: uint,
    rating: uint, ;; 1-5 stars
    bonus-awarded: bool
  }
)

(define-map club-members
  { club-owner: principal, member: principal }
  { joined: bool, join-date: uint }
)

;; SIP-010 Standard Functions

(define-public (transfer (amount uint) (from principal) (to principal) (memo (optional (buff 34))))
  (begin
    (asserts! (or (is-eq tx-sender from) (is-eq contract-caller from)) ERR-NOT-TOKEN-OWNER)
    (asserts! (> amount u0) ERR-INVALID-AMOUNT)
    (asserts! (>= (ft-get-balance bookclub-coin from) amount) ERR-INSUFFICIENT-BALANCE)
    (ft-transfer? bookclub-coin amount from to)
  )
)

(define-read-only (get-name)
  (ok TOKEN-NAME)
)

(define-read-only (get-symbol)
  (ok TOKEN-SYMBOL)
)

(define-read-only (get-decimals)
  (ok TOKEN-DECIMALS)
)

(define-read-only (get-balance (who principal))
  (ok (ft-get-balance bookclub-coin who))
)

(define-read-only (get-total-supply)
  (ok (ft-get-supply bookclub-coin))
)

(define-read-only (get-token-uri)
  (ok (some TOKEN-URI))
)

;; Administrative Functions

(define-public (mint (amount uint) (to principal))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-OWNER-ONLY)
    (asserts! (> amount u0) ERR-INVALID-AMOUNT)
    (ft-mint? bookclub-coin amount to)
  )
)

;; Book Management Functions

(define-public (add-book (title (string-ascii 100)) (author (string-ascii 50)) 
                        (completion-reward uint) (review-reward uint))
  (let
    (
      (book-id (var-get next-book-id))
    )
    (asserts! (> (len title) u0) ERR-INVALID-AMOUNT)
    (asserts! (> (len author) u0) ERR-INVALID-AMOUNT)
    (asserts! (and (>= completion-reward u0) (<= completion-reward u100000000)) ERR-INVALID-AMOUNT)
    (asserts! (and (>= review-reward u0) (<= review-reward u100000000)) ERR-INVALID-AMOUNT)
    (map-set books
      { book-id: book-id }
      {
        title: title,
        author: author,
        club-owner: tx-sender,
        completion-reward: completion-reward,
        review-reward: review-reward,
        active: true
      }
    )
    (var-set next-book-id (+ book-id u1))
    (ok book-id)
  )
)

(define-public (deactivate-book (book-id uint))
  (let
    (
      (book (unwrap! (map-get? books { book-id: book-id }) ERR-BOOK-NOT-FOUND))
    )
    (asserts! (> book-id u0) ERR-INVALID-AMOUNT)
    (asserts! (is-eq tx-sender (get club-owner book)) ERR-OWNER-ONLY)
    (map-set books
      { book-id: book-id }
      (merge book { active: false })
    )
    (ok true)
  )
)

;; Member Management

(define-public (join-club (club-owner principal))
  (begin
    (map-set club-members
      { club-owner: club-owner, member: tx-sender }
      { joined: true, join-date: block-height }
    )
    (ok true)
  )
)

;; Reward Functions

(define-public (complete-book (book-id uint))
  (let
    (
      (book (unwrap! (map-get? books { book-id: book-id }) ERR-BOOK-NOT-FOUND))
      (existing-completion (map-get? book-completions { book-id: book-id, reader: tx-sender }))
    )
    (asserts! (> book-id u0) ERR-INVALID-AMOUNT)
    (asserts! (get active book) ERR-BOOK-NOT-FOUND)
    (asserts! (is-none existing-completion) ERR-ALREADY-COMPLETED)
    
    ;; Record completion
    (map-set book-completions
      { book-id: book-id, reader: tx-sender }
      { completed: true, completion-date: block-height }
    )
    
    ;; Mint reward tokens
    (try! (ft-mint? bookclub-coin (get completion-reward book) tx-sender))
    
    (ok (get completion-reward book))
  )
)

(define-public (submit-review (book-id uint) (rating uint))
  (let
    (
      (book (unwrap! (map-get? books { book-id: book-id }) ERR-BOOK-NOT-FOUND))
      (completion (unwrap! (map-get? book-completions { book-id: book-id, reader: tx-sender }) ERR-BOOK-NOT-FOUND))
      (existing-review (map-get? book-reviews { book-id: book-id, reviewer: tx-sender }))
    )
    (asserts! (> book-id u0) ERR-INVALID-AMOUNT)
    (asserts! (get active book) ERR-BOOK-NOT-FOUND)
    (asserts! (get completed completion) ERR-BOOK-NOT-FOUND)
    (asserts! (is-none existing-review) ERR-ALREADY-REVIEWED)
    (asserts! (and (>= rating u1) (<= rating u5)) ERR-INVALID-AMOUNT)
    
    ;; Record review
    (map-set book-reviews
      { book-id: book-id, reviewer: tx-sender }
      { 
        reviewed: true, 
        review-date: block-height,
        rating: rating,
        bonus-awarded: false
      }
    )
    
    ;; Mint review reward tokens
    (try! (ft-mint? bookclub-coin (get review-reward book) tx-sender))
    
    (ok (get review-reward book))
  )
)

(define-public (award-bonus-review (book-id uint) (reviewer principal))
  (let
    (
      (book (unwrap! (map-get? books { book-id: book-id }) ERR-BOOK-NOT-FOUND))
      (review (unwrap! (map-get? book-reviews { book-id: book-id, reviewer: reviewer }) ERR-BOOK-NOT-FOUND))
    )
    (asserts! (> book-id u0) ERR-INVALID-AMOUNT)
    (asserts! (is-eq tx-sender (get club-owner book)) ERR-OWNER-ONLY)
    (asserts! (get reviewed review) ERR-BOOK-NOT-FOUND)
    (asserts! (not (get bonus-awarded review)) ERR-ALREADY-REVIEWED)
    
    ;; Update review to mark bonus as awarded
    (map-set book-reviews
      { book-id: book-id, reviewer: reviewer }
      (merge review { bonus-awarded: true })
    )
    
    ;; Mint bonus tokens
    (try! (ft-mint? bookclub-coin BONUS-REVIEW-REWARD reviewer))
    
    (ok BONUS-REVIEW-REWARD)
  )
)

;; Read-only functions

(define-read-only (get-book (book-id uint))
  (map-get? books { book-id: book-id })
)

(define-read-only (get-book-completion (book-id uint) (reader principal))
  (map-get? book-completions { book-id: book-id, reader: reader })
)

(define-read-only (get-book-review (book-id uint) (reviewer principal))
  (map-get? book-reviews { book-id: book-id, reviewer: reviewer })
)

(define-read-only (is-club-member (club-owner principal) (member principal))
  (is-some (map-get? club-members { club-owner: club-owner, member: member }))
)

(define-read-only (get-next-book-id)
  (var-get next-book-id)
)

;; Initialize contract with some initial supply for the owner
(begin
  (try! (ft-mint? bookclub-coin u10000000000 CONTRACT-OWNER)) ;; 10,000 BCC initial supply
  (var-set token-supply u10000000000)
)
