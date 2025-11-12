;; Aquatic Treasures - ERC-721 equivalent NFT contract for Stacks blockchain
;; A deep-sea exploration system with treasure diving, marine discovery, and oceanic trading

;; Define the NFT
(define-non-fungible-token marine-treasure uint)

;; Constants
(define-constant ocean-sovereign tx-sender)
(define-constant err-sovereign-only (err u100))
(define-constant err-not-treasure-keeper (err u101))
(define-constant err-treasure-not-found (err u102))
(define-constant err-depths-sealed (err u103))
(define-constant err-fleet-capacity-reached (err u104))
(define-constant err-expedition-limit-exceeded (err u105))
(define-constant err-tides-dormant (err u106))
(define-constant err-invalid-levy-rate (err u107))
(define-constant err-treasure-found (err u108))
(define-constant err-insufficient-pearls (err u109))
(define-constant err-voyage-blocked (err u110))

;; Data variables
(define-data-var last-treasure-id uint u0)
(define-data-var oceanic-base-uri (string-ascii 256) "https://api.deepseaexplorers.org/treasures/")
(define-data-var depths-sealed bool false)
(define-data-var fleet-capacity uint u10000)
(define-data-var tides-active bool true)
(define-data-var levy-rate uint u500) ;; 5% = 500 basis points
(define-data-var treasure-vault principal tx-sender)
(define-data-var pearl-cost uint u0) ;; Price in microSTX

;; Data maps
(define-map treasure-archives uint {
    inscription: (string-ascii 64),
    reef: (string-ascii 256),
    current: (string-ascii 256),
    artifacts: (string-ascii 512)
})

(define-map voyage-permissions {keeper: principal, diver: principal} bool)
(define-map treasure-custodians uint principal)
(define-map keeper-treasure-cache principal uint)
(define-map marine-explorers principal bool)
(define-map treasure-valuation uint uint)
(define-map treasure-barrier uint bool)

;; Private functions
(define-private (is-treasure-keeper (treasure-id uint) (user principal))
    (is-eq user (unwrap! (nft-get-owner? marine-treasure treasure-id) false)))

(define-private (is-authorized-diver (keeper principal) (diver principal))
    (default-to false (map-get? voyage-permissions {keeper: keeper, diver: diver})))

(define-private (is-treasure-custodian (treasure-id uint) (user principal))
    (match (map-get? treasure-custodians treasure-id)
        custodian (is-eq custodian user)
        false))

(define-private (is-marine-explorer (user principal))
    (default-to false (map-get? marine-explorers user)))

(define-private (update-keeper-treasure-cache (keeper principal) (delta int))
    (let ((current-cache (default-to u0 (map-get? keeper-treasure-cache keeper))))
        (if (> delta 0)
            (map-set keeper-treasure-cache keeper (+ current-cache (to-uint delta)))
            (map-set keeper-treasure-cache keeper (if (>= current-cache (to-uint (- delta))) 
                                                (- current-cache (to-uint (- delta))) 
                                                u0)))))

(define-private (calculate-levy-fee (valuation uint))
    (/ (* valuation (var-get levy-rate)) u10000))

(define-private (add-marine-explorer-helper (user principal))
    (map-set marine-explorers user true))

;; Read-only functions
(define-read-only (get-last-treasure-id)
    (ok (var-get last-treasure-id)))

(define-read-only (get-treasure-uri (treasure-id uint))
    (ok (concat (var-get oceanic-base-uri) "treasure")))

(define-read-only (get-treasure-keeper (treasure-id uint))
    (ok (nft-get-owner? marine-treasure treasure-id)))

(define-read-only (get-treasure-archives (treasure-id uint))
    (map-get? treasure-archives treasure-id))

(define-read-only (get-fleet-capacity)
    (ok (var-get fleet-capacity)))

(define-read-only (get-oceanic-base-uri)
    (ok (var-get oceanic-base-uri)))

(define-read-only (get-tides-status)
    (ok (var-get tides-active)))

(define-read-only (get-levy-info)
    (ok {rate: (var-get levy-rate), vault: (var-get treasure-vault)}))

(define-read-only (get-pearl-cost)
    (ok (var-get pearl-cost)))

