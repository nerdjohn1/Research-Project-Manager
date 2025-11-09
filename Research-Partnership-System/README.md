# Research Collaboration Network Smart Contract

A comprehensive Clarity smart contract for managing academic research collaboration, publication, peer review, and funding on the Stacks blockchain.

## Overview

This smart contract provides a decentralized platform for researchers to collaborate on projects, publish research findings, conduct peer reviews, and secure funding. The system includes a reputation mechanism that rewards researchers for their contributions to the academic community.

## Core Features

### Researcher Management
- Researcher registration with institutional affiliation and field of study
- Extended profile creation with bio, ORCID ID, research interests, and contact information
- Reputation scoring system based on publications, citations, and peer reviews
- Verification system for authenticated researchers
- Account activation and deactivation controls

### Research Projects
- Project creation with customizable parameters including funding goals and collaboration settings
- Open or closed collaboration models with minimum reputation requirements
- Project status management (active, completed, paused, cancelled)
- Member management with role assignments and contribution tracking
- Milestone tracking with completion verification

### Collaboration System
- Invitation-based collaboration with custom messages
- Invitation acceptance and decline workflows
- Automatic reputation rewards for successful collaborations
- Member list maintenance for each project
- Collaboration history tracking per researcher

### Funding Mechanism
- STX-based project funding with transparent tracking
- Funding goal setting and progress monitoring
- Funder record keeping with timestamps
- Project lead fund withdrawal capabilities
- Time-bound funding periods aligned with project end dates

### Publication Management
- Research publication recording with metadata
- Multiple author support (up to 20 authors per publication)
- IPFS hash storage for decentralized document hosting
- DOI integration for academic standard compliance
- Citation tracking with automatic author credit

### Peer Review System
- Reputation-gated peer review submission
- Five-point rating scale with detailed comments
- Self-review prevention mechanism
- Review history tracking per publication
- Reviewer reputation rewards

## Contract Structure

### Constants
- `CONTRACT-OWNER`: Contract deployer address
- Error codes ranging from `ERR-NOT-AUTHORIZED` (u100) to `ERR-FUNDING-CLOSED` (u112)

### Data Variables
- `next-researcher-id`: Incrementing counter for researcher IDs
- `next-project-id`: Incrementing counter for project IDs
- `next-publication-id`: Incrementing counter for publication IDs
- `next-review-id`: Incrementing counter for review IDs
- `platform-fee-percentage`: Platform fee (default: 2%)
- `min-reputation-for-review`: Minimum reputation required for peer review (default: 10)

### Data Maps

**Researchers**
- `researchers`: Core researcher data indexed by principal
- `researcher-profiles`: Extended profile information indexed by researcher ID
- `researcher-collaborations`: List of project IDs per researcher

**Projects**
- `research-projects`: Core project data indexed by project ID
- `project-members`: Member details indexed by project ID and member principal
- `project-member-list`: List of member principals per project
- `project-funders`: Funder contributions indexed by project ID and funder principal
- `project-milestones`: Milestone tracking indexed by project ID and milestone ID

**Collaboration**
- `collaboration-invitations`: Invitation details indexed by project ID and invitee principal

**Publications**
- `publications`: Publication data indexed by publication ID
- `peer-reviews`: Review data indexed by review ID
- `publication-reviews`: List of review IDs per publication

## Public Functions

### Researcher Functions

**register-researcher**
```clarity
(register-researcher (name (string-ascii 100)) (institution (string-ascii 100)) (field-of-study (string-ascii 50)))
```
Registers a new researcher on the platform. Returns the assigned researcher ID.

**update-researcher-profile**
```clarity
(update-researcher-profile (bio (string-utf8 500)) (orcid-id (string-ascii 50)) (research-interests (list 10 (string-ascii 50))) (contact-email (string-ascii 100)))
```
Updates the extended profile information for a registered researcher.

**deactivate-researcher**
```clarity
(deactivate-researcher)
```
Deactivates the calling researcher's account.

**reactivate-researcher**
```clarity
(reactivate-researcher)
```
Reactivates a previously deactivated researcher account.

### Project Functions

**create-research-project**
```clarity
(create-research-project (title (string-utf8 200)) (description (string-utf8 1000)) (field (string-ascii 50)) (funding-goal uint) (end-date uint) (is-open-collaboration bool) (min-reputation-required uint))
```
Creates a new research project. Returns the assigned project ID.

**update-project-status**
```clarity
(update-project-status (project-id uint) (new-status (string-ascii 20)))
```
Updates the status of a project. Valid statuses: "active", "completed", "paused", "cancelled".

**add-project-milestone**
```clarity
(add-project-milestone (project-id uint) (milestone-id uint) (description (string-utf8 500)))
```
Adds a new milestone to a project.

**complete-milestone**
```clarity
(complete-milestone (project-id uint) (milestone-id uint))
```
Marks a project milestone as completed with verification.

**update-contribution-percentage**
```clarity
(update-contribution-percentage (project-id uint) (member principal) (percentage uint))
```
Updates a member's contribution percentage to a project.

### Collaboration Functions

**invite-collaborator**
```clarity
(invite-collaborator (project-id uint) (invitee principal) (message (string-utf8 500)))
```
Invites a researcher to collaborate on a project.

**accept-collaboration-invitation**
```clarity
(accept-collaboration-invitation (project-id uint) (role (string-ascii 50)))
```
Accepts a collaboration invitation and joins the project.

**decline-collaboration-invitation**
```clarity
(decline-collaboration-invitation (project-id uint))
```
Declines a collaboration invitation.

### Funding Functions

**fund-project**
```clarity
(fund-project (project-id uint) (amount uint))
```
Contributes STX tokens to a research project.

**withdraw-project-funds**
```clarity
(withdraw-project-funds (project-id uint) (amount uint))
```
Allows project leads to withdraw raised funds.

### Publication Functions

**publish-research**
```clarity
(publish-research (project-id uint) (title (string-utf8 200)) (abstract (string-utf8 2000)) (authors (list 20 principal)) (doi (string-ascii 100)) (ipfs-hash (string-ascii 100)))
```
Publishes research findings associated with a project. Returns the assigned publication ID.

**cite-publication**
```clarity
(cite-publication (publication-id uint))
```
Records a citation of a publication, updating citation counts and author reputations.

### Peer Review Functions

**submit-peer-review**
```clarity
(submit-peer-review (publication-id uint) (rating uint) (comments (string-utf8 1000)))
```
Submits a peer review for a publication. Rating must be between 1 and 5.

### Administrative Functions

**verify-researcher**
```clarity
(verify-researcher (researcher principal))
```
Verifies a researcher account. Contract owner only.

**set-platform-fee**
```clarity
(set-platform-fee (new-fee uint))
```
Sets the platform fee percentage (maximum 10%). Contract owner only.

**set-min-reputation-for-review**
```clarity
(set-min-reputation-for-review (new-min uint))
```
Sets the minimum reputation required for peer review (maximum 1000). Contract owner only.

## Read-Only Functions

- `get-researcher`: Retrieves researcher data by principal
- `get-researcher-profile`: Retrieves extended profile by researcher ID
- `get-project`: Retrieves project data by project ID
- `get-project-member`: Retrieves member data for a specific project and member
- `get-project-members`: Retrieves the list of all members for a project
- `get-publication`: Retrieves publication data by publication ID
- `get-peer-review`: Retrieves peer review data by review ID
- `get-publication-reviews`: Retrieves all review IDs for a publication
- `get-collaboration-invitation`: Retrieves invitation data
- `get-researcher-collaborations`: Retrieves all project IDs for a researcher
- `get-project-funder`: Retrieves funder contribution data
- `get-platform-fee-percentage`: Retrieves current platform fee
- `get-min-reputation-for-review`: Retrieves minimum reputation for peer review
- `is-project-member`: Checks if an address is a project member
- `get-project-milestone`: Retrieves milestone data

## Reputation System

The contract implements a reputation scoring system that rewards researchers for various activities:

- **Publication**: +50 reputation points
- **Peer Review**: +10 reputation points
- **Collaboration**: +5 reputation points
- **Citation**: +1 reputation point per citation

Reputation scores are used to:
- Gate peer review submissions (minimum reputation required)
- Control access to collaborative projects (project-specific minimum requirements)
- Establish credibility within the research community

## Error Codes

- `ERR-NOT-AUTHORIZED` (u100): Caller lacks required permissions
- `ERR-NOT-FOUND` (u101): Requested resource does not exist
- `ERR-ALREADY-EXISTS` (u102): Resource already exists
- `ERR-INVALID-INPUT` (u103): Input validation failed
- `ERR-PROJECT-NOT-ACTIVE` (u104): Project is not in active status
- `ERR-ALREADY-MEMBER` (u105): User is already a project member
- `ERR-NOT-MEMBER` (u106): User is not a project member
- `ERR-INVALID-STATUS` (u107): Invalid status transition or state
- `ERR-INSUFFICIENT-REPUTATION` (u108): Reputation score too low
- `ERR-REVIEW-EXISTS` (u109): Review already submitted
- `ERR-CANNOT-REVIEW-OWN` (u110): Cannot review own publication
- `ERR-INVALID-RATING` (u111): Rating outside valid range (1-5)
- `ERR-FUNDING-CLOSED` (u112): Funding period has ended