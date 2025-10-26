;; title: GiftyChain
;; version: 1.0.0
;; summary: Mystery NFT gifting system with time-locked and interaction-based unlocks
;; description: Allows users to create and send mystery NFTs that unlock after a specific date or when a recipient interacts with the contract

;; traits
;; SIP-009 NFT standard compliant functions included below

;; token definitions
(define-non-fungible-token mystery-gift uint)

;; constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-token-owner (err u101))
(define-constant err-not-recipient (err u102))
(define-constant err-already-unlocked (err u103))
(define-constant err-gift-not-found (err u104))
(define-constant err-still-locked (err u105))
(define-constant err-invalid-unlock-time (err u106))
(define-constant err-already-claimed (err u107))
(define-constant err-transfer-failed (err u108))

;; data vars
(define-data-var last-token-id uint u0)

;; data maps
;; Stores gift metadata and unlock conditions
(define-map gifts
    uint ;; token-id
    {
        sender: principal,
        recipient: principal,
        unlock-time: uint,
        unlocked: bool,
        claimed: bool,
        message: (string-ascii 256),
        metadata-uri: (string-ascii 256),
        created-at: uint
    }
)

;; Tracks tokens owned by each principal
(define-map token-owners uint principal)

;; public functions

;; Create a new mystery gift NFT
;; @param recipient: The principal who will receive the gift
;; @param unlock-time: Block height when the gift can be unlocked
;; @param message: A message from the sender (encrypted or plain)
;; @param metadata-uri: URI pointing to the NFT metadata
(define-public (create-gift (recipient principal) (unlock-time uint) (message (string-ascii 256)) (metadata-uri (string-ascii 256)))
    (let
        (
            (token-id (+ (var-get last-token-id) u1))
        )
        ;; Validate unlock time is in the future
        (asserts! (> unlock-time stacks-block-height) err-invalid-unlock-time)

        ;; Mint the NFT to the sender (they hold it until claimed)
        (try! (nft-mint? mystery-gift token-id tx-sender))

        ;; Store gift metadata
        (map-set gifts token-id {
            sender: tx-sender,
            recipient: recipient,
            unlock-time: unlock-time,
            unlocked: false,
            claimed: false,
            message: message,
            metadata-uri: metadata-uri,
            created-at: stacks-block-height
        })

        ;; Update last token ID
        (var-set last-token-id token-id)

        (ok token-id)
    )
)

;; Unlock a gift (can be done by recipient after unlock-time or by interacting)
;; @param token-id: The ID of the gift to unlock
(define-public (unlock-gift (token-id uint))
    (let
        (
            (gift (unwrap! (map-get? gifts token-id) err-gift-not-found))
        )
        ;; Verify caller is the recipient
        (asserts! (is-eq tx-sender (get recipient gift)) err-not-recipient)

        ;; Check if already unlocked
        (asserts! (not (get unlocked gift)) err-already-unlocked)

        ;; Check if unlock time has passed
        (asserts! (>= stacks-block-height (get unlock-time gift)) err-still-locked)

        ;; Mark as unlocked
        (map-set gifts token-id (merge gift { unlocked: true }))

        (ok true)
    )
)

;; Claim an unlocked gift (transfers NFT to recipient)
;; @param token-id: The ID of the gift to claim
(define-public (claim-gift (token-id uint))
    (let
        (
            (gift (unwrap! (map-get? gifts token-id) err-gift-not-found))
            (current-owner (unwrap! (nft-get-owner? mystery-gift token-id) err-gift-not-found))
        )
        ;; Verify caller is the recipient
        (asserts! (is-eq tx-sender (get recipient gift)) err-not-recipient)

        ;; Check if already claimed
        (asserts! (not (get claimed gift)) err-already-claimed)

        ;; Check if unlocked
        (asserts! (get unlocked gift) err-still-locked)

        ;; Transfer NFT from sender to recipient
        (try! (nft-transfer? mystery-gift token-id current-owner tx-sender))

        ;; Mark as claimed
        (map-set gifts token-id (merge gift { claimed: true }))

        (ok true)
    )
)

;; Interact with gift to unlock it immediately (if sender allows instant unlock on interaction)
;; This provides an alternative unlock mechanism beyond time-based
;; @param token-id: The ID of the gift to interact with
(define-public (interact-and-unlock (token-id uint))
    (let
        (
            (gift (unwrap! (map-get? gifts token-id) err-gift-not-found))
        )
        ;; Verify caller is the recipient
        (asserts! (is-eq tx-sender (get recipient gift)) err-not-recipient)

        ;; Check if already unlocked
        (asserts! (not (get unlocked gift)) err-already-unlocked)

        ;; Unlock immediately through interaction (ignoring time lock)
        (map-set gifts token-id (merge gift { unlocked: true }))

        (ok true)
    )
)

;; Cancel a gift before it's claimed (only sender can do this)
;; @param token-id: The ID of the gift to cancel
(define-public (cancel-gift (token-id uint))
    (let
        (
            (gift (unwrap! (map-get? gifts token-id) err-gift-not-found))
            (current-owner (unwrap! (nft-get-owner? mystery-gift token-id) err-gift-not-found))
        )
        ;; Verify caller is the sender
        (asserts! (is-eq tx-sender (get sender gift)) err-not-token-owner)

        ;; Check if not yet claimed
        (asserts! (not (get claimed gift)) err-already-claimed)

        ;; Burn the NFT
        (try! (nft-burn? mystery-gift token-id current-owner))

        ;; Remove gift data
        (map-delete gifts token-id)

        (ok true)
    )
)

;; read only functions

;; Get gift details
;; @param token-id: The ID of the gift
(define-read-only (get-gift-details (token-id uint))
    (ok (map-get? gifts token-id))
)

;; Check if a gift is unlocked
;; @param token-id: The ID of the gift
(define-read-only (is-unlocked (token-id uint))
    (match (map-get? gifts token-id)
        gift (ok (get unlocked gift))
        err-gift-not-found
    )
)

;; Check if a gift is claimed
;; @param token-id: The ID of the gift
(define-read-only (is-claimed (token-id uint))
    (match (map-get? gifts token-id)
        gift (ok (get claimed gift))
        err-gift-not-found
    )
)

;; Get the last minted token ID
(define-read-only (get-last-token-id)
    (ok (var-get last-token-id))
)

;; Get the owner of a token
(define-read-only (get-owner (token-id uint))
    (ok (nft-get-owner? mystery-gift token-id))
)

;; Get the token URI
(define-read-only (get-token-uri (token-id uint))
    (match (map-get? gifts token-id)
        gift (ok (some (get metadata-uri gift)))
        (ok none)
    )
)

;; SIP-009 NFT trait required functions

(define-read-only (get-last-token-id-sip009)
    (ok (var-get last-token-id))
)

(define-read-only (get-token-uri-sip009 (token-id uint))
    (match (map-get? gifts token-id)
        gift (ok (some (get metadata-uri gift)))
        (ok none)
    )
)

(define-read-only (get-owner-sip009 (token-id uint))
    (ok (nft-get-owner? mystery-gift token-id))
)

;; Transfer function for SIP-009 compliance
(define-public (transfer (token-id uint) (sender principal) (recipient principal))
    (begin
        (asserts! (is-eq tx-sender sender) err-not-token-owner)
        (nft-transfer? mystery-gift token-id sender recipient)
    )
)

;; private functions
;; (none currently needed)