(define-read-only (treasure-balance-of (keeper principal))
    (ok (default-to u0 (map-get? keeper-treasure-cache keeper))))

(define-read-only (get-treasure-custodian (treasure-id uint))
    (map-get? treasure-custodians treasure-id))

(define-read-only (is-authorized-for-all-treasures (keeper principal) (diver principal))
    (is-authorized-diver keeper diver))

(define-read-only (total-treasures-discovered)
    (ok (var-get last-treasure-id)))

(define-read-only (get-treasure-valuation (treasure-id uint))
    (map-get? treasure-valuation treasure-id))

(define-read-only (is-treasure-barrier-active (treasure-id uint))
    (default-to false (map-get? treasure-barrier treasure-id)))

;; Public functions

;; Discover a new treasure NFT (sovereign only)
(define-public (discover-treasure (recipient principal) (inscription (string-ascii 64)) (reef (string-ascii 256)) (current (string-ascii 256)) (artifacts (string-ascii 512)))
    (let 
        (
            (treasure-id (+ (var-get last-treasure-id) u1))
            (discovery-cost (var-get pearl-cost))
        )
        (asserts! (is-eq tx-sender ocean-sovereign) err-sovereign-only)
        (asserts! (var-get tides-active) err-tides-dormant)
        (asserts! (<= treasure-id (var-get fleet-capacity)) err-fleet-capacity-reached)
        (if (> discovery-cost u0)
            (try! (stx-transfer? discovery-cost tx-sender (var-get treasure-vault)))
            true)
        (try! (nft-mint? marine-treasure treasure-id recipient))
        (map-set treasure-archives treasure-id {
            inscription: inscription,
            reef: reef, 
            current: current,
            artifacts: artifacts
        })
        (update-keeper-treasure-cache recipient 1)
        (var-set last-treasure-id treasure-id)
        (ok treasure-id)))

;; Public treasure discovery (for marine explorers or open waters)
(define-public (public-discover-treasure (inscription (string-ascii 64)) (reef (string-ascii 256)) (current (string-ascii 256)) (artifacts (string-ascii 512)))
    (let 
        (
            (treasure-id (+ (var-get last-treasure-id) u1))
            (discovery-cost (var-get pearl-cost))
        )
        (asserts! (var-get tides-active) err-tides-dormant)
        (asserts! (or (is-marine-explorer tx-sender) (is-eq (var-get pearl-cost) u0)) err-sovereign-only)
        (asserts! (<= treasure-id (var-get fleet-capacity)) err-fleet-capacity-reached)
        (if (> discovery-cost u0)
            (try! (stx-transfer? discovery-cost tx-sender (var-get treasure-vault)))
            true)
        (try! (nft-mint? marine-treasure treasure-id tx-sender))
        (map-set treasure-archives treasure-id {
            inscription: inscription,
            reef: reef, 
            current: current,
            artifacts: artifacts
        })
        (update-keeper-treasure-cache tx-sender 1)
        (var-set last-treasure-id treasure-id)
        (ok treasure-id)))

;; Navigate treasure NFT (enhanced with barrier check)
(define-public (navigate-treasure (treasure-id uint) (sender principal) (recipient principal))
    (begin
        (asserts! (var-get tides-active) err-tides-dormant)
        (asserts! (not (is-treasure-barrier-active treasure-id)) err-voyage-blocked)
        (asserts! (or (is-treasure-keeper treasure-id tx-sender) 
                     (is-authorized-diver sender tx-sender)
                     (is-treasure-custodian treasure-id tx-sender))
                 err-not-treasure-keeper)
        (update-keeper-treasure-cache sender -1)
        (update-keeper-treasure-cache recipient 1)
        (map-delete treasure-custodians treasure-id)
        (nft-transfer? marine-treasure treasure-id sender recipient)))

;; Safe navigate with voyage log
(define-public (safe-navigate-treasure (treasure-id uint) (sender principal) (recipient principal) (voyage-log (buff 34)))
    (begin
        (try! (navigate-treasure treasure-id sender recipient))
        (print voyage-log)
        (ok true)))

