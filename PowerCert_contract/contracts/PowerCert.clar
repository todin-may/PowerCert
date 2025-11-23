;; title: PowerCert
;; version: 1.0.0
;; summary: Renewable Energy Certificate (REC) minting and tracking system
;; description: Mints tokenized renewable energy certificates ensuring immutable
;;              and transparent tracking of energy origin on-chain

;; traits
;;

;; token definitions
(define-non-fungible-token renewable-energy-certificate uint)

;; constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-token-owner (err u101))
(define-constant err-certificate-not-found (err u102))
(define-constant err-certificate-already-retired (err u103))
(define-constant err-invalid-energy-amount (err u104))
(define-constant err-invalid-producer (err u105))
(define-constant err-unauthorized-minter (err u106))

;; data vars
(define-data-var certificate-counter uint u0)
(define-data-var total-energy-certified uint u0)

;; data maps
;; Certificate metadata storage
(define-map certificate-data uint {
    producer: principal,
    energy-amount-mwh: uint,
    energy-source: (string-ascii 50),
    generation-date: uint,
    location: (string-ascii 100),
    retired: bool,
    retired-by: (optional principal),
    retirement-date: (optional uint)
})

;; Track certificates by producer
(define-map producer-certificates principal (list 100 uint))

;; Authorized minters (energy producers/verifiers)
(define-map authorized-minters principal bool)

;; public functions

;; Add an authorized minter (contract owner only)
(define-public (add-minter (minter principal))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (ok (map-set authorized-minters minter true))
    )
)

;; Remove an authorized minter (contract owner only)
(define-public (remove-minter (minter principal))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (ok (map-set authorized-minters minter false))
    )
)

;; Mint a new renewable energy certificate
(define-public (mint-certificate
    (producer principal)
    (energy-amount-mwh uint)
    (energy-source (string-ascii 50))
    (generation-date uint)
    (location (string-ascii 100)))
    (let
        (
            (certificate-id (+ (var-get certificate-counter) u1))
            (is-authorized (or
                (is-eq tx-sender contract-owner)
                (default-to false (map-get? authorized-minters tx-sender))
            ))
        )
        ;; Validate inputs
        (asserts! is-authorized err-unauthorized-minter)
        (asserts! (> energy-amount-mwh u0) err-invalid-energy-amount)

        ;; Mint the NFT to the producer
        (try! (nft-mint? renewable-energy-certificate certificate-id producer))

        ;; Store certificate metadata
        (map-set certificate-data certificate-id {
            producer: producer,
            energy-amount-mwh: energy-amount-mwh,
            energy-source: energy-source,
            generation-date: generation-date,
            location: location,
            retired: false,
            retired-by: none,
            retirement-date: none
        })

        ;; Update producer's certificate list
        (map-set producer-certificates producer
            (unwrap-panic (as-max-len?
                (append
                    (default-to (list) (map-get? producer-certificates producer))
                    certificate-id
                )
                u100
            ))
        )

        ;; Update counters
        (var-set certificate-counter certificate-id)
        (var-set total-energy-certified (+ (var-get total-energy-certified) energy-amount-mwh))

        (ok certificate-id)
    )
)

;; Transfer a certificate to another principal
(define-public (transfer-certificate (certificate-id uint) (recipient principal))
    (let
        (
            (current-owner (unwrap! (nft-get-owner? renewable-energy-certificate certificate-id) err-certificate-not-found))
            (cert-data (unwrap! (map-get? certificate-data certificate-id) err-certificate-not-found))
        )
        ;; Verify ownership
        (asserts! (is-eq tx-sender current-owner) err-not-token-owner)
        ;; Verify not retired
        (asserts! (not (get retired cert-data)) err-certificate-already-retired)

        ;; Transfer the NFT
        (try! (nft-transfer? renewable-energy-certificate certificate-id tx-sender recipient))

        (ok true)
    )
)

;; Retire a certificate (claim the environmental benefit)
(define-public (retire-certificate (certificate-id uint))
    (let
        (
            (current-owner (unwrap! (nft-get-owner? renewable-energy-certificate certificate-id) err-certificate-not-found))
            (cert-data (unwrap! (map-get? certificate-data certificate-id) err-certificate-not-found))
        )
        ;; Verify ownership
        (asserts! (is-eq tx-sender current-owner) err-not-token-owner)
        ;; Verify not already retired
        (asserts! (not (get retired cert-data)) err-certificate-already-retired)

        ;; Update certificate data to mark as retired
        (map-set certificate-data certificate-id
            (merge cert-data {
                retired: true,
                retired-by: (some tx-sender),
                retirement-date: (some stacks-block-height)
            })
        )

        (ok true)
    )
)

;; read only functions

;; Get certificate details
(define-read-only (get-certificate (certificate-id uint))
    (map-get? certificate-data certificate-id)
)

;; Get certificate owner
(define-read-only (get-certificate-owner (certificate-id uint))
    (nft-get-owner? renewable-energy-certificate certificate-id)
)

;; Get total certificates minted
(define-read-only (get-total-certificates)
    (var-get certificate-counter)
)

;; Get total energy certified (in MWh)
(define-read-only (get-total-energy-certified)
    (var-get total-energy-certified)
)

;; Get certificates by producer
(define-read-only (get-producer-certificates (producer principal))
    (default-to (list) (map-get? producer-certificates producer))
)

;; Check if certificate is retired
(define-read-only (is-certificate-retired (certificate-id uint))
    (match (map-get? certificate-data certificate-id)
        cert-data (ok (get retired cert-data))
        err-certificate-not-found
    )
)

;; Check if address is authorized minter
(define-read-only (is-authorized-minter (address principal))
    (or
        (is-eq address contract-owner)
        (default-to false (map-get? authorized-minters address))
    )
)

;; Get contract owner
(define-read-only (get-contract-owner)
    contract-owner
)

;; private functions
;;
