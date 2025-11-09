;; Research Collaboration Network Smart Contract

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-NOT-FOUND (err u101))
(define-constant ERR-ALREADY-EXISTS (err u102))
(define-constant ERR-INVALID-INPUT (err u103))
(define-constant ERR-PROJECT-NOT-ACTIVE (err u104))
(define-constant ERR-ALREADY-MEMBER (err u105))
(define-constant ERR-NOT-MEMBER (err u106))
(define-constant ERR-INVALID-STATUS (err u107))
(define-constant ERR-INSUFFICIENT-REPUTATION (err u108))
(define-constant ERR-REVIEW-EXISTS (err u109))
(define-constant ERR-CANNOT-REVIEW-OWN (err u110))
(define-constant ERR-INVALID-RATING (err u111))
(define-constant ERR-FUNDING-CLOSED (err u112))

;; Data Variables
(define-data-var next-researcher-id uint u1)
(define-data-var next-project-id uint u1)
(define-data-var next-publication-id uint u1)
(define-data-var next-review-id uint u1)
(define-data-var platform-fee-percentage uint u2)
(define-data-var min-reputation-for-review uint u10)

;; Data Maps
(define-map researchers
    principal
    {
        researcher-id: uint,
        name: (string-ascii 100),
        institution: (string-ascii 100),
        field-of-study: (string-ascii 50),
        reputation-score: uint,
        total-publications: uint,
        total-citations: uint,
        joined-at: uint,
        is-verified: bool,
        is-active: bool
    }
)

(define-map researcher-profiles
    uint
    {
        bio: (string-utf8 500),
        orcid-id: (string-ascii 50),
        research-interests: (list 10 (string-ascii 50)),
        contact-email: (string-ascii 100)
    }
)

(define-map research-projects
    uint
    {
        project-id: uint,
        title: (string-utf8 200),
        description: (string-utf8 1000),
        lead-researcher: principal,
        field: (string-ascii 50),
        status: (string-ascii 20),
        funding-goal: uint,
        funding-raised: uint,
        created-at: uint,
        start-date: uint,
        end-date: uint,
        is-open-collaboration: bool,
        min-reputation-required: uint
    }
)

(define-map project-members
    { project-id: uint, member: principal }
    {
        role: (string-ascii 50),
        contribution-percentage: uint,
        joined-at: uint,
        is-active: bool
    }
)

(define-map project-member-list
    uint
    (list 50 principal)
)

(define-map collaboration-invitations
    { project-id: uint, invitee: principal }
    {
        inviter: principal,
        invited-at: uint,
        status: (string-ascii 20),
        message: (string-utf8 500)
    }
)

(define-map publications
    uint
    {
        publication-id: uint,
        project-id: uint,
        title: (string-utf8 200),
        abstract: (string-utf8 2000),
        authors: (list 20 principal),
        published-at: uint,
        doi: (string-ascii 100),
        citation-count: uint,
        is-peer-reviewed: bool,
        ipfs-hash: (string-ascii 100)
    }
)

(define-map peer-reviews
    uint
    {
        review-id: uint,
        publication-id: uint,
        reviewer: principal,
        rating: uint,
        comments: (string-utf8 1000),
        reviewed-at: uint,
        is-verified: bool
    }
)

(define-map publication-reviews
    uint
    (list 20 uint)
)

(define-map project-funders
    { project-id: uint, funder: principal }
    {
        amount: uint,
        funded-at: uint,
        is-refunded: bool
    }
)

(define-map researcher-collaborations
    principal
    (list 50 uint)
)

(define-map project-milestones
    { project-id: uint, milestone-id: uint }
    {
        description: (string-utf8 500),
        completed: bool,
        completed-at: uint,
        verified-by: (optional principal)
    }
)

;; Read-Only Functions
(define-read-only (get-researcher (researcher principal))
    (ok (map-get? researchers researcher))
)

(define-read-only (get-researcher-profile (researcher-id uint))
    (ok (map-get? researcher-profiles researcher-id))
)

(define-read-only (get-project (project-id uint))
    (ok (map-get? research-projects project-id))
)

(define-read-only (get-project-member (project-id uint) (member principal))
    (ok (map-get? project-members { project-id: project-id, member: member }))
)