;; Authorize specific treasure
(define-public (authorize-treasure-diver (treasure-id uint) (delegate principal))
    (let ((keeper (unwrap! (nft-get-owner? marine-treasure treasure-id) err-treasure-not-found)))
        (asserts! (is-eq tx-sender keeper) err-not-treasure-keeper)
        (ok (map-set treasure-custodians treasure-id delegate))))

;; Set permission for diver
(define-public (set-diver-permission (diver principal) (permitted bool))
    (ok (map-set voyage-permissions {keeper: tx-sender, diver: diver} permitted)))

;; Submerge treasure
(define-public (submerge-treasure (treasure-id uint))
    (let ((keeper (unwrap! (nft-get-owner? marine-treasure treasure-id) err-treasure-not-found)))
        (asserts! (is-eq tx-sender keeper) err-not-treasure-keeper)
        (asserts! (not (is-treasure-barrier-active treasure-id)) err-voyage-blocked)
        (update-keeper-treasure-cache keeper -1)
        (map-delete treasure-archives treasure-id)
        (map-delete treasure-custodians treasure-id)
        (map-delete treasure-valuation treasure-id)
        (map-delete treasure-barrier treasure-id)
        (nft-burn? marine-treasure treasure-id keeper)))

;; Oceanic marketplace functions
(define-public (list-treasure-for-trade (treasure-id uint) (price uint))
    (let ((keeper (unwrap! (nft-get-owner? marine-treasure treasure-id) err-treasure-not-found)))
        (asserts! (is-eq tx-sender keeper) err-not-treasure-keeper)
        (asserts! (> price u0) err-invalid-levy-rate)
        (ok (map-set treasure-valuation treasure-id price))))

(define-public (delist-treasure-from-trade (treasure-id uint))
    (let ((keeper (unwrap! (nft-get-owner? marine-treasure treasure-id) err-treasure-not-found)))
        (asserts! (is-eq tx-sender keeper) err-not-treasure-keeper)
        (ok (map-delete treasure-valuation treasure-id))))

(define-public (acquire-treasure (treasure-id uint))
    (let 
        (
            (keeper (unwrap! (nft-get-owner? marine-treasure treasure-id) err-treasure-not-found))
            (trade-price (unwrap! (map-get? treasure-valuation treasure-id) err-treasure-not-found))
            (levy-fee (calculate-levy-fee trade-price))
            (keeper-payment (- trade-price levy-fee))
        )
        (asserts! (not (is-eq tx-sender keeper)) err-not-treasure-keeper)
        (try! (stx-transfer? levy-fee tx-sender (var-get treasure-vault)))
        (try! (stx-transfer? keeper-payment tx-sender keeper))
        (try! (navigate-treasure treasure-id keeper tx-sender))
        (map-delete treasure-valuation treasure-id)
        (ok true)))

;; Admin administration functions

;; Activate/deactivate tides
(define-public (calm-tides)
    (begin
        (asserts! (is-eq tx-sender ocean-sovereign) err-sovereign-only)
        (ok (var-set tides-active false))))

(define-public (stir-tides)
    (begin
        (asserts! (is-eq tx-sender ocean-sovereign) err-sovereign-only)
        (ok (var-set tides-active true))))

;; Set pearl cost
(define-public (set-pearl-cost (new-cost uint))
    (begin
        (asserts! (is-eq tx-sender ocean-sovereign) err-sovereign-only)
        (ok (var-set pearl-cost new-cost))))

;; Marine explorer management
(define-public (add-marine-explorer (user principal))
    (begin
        (asserts! (is-eq tx-sender ocean-sovereign) err-sovereign-only)
        (ok (map-set marine-explorers user true))))

(define-public (remove-marine-explorer (user principal))
    (begin
        (asserts! (is-eq tx-sender ocean-sovereign) err-sovereign-only)
        (ok (map-delete marine-explorers user))))

(define-public (batch-add-marine-explorers (users (list 50 principal)))
    (begin
        (asserts! (is-eq tx-sender ocean-sovereign) err-sovereign-only)
        (ok (map add-marine-explorer-helper users))))

;; Activate/deactivate barrier
(define-public (activate-barrier (treasure-id uint))
    (let ((keeper (unwrap! (nft-get-owner? marine-treasure treasure-id) err-treasure-not-found)))
        (asserts! (is-eq tx-sender keeper) err-not-treasure-keeper)
        (ok (map-set treasure-barrier treasure-id true))))

(define-public (deactivate-barrier (treasure-id uint))
    (let ((keeper (unwrap! (nft-get-owner? marine-treasure treasure-id) err-treasure-not-found)))
        (asserts! (is-eq tx-sender keeper) err-not-treasure-keeper)
        (ok (map-delete treasure-barrier treasure-id))))

;; Levy rate management
(define-public (set-levy-rate (new-rate uint))
    (begin
        (asserts! (is-eq tx-sender ocean-sovereign) err-sovereign-only)
        (asserts! (<= new-rate u2000) err-invalid-levy-rate) ;; Max 20%
        (ok (var-set levy-rate new-rate))))

(define-public (set-treasure-vault (new-vault principal))
    (begin
        (asserts! (is-eq tx-sender ocean-sovereign) err-sovereign-only)
        (ok (var-set treasure-vault new-vault))))

;; Emergency vault extraction
(define-public (emergency-vault-withdrawal)
    (begin
        (asserts! (is-eq tx-sender ocean-sovereign) err-sovereign-only)
        (let ((vault-balance (stx-get-balance (as-contract tx-sender))))
            (if (> vault-balance u0)
                (match (stx-transfer? vault-balance (as-contract tx-sender) ocean-sovereign)
                    success (ok vault-balance)
                    error (err error))
                (ok u0)))))

;; Set oceanic base URI (only sovereign, only if depths not sealed)
(define-public (set-oceanic-base-uri (new-oceanic-uri (string-ascii 256)))
    (begin
        (asserts! (is-eq tx-sender ocean-sovereign) err-sovereign-only)
        (asserts! (not (var-get depths-sealed)) err-depths-sealed)
        (ok (var-set oceanic-base-uri new-oceanic-uri))))

;; Seal depths metadata (irreversible)
(define-public (seal-depths)
    (begin
        (asserts! (is-eq tx-sender ocean-sovereign) err-sovereign-only)
        (ok (var-set depths-sealed true))))

;; Update fleet capacity (only sovereign)
(define-public (set-fleet-capacity (new-capacity uint))
    (begin
        (asserts! (is-eq tx-sender ocean-sovereign) err-sovereign-only)
        (ok (var-set fleet-capacity new-capacity))))

;; Simplified expedition - discover multiple treasures to the same keeper
(define-public (discover-expedition (recipient principal) (count uint) (base-inscription (string-ascii 50)) (reef (string-ascii 256)) (current (string-ascii 256)))
    (begin
        (asserts! (is-eq tx-sender ocean-sovereign) err-sovereign-only)
        (asserts! (<= count u10) err-expedition-limit-exceeded)
        (asserts! (<= (+ (var-get last-treasure-id) count) (var-get fleet-capacity)) err-fleet-capacity-reached)
        (fold expedition-discover-fold (list u1 u2 u3 u4 u5 u6 u7 u8 u9 u10) {
            recipient: recipient,
            base-inscription: base-inscription,
            reef: reef,
            current: current,
            count: count,
            current-count: u0,
            success: true
        })
        (ok count)))

(define-private (expedition-discover-fold (n uint) (data {recipient: principal, base-inscription: (string-ascii 50), reef: (string-ascii 256), current: (string-ascii 256), count: uint, current-count: uint, success: bool}))
    (if (and (get success data) (<= (+ (get current-count data) u1) (get count data)))
        (let ((treasure-inscription (default-to "Treasure" (as-max-len? (concat (get base-inscription data) " ") u64))))
            (match (discover-treasure (get recipient data) treasure-inscription (get reef data) (get current data) "")
                success (merge data {current-count: (+ (get current-count data) u1)})
                error (merge data {success: false})))
        data))

;; Initialize contract
(begin
    (print "Aquatic Treasures NFT contract submerged successfully into the depths")
    (print {ocean-sovereign: ocean-sovereign, fleet-capacity: (var-get fleet-capacity)}))