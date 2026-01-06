
A blockchain-based platform for issuing, verifying, and managing academic awards and honours as non-fungible tokens on the Bitcoin network via Stacks. This system provides immutable proof-of-merit credentials that institutions can mint and award to deserving recipients.

## Overview

This smart contract enables educational institutions to create verifiable digital certificates representing academic achievements, honours, and awards. Each credential is stored permanently on the blockchain, ensuring authenticity and preventing fraud or credential misrepresentation.

## Core Features

### Institutional Management
- Register authorized academic institutions with verified metadata
- Control which institutions can issue credentials
- Update institution information and status
- Revoke institutional privileges when necessary

### Credential Minting
- Issue unique NFT tokens representing academic achievements
- Attach comprehensive metadata (degree type, field, honours level, date)
- Support multiple award categories (distinction, honors, merit, excellence)
- Sequential token ID assignment for tracking

### Ownership & Transfers
- Transfer credentials between addresses
- Track ownership history
- Support credential delegation or third-party verification
- Maintain provenance trail

### Verification System
- Query credential authenticity
- Verify issuing institution
- Check credential status (active or revoked)
- Access complete credential metadata
- Public verification endpoint for employers and validators

### Revocation Mechanism
- Allow institutions to revoke compromised or fraudulent credentials
- Maintain revocation records on-chain
- Prevent transfer of revoked credentials
- Support appeal and reinstatement processes

## Technical Specifications

### Data Structures
- **Institutions**: Mapping of principal addresses to institution metadata
- **Credentials**: NFT mapping with detailed award information
- **Ownership**: Token ID to owner principal mapping
- **Revocation Status**: Boolean flags for invalidated credentials
- **Metadata**: URI references and structured award data

### Access Control
- Contract owner for administrative functions
- Institution-level permissions for minting
- Recipient ownership rights
- Public read access for verification

## Use Cases

1. **University Degrees**: Issue verified bachelor's, master's, or doctoral credentials
2. **Academic Honours**: Recognition for scholarly achievements and distinctions
3. **Research Awards**: Document research grants, fellowships, and prizes
4. **Professional Certifications**: Academic certifications and licenses
5. **Scholarship Recognition**: Permanent record of scholarship recipients

## Security Considerations

- Only registered institutions can mint credentials
- Recipients have full control over their credentials
- Revocation authority limited to issuing institution
- Immutable blockchain storage prevents tampering
- Public verification prevents fraudulent claims

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Stacks wallet for testing
- Basic understanding of Clarity smart contracts

### Installation
```bash
clarinet check
clarinet test
clarinet console
```

### Configuration
Edit `Clarinet.toml` to configure contract parameters and deployment settings.

## License

This project is open source and available for educational and institutional use.