(define-read-only (get-project-members (project-id uint))
    (ok (map-get? project-member-list project-id))
)

(define-read-only (get-publication (publication-id uint))
    (ok (map-get? publications publication-id))
)

(define-read-only (get-peer-review (review-id uint))
    (ok (map-get? peer-reviews review-id))
)

(define-read-only (get-publication-reviews (publication-id uint))
    (ok (map-get? publication-reviews publication-id))
)

(define-read-only (get-collaboration-invitation (project-id uint) (invitee principal))
    (ok (map-get? collaboration-invitations { project-id: project-id, invitee: invitee }))
)

(define-read-only (get-researcher-collaborations (researcher principal))
    (ok (map-get? researcher-collaborations researcher))
)

(define-read-only (get-project-funder (project-id uint) (funder principal))
    (ok (map-get? project-funders { project-id: project-id, funder: funder }))
)

(define-read-only (get-platform-fee-percentage)
    (ok (var-get platform-fee-percentage))
)

(define-read-only (get-min-reputation-for-review)
    (ok (var-get min-reputation-for-review))
)

(define-read-only (is-project-member (project-id uint) (member principal))
    (ok (is-some (map-get? project-members { project-id: project-id, member: member })))
)

(define-read-only (get-project-milestone (project-id uint) (milestone-id uint))
    (ok (map-get? project-milestones { project-id: project-id, milestone-id: milestone-id }))
)

;; Private Functions
(define-private (is-researcher-registered (researcher principal))
    (is-some (map-get? researchers researcher))
)

(define-private (is-project-lead (project-id uint) (researcher principal))
    (match (map-get? research-projects project-id)
        project (is-eq (get lead-researcher project) researcher)
        false
    )
)

(define-private (calculate-reputation-bonus (contribution-type (string-ascii 20)))
    (if (is-eq contribution-type "publication")
        u50
        (if (is-eq contribution-type "peer-review")
            u10
            (if (is-eq contribution-type "collaboration")
                u5
                u0
            )
        )
    )
)

(define-private (add-to-member-list (project-id uint) (new-member principal))
    (let
        (
            (current-list (default-to (list) (map-get? project-member-list project-id)))
            (new-list (unwrap! (as-max-len? (append current-list new-member) u50) (err u999)))
        )
        (ok (map-set project-member-list project-id new-list))
    )
)

(define-private (add-to-collaboration-list (researcher principal) (project-id uint))
    (let
        (
            (current-list (default-to (list) (map-get? researcher-collaborations researcher)))
            (new-list (unwrap! (as-max-len? (append current-list project-id) u50) (err u999)))
        )
        (ok (map-set researcher-collaborations researcher new-list))
    )
)

(define-private (add-review-to-publication (publication-id uint) (review-id uint))
    (let
        (
            (current-reviews (default-to (list) (map-get? publication-reviews publication-id)))
            (new-reviews (unwrap! (as-max-len? (append current-reviews review-id) u20) (err u999)))
        )
        (ok (map-set publication-reviews publication-id new-reviews))
    )
)

;; Public Functions
(define-public (register-researcher (name (string-ascii 100)) (institution (string-ascii 100)) (field-of-study (string-ascii 50)))
    (let
        (
            (researcher-id (var-get next-researcher-id))
            (current-block stacks-block-height)
        )
        (asserts! (> (len name) u0) ERR-INVALID-INPUT)
        (asserts! (> (len institution) u0) ERR-INVALID-INPUT)
        (asserts! (> (len field-of-study) u0) ERR-INVALID-INPUT)
        (asserts! (not (is-researcher-registered tx-sender)) ERR-ALREADY-EXISTS)
        
        (map-set researchers tx-sender {
            researcher-id: researcher-id,
            name: name,
            institution: institution,
            field-of-study: field-of-study,
            reputation-score: u0,
            total-publications: u0,
            total-citations: u0,
            joined-at: current-block,
            is-verified: false,
            is-active: true
        })
        
        (var-set next-researcher-id (+ researcher-id u1))
        (ok researcher-id)
    )
)

(define-public (update-researcher-profile 
    (bio (string-utf8 500)) 
    (orcid-id (string-ascii 50)) 
    (research-interests (list 10 (string-ascii 50))) 
    (contact-email (string-ascii 100)))
    (let
        (
            (researcher-data (unwrap! (map-get? researchers tx-sender) ERR-NOT-FOUND))
            (researcher-id (get researcher-id researcher-data))
        )
        (asserts! (> (len bio) u0) ERR-INVALID-INPUT)
        (asserts! (> (len research-interests) u0) ERR-INVALID-INPUT)
        (asserts! (<= (len orcid-id) u50) ERR-INVALID-INPUT)
        (asserts! (<= (len contact-email) u100) ERR-INVALID-INPUT)
        
        (map-set researcher-profiles researcher-id {
            bio: bio,
            orcid-id: orcid-id,
            research-interests: research-interests,
            contact-email: contact-email
        })
        
        (ok true)
    )
)

(define-public (create-research-project
    (title (string-utf8 200))
    (description (string-utf8 1000))
    (field (string-ascii 50))
    (funding-goal uint)
    (end-date uint)
    (is-open-collaboration bool)
    (min-reputation-required uint))
    (let
        (
            (project-id (var-get next-project-id))
            (current-block stacks-block-height)
        )
        (asserts! (is-researcher-registered tx-sender) ERR-NOT-AUTHORIZED)
        (asserts! (> (len title) u0) ERR-INVALID-INPUT)
        (asserts! (> (len description) u0) ERR-INVALID-INPUT)
        (asserts! (> (len field) u0) ERR-INVALID-INPUT)
        (asserts! (>= funding-goal u0) ERR-INVALID-INPUT)
        (asserts! (> end-date current-block) ERR-INVALID-INPUT)
        (asserts! (<= min-reputation-required u1000000) ERR-INVALID-INPUT)
        
        (map-set research-projects project-id {
            project-id: project-id,
            title: title,
            description: description,
            lead-researcher: tx-sender,
            field: field,
            status: "active",
            funding-goal: funding-goal,
            funding-raised: u0,
            created-at: current-block,
            start-date: current-block,
            end-date: end-date,
            is-open-collaboration: is-open-collaboration,
            min-reputation-required: min-reputation-required
        })
        
        (map-set project-members { project-id: project-id, member: tx-sender } {
            role: "Lead Researcher",
            contribution-percentage: u0,
            joined-at: current-block,
            is-active: true
        })
        
        (try! (add-to-member-list project-id tx-sender))
        (try! (add-to-collaboration-list tx-sender project-id))
        
        (var-set next-project-id (+ project-id u1))
        (ok project-id)
    )
)

(define-public (invite-collaborator (project-id uint) (invitee principal) (message (string-utf8 500)))
    (let
        (
            (project (unwrap! (map-get? research-projects project-id) ERR-NOT-FOUND))
            (current-block stacks-block-height)
        )
        (asserts! (is-researcher-registered invitee) ERR-NOT-FOUND)
        (asserts! (is-project-lead project-id tx-sender) ERR-NOT-AUTHORIZED)
        (asserts! (is-eq (get status project) "active") ERR-PROJECT-NOT-ACTIVE)
        (asserts! (is-none (map-get? project-members { project-id: project-id, member: invitee })) ERR-ALREADY-MEMBER)
        (asserts! (> (len message) u0) ERR-INVALID-INPUT)
        
        (map-set collaboration-invitations { project-id: project-id, invitee: invitee } {
            inviter: tx-sender,
            invited-at: current-block,
            status: "pending",
            message: message
        })
        
        (ok true)
    )
)

(define-public (accept-collaboration-invitation (project-id uint) (role (string-ascii 50)))
    (let
        (
            (invitation (unwrap! (map-get? collaboration-invitations { project-id: project-id, invitee: tx-sender }) ERR-NOT-FOUND))
            (project (unwrap! (map-get? research-projects project-id) ERR-NOT-FOUND))
            (researcher-data (unwrap! (map-get? researchers tx-sender) ERR-NOT-FOUND))
            (current-block stacks-block-height)
        )
        (asserts! (is-eq (get status invitation) "pending") ERR-INVALID-STATUS)
        (asserts! (is-eq (get status project) "active") ERR-PROJECT-NOT-ACTIVE)
        (asserts! (>= (get reputation-score researcher-data) (get min-reputation-required project)) ERR-INSUFFICIENT-REPUTATION)
        (asserts! (> (len role) u0) ERR-INVALID-INPUT)
        
        (map-set collaboration-invitations { project-id: project-id, invitee: tx-sender } 
            (merge invitation { status: "accepted" }))
        
        (map-set project-members { project-id: project-id, member: tx-sender } {
            role: role,
            contribution-percentage: u0,
            joined-at: current-block,
            is-active: true
        })
        
        (try! (add-to-member-list project-id tx-sender))
        (try! (add-to-collaboration-list tx-sender project-id))
        
        (let
            (
                (updated-researcher (merge researcher-data { 
                    reputation-score: (+ (get reputation-score researcher-data) (calculate-reputation-bonus "collaboration"))
                }))
            )
            (map-set researchers tx-sender updated-researcher)
        )
        
        (ok true)
    )
)

(define-public (decline-collaboration-invitation (project-id uint))
    (let
        (
            (invitation (unwrap! (map-get? collaboration-invitations { project-id: project-id, invitee: tx-sender }) ERR-NOT-FOUND))
            (project (unwrap! (map-get? research-projects project-id) ERR-NOT-FOUND))
            (validated-project-id (get project-id project))
        )
        (asserts! (is-eq (get status invitation) "pending") ERR-INVALID-STATUS)
        (asserts! (is-eq project-id validated-project-id) ERR-INVALID-INPUT)
        
        (map-set collaboration-invitations { project-id: validated-project-id, invitee: tx-sender }
            (merge invitation { status: "declined" }))
        
        (ok true)
    )
)

(define-public (fund-project (project-id uint) (amount uint))
    (let
        (
            (project (unwrap! (map-get? research-projects project-id) ERR-NOT-FOUND))
            (current-block stacks-block-height)
        )
        (asserts! (is-eq (get status project) "active") ERR-PROJECT-NOT-ACTIVE)
        (asserts! (> amount u0) ERR-INVALID-INPUT)
        (asserts! (<= current-block (get end-date project)) ERR-FUNDING-CLOSED)
        
        (try! (stx-transfer? amount tx-sender (as-contract tx-sender)))
        
        (map-set research-projects project-id
            (merge project { funding-raised: (+ (get funding-raised project) amount) }))
        
        (map-set project-funders { project-id: project-id, funder: tx-sender } {
            amount: amount,
            funded-at: current-block,
            is-refunded: false
        })
        
        (ok true)
    )
)

(define-public (publish-research
    (project-id uint)
    (title (string-utf8 200))
    (abstract (string-utf8 2000))
    (authors (list 20 principal))
    (doi (string-ascii 100))
    (ipfs-hash (string-ascii 100)))
    (let
        (
            (publication-id (var-get next-publication-id))
            (project (unwrap! (map-get? research-projects project-id) ERR-NOT-FOUND))
            (member-record (unwrap! (map-get? project-members { project-id: project-id, member: tx-sender }) ERR-NOT-MEMBER))
            (validated-project-id (get project-id project))
            (current-block stacks-block-height)
        )
        (asserts! (get is-active member-record) ERR-NOT-MEMBER)
        (asserts! (> (len title) u0) ERR-INVALID-INPUT)
        (asserts! (> (len abstract) u0) ERR-INVALID-INPUT)
        (asserts! (> (len authors) u0) ERR-INVALID-INPUT)
        (asserts! (<= (len doi) u100) ERR-INVALID-INPUT)
        (asserts! (> (len ipfs-hash) u0) ERR-INVALID-INPUT)
        (asserts! (is-eq project-id validated-project-id) ERR-INVALID-INPUT)
        
        (map-set publications publication-id {
            publication-id: publication-id,
            project-id: validated-project-id,
            title: title,
            abstract: abstract,
            authors: authors,
            published-at: current-block,
            doi: doi,
            citation-count: u0,
            is-peer-reviewed: false,
            ipfs-hash: ipfs-hash
        })
        
        (let
            (
                (researcher-data (unwrap! (map-get? researchers tx-sender) ERR-NOT-FOUND))
                (updated-researcher (merge researcher-data {
                    total-publications: (+ (get total-publications researcher-data) u1),
                    reputation-score: (+ (get reputation-score researcher-data) (calculate-reputation-bonus "publication"))
                }))
            )
            (map-set researchers tx-sender updated-researcher)
        )
        
        (var-set next-publication-id (+ publication-id u1))
        (ok publication-id)
    )
)

(define-public (submit-peer-review
    (publication-id uint)
    (rating uint)
    (comments (string-utf8 1000)))
    (let
        (
            (review-id (var-get next-review-id))
            (publication (unwrap! (map-get? publications publication-id) ERR-NOT-FOUND))
            (reviewer-data (unwrap! (map-get? researchers tx-sender) ERR-NOT-FOUND))
            (current-block stacks-block-height)
        )
        (asserts! (>= (get reputation-score reviewer-data) (var-get min-reputation-for-review)) ERR-INSUFFICIENT-REPUTATION)
        (asserts! (and (>= rating u1) (<= rating u5)) ERR-INVALID-RATING)
        (asserts! (> (len comments) u0) ERR-INVALID-INPUT)
        (asserts! (not (is-some (index-of (get authors publication) tx-sender))) ERR-CANNOT-REVIEW-OWN)
        
        (map-set peer-reviews review-id {
            review-id: review-id,
            publication-id: publication-id,
            reviewer: tx-sender,
            rating: rating,
            comments: comments,
            reviewed-at: current-block,
            is-verified: false
        })
        
        (try! (add-review-to-publication publication-id review-id))
        
        (let
            (
                (updated-reviewer (merge reviewer-data {
                    reputation-score: (+ (get reputation-score reviewer-data) (calculate-reputation-bonus "peer-review"))
                }))
            )
            (map-set researchers tx-sender updated-reviewer)
        )
        
        (var-set next-review-id (+ review-id u1))
        (ok review-id)
    )
)

(define-public (update-project-status (project-id uint) (new-status (string-ascii 20)))
    (let
        (
            (project (unwrap! (map-get? research-projects project-id) ERR-NOT-FOUND))
        )
        (asserts! (is-project-lead project-id tx-sender) ERR-NOT-AUTHORIZED)
        (asserts! (or (is-eq new-status "active") 
                     (or (is-eq new-status "completed") 
                         (or (is-eq new-status "paused") 
                             (is-eq new-status "cancelled")))) ERR-INVALID-STATUS)
        
        (map-set research-projects project-id
            (merge project { status: new-status }))
        
        (ok true)
    )
)

(define-public (update-contribution-percentage (project-id uint) (member principal) (percentage uint))
    (let
        (
            (project (unwrap! (map-get? research-projects project-id) ERR-NOT-FOUND))
            (project-member (unwrap! (map-get? project-members { project-id: project-id, member: member }) ERR-NOT-FOUND))
            (member-data (unwrap! (map-get? researchers member) ERR-NOT-FOUND))
            (member-role (get role project-member))
            (member-joined-at (get joined-at project-member))
        )
        (asserts! (is-project-lead project-id tx-sender) ERR-NOT-AUTHORIZED)
        (asserts! (<= percentage u100) ERR-INVALID-INPUT)
        (asserts! (> (len member-role) u0) ERR-INVALID-INPUT)
        (asserts! (> member-joined-at u0) ERR-INVALID-INPUT)
        (asserts! (get is-active member-data) ERR-NOT-MEMBER)
        
        (ok (map-set project-members { project-id: project-id, member: member }
            (merge project-member { contribution-percentage: percentage })))
    )
)

(define-public (cite-publication (publication-id uint))
    (let
        (
            (publication (unwrap! (map-get? publications publication-id) ERR-NOT-FOUND))
        )
        (asserts! (is-researcher-registered tx-sender) ERR-NOT-AUTHORIZED)
        (asserts! (> publication-id u0) ERR-INVALID-INPUT)
        
        (map-set publications publication-id
            (merge publication { citation-count: (+ (get citation-count publication) u1) }))
        
        (let
            (
                (authors (get authors publication))
            )
            (map update-author-citations authors)
        )
        
        (ok true)
    )
)

(define-private (update-author-citations (author principal))
    (match (map-get? researchers author)
        researcher-data
            (begin
                (map-set researchers author
                    (merge researcher-data { 
                        total-citations: (+ (get total-citations researcher-data) u1),
                        reputation-score: (+ (get reputation-score researcher-data) u1)
                    }))
                true
            )
        false
    )
)

(define-public (add-project-milestone (project-id uint) (milestone-id uint) (description (string-utf8 500)))
    (let
        (
            (project (unwrap! (map-get? research-projects project-id) ERR-NOT-FOUND))
        )
        (asserts! (is-project-lead project-id tx-sender) ERR-NOT-AUTHORIZED)
        (asserts! (> (len description) u0) ERR-INVALID-INPUT)
        (asserts! (> milestone-id u0) ERR-INVALID-INPUT)
        (asserts! (is-none (map-get? project-milestones { project-id: project-id, milestone-id: milestone-id })) ERR-ALREADY-EXISTS)
        
        (map-set project-milestones { project-id: project-id, milestone-id: milestone-id } {
            description: description,
            completed: false,
            completed-at: u0,
            verified-by: none
        })
        
        (ok true)
    )
)

(define-public (complete-milestone (project-id uint) (milestone-id uint))
    (let
        (
            (project (unwrap! (map-get? research-projects project-id) ERR-NOT-FOUND))
            (milestone (unwrap! (map-get? project-milestones { project-id: project-id, milestone-id: milestone-id }) ERR-NOT-FOUND))
            (member-record (unwrap! (map-get? project-members { project-id: project-id, member: tx-sender }) ERR-NOT-MEMBER))
            (validated-project-id (get project-id project))
            (milestone-description (get description milestone))
            (current-block stacks-block-height)
        )
        (asserts! (get is-active member-record) ERR-NOT-MEMBER)
        (asserts! (not (get completed milestone)) ERR-INVALID-STATUS)
        (asserts! (> (len milestone-description) u0) ERR-INVALID-INPUT)
        (asserts! (is-eq project-id validated-project-id) ERR-INVALID-INPUT)
        (asserts! (> milestone-id u0) ERR-INVALID-INPUT)
        
        (ok (map-set project-milestones { project-id: validated-project-id, milestone-id: milestone-id }
            (merge milestone { 
                completed: true, 
                completed-at: current-block,
                verified-by: (some tx-sender)
            })))
    )
)

(define-public (verify-researcher (researcher principal))
    (let
        (
            (researcher-data (unwrap! (map-get? researchers researcher) ERR-NOT-FOUND))
        )
        (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
        (asserts! (not (is-eq researcher tx-sender)) ERR-INVALID-INPUT)
        
        (map-set researchers researcher
            (merge researcher-data { is-verified: true }))
        
        (ok true)
    )
)

(define-public (set-platform-fee (new-fee uint))
    (begin
        (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
        (asserts! (<= new-fee u10) ERR-INVALID-INPUT)
        (var-set platform-fee-percentage new-fee)
        (ok true)
    )
)

(define-public (set-min-reputation-for-review (new-min uint))
    (begin
        (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
        (asserts! (<= new-min u1000) ERR-INVALID-INPUT)
        (var-set min-reputation-for-review new-min)
        (ok true)
    )
)

(define-public (withdraw-project-funds (project-id uint) (amount uint))
    (let
        (
            (project (unwrap! (map-get? research-projects project-id) ERR-NOT-FOUND))
        )
        (asserts! (is-project-lead project-id tx-sender) ERR-NOT-AUTHORIZED)
        (asserts! (>= (get funding-raised project) amount) ERR-INVALID-INPUT)
        (asserts! (> amount u0) ERR-INVALID-INPUT)
        
        (try! (as-contract (stx-transfer? amount tx-sender (get lead-researcher project))))
        
        (map-set research-projects project-id
            (merge project { funding-raised: (- (get funding-raised project) amount) }))
        
        (ok true)
    )
)

(define-public (deactivate-researcher)
    (let
        (
            (researcher-data (unwrap! (map-get? researchers tx-sender) ERR-NOT-FOUND))
        )
        (map-set researchers tx-sender
            (merge researcher-data { is-active: false }))
        
        (ok true)
    )
)

(define-public (reactivate-researcher)
    (let
        (
            (researcher-data (unwrap! (map-get? researchers tx-sender) ERR-NOT-FOUND))
        )
        (asserts! (not (get is-active researcher-data)) ERR-INVALID-STATUS)
        
        (map-set researchers tx-sender
            (merge researcher-data { is-active: true }))
        
        (ok true)
    )
)