# Affordable Housing Lottery

A transparent lottery system for allocating subsidized housing units with eligibility verification and fair selection algorithms.

## Overview

This smart contract platform provides a transparent and fair system for allocating affordable housing units to eligible applicants. It ensures impartial selection through blockchain-based randomness while maintaining rigorous eligibility verification.

## Features

### Applicant Eligibility Verification
- Income verification and threshold checks
- Household size validation
- Residency requirements confirmation
- Previous assistance history tracking
- Multi-criteria eligibility scoring

### Fair Lottery Mechanism
- Blockchain-based random selection
- Transparent lottery draws
- Priority tier management
- Automated winner selection
- Verifiable fairness guarantees

### Unit Availability Tracking
- Real-time inventory management
- Unit specifications and details
- Allocation status monitoring
- Location-based categorization
- Occupancy timeline tracking

### Waitlist Management
- Priority queue implementation
- Automatic position updates
- Time-based prioritization
- Waitlist expiration handling
- Transfer and withdrawal options

### Transparent Selection Process
- Public lottery results
- Audit trail of all selections
- Appeal and verification mechanisms
- Historical allocation records
- Compliance reporting

## Smart Contract: housing-allocation-manager

The core contract handles:
- Applicant registration and verification
- Eligibility assessment and scoring
- Lottery draw execution
- Unit allocation and tracking
- Waitlist queue management

## Benefits

- **Fairness**: Blockchain randomness ensures impartial selection
- **Transparency**: All allocations publicly verifiable
- **Efficiency**: Automated processing reduces delays
- **Accountability**: Immutable record of all decisions
- **Accessibility**: Equal opportunity for all eligible applicants

## Use Cases

- Municipal affordable housing programs
- Housing authority lotteries
- Subsidized housing cooperatives
- Low-income housing tax credit (LIHTC) properties
- Emergency housing allocation

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Stacks wallet for testing
- Basic understanding of Clarity smart contracts

### Installation

```bash
# Clone the repository
git clone https://github.com/adetutuadediji8/Affordable-housing-lottery.git

# Navigate to project directory
cd Affordable-housing-lottery

# Run contract checks
clarinet check

# Run tests
clarinet test
```

## Contract Architecture

The system uses a single contract managing:
- Applicant data and eligibility status
- Housing unit inventory
- Lottery draw mechanics
- Waitlist priority queues
- Allocation history

## Development

### Testing
```bash
clarinet test
```

### Deployment
```bash
clarinet deploy
```

## Security Considerations

- Owner-only functions for administrative operations
- Eligibility verification before lottery entry
- Secure randomness for fair selection
- Access controls on sensitive data
- Anti-gaming mechanisms

## Compliance

- Fair Housing Act compliance
- Equal opportunity requirements
- Privacy protection for applicant data
- Audit trail for regulatory review
- ADA accessibility standards

## Roadmap

- [ ] Integration with income verification APIs
- [ ] Multi-language support for applications
- [ ] Mobile application interface
- [ ] Advanced analytics dashboard
- [ ] Automated compliance reporting

## Contributing

Contributions are welcome! Please follow standard git workflow:
1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Submit a pull request

## License

MIT License - see LICENSE file for details

## Support

For issues, questions, or contributions, please open an issue on GitHub.

## Acknowledgments

Built to promote fair and transparent allocation of affordable housing resources.
