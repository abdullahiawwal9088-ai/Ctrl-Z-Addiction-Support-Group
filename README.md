# Ctrl-Z-Addiction-Support-Group

A blockchain-based support system to help users accept that some mistakes in the real world can't be undone with a simple keyboard shortcut.

## Overview

The Ctrl-Z-Addiction-Support-Group is a humorous yet practical smart contract system designed to help developers and computer users come to terms with the reality that real-life actions don't have an "undo" button. This project leverages blockchain technology to provide affirmations, track acceptance progress, and verify the permanence of real-world decisions.

## Description

Helps you accept that some mistakes can't be undone IRL.

## Core Concepts

### The Problem
In the digital world, we've become accustomed to:
- Pressing Ctrl+Z to undo typing mistakes
- Reverting git commits
- Restoring deleted files from the recycle bin
- Rolling back database transactions

However, in real life:
- Sent emails can't be unsent
- Spoken words can't be unspoken
- Cut hair doesn't magically reattach
- Broken glass doesn't reassemble itself

### The Solution
This smart contract system provides a decentralized support mechanism to help users:
1. **Verify Undo Availability** - Check whether an action in the real world can be undone
2. **Accept and Move Forward** - Receive affirmations and track progress in accepting permanent consequences

## Smart Contracts

### 1. real-world-undo-availability-checker
This contract confirms that certain actions are permanent and irreversible. It maintains a registry of common real-world actions and their undo status.

**Key Features:**
- Action permanence verification
- Consequence assessment
- Undo impossibility confirmation
- Historical tracking of checked actions

### 2. acceptance-and-moving-on-coach
This contract provides affirmations and coaching for users learning to live with permanent consequences.

**Key Features:**
- Personalized affirmations
- Progress tracking
- Milestone achievements
- Community support metrics

## Technical Stack

- **Language:** Clarity
- **Platform:** Stacks Blockchain
- **Development Tool:** Clarinet
- **Testing Framework:** Clarinet Test Suite

## Project Structure

```
Ctrl-Z-Addiction-Support-Group/
├── contracts/
│   ├── real-world-undo-availability-checker.clar
│   └── acceptance-and-moving-on-coach.clar
├── tests/
│   ├── real-world-undo-availability-checker_test.ts
│   └── acceptance-and-moving-on-coach_test.ts
├── settings/
│   ├── Devnet.toml
│   ├── Testnet.toml
│   └── Mainnet.toml
├── Clarinet.toml
├── package.json
├── tsconfig.json
├── vitest.config.js
└── README.md
```

## Getting Started

### Prerequisites
- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Node.js and npm (for testing)
- Git

### Installation

1. Clone the repository:
```bash
git clone https://github.com/abdullahiawwal9088-ai/Ctrl-Z-Addiction-Support-Group.git
cd Ctrl-Z-Addiction-Support-Group
```

2. Install dependencies:
```bash
npm install
```

### Development

Check contract syntax:
```bash
clarinet check
```

Run tests:
```bash
clarinet test
```

Open Clarinet console:
```bash
clarinet console
```

## Usage Examples

### Checking if an action can be undone:
```clarity
(contract-call? .real-world-undo-availability-checker check-undo-availability "sending email")
;; Returns: { can-undo: false, consequence-level: high, advice: "Think before you send!" }
```

### Getting an affirmation:
```clarity
(contract-call? .acceptance-and-moving-on-coach get-affirmation tx-sender)
;; Returns: "It's okay to make mistakes. They help you grow."
```

## Design Principles

1. **Simplicity**: Clean, straightforward implementations without unnecessary complexity
2. **No Cross-Contract Dependencies**: Each contract operates independently
3. **User-Focused**: Designed to genuinely help users accept life's permanence
4. **Humorous Yet Practical**: Tackles a relatable problem with levity while providing real value

## Contributing

We welcome contributions! Here's how you can help:

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add some amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## Testing

The project includes comprehensive test suites for both contracts:

```bash
npm test
```

## Security Considerations

- All contract functions include proper access controls
- Input validation prevents malicious data
- No external dependencies reduce attack surface
- Immutable blockchain ensures data integrity

## License

This project is open source and available under the MIT License.

## Acknowledgments

- Built with Clarinet by Hiro Systems
- Powered by the Stacks Blockchain
- Inspired by countless developers who've wished for Ctrl+Z in real life

## Support

If you're struggling with the permanence of real-world actions (or have questions about the contracts), please:
- Open an issue on GitHub
- Join our community discussions
- Remember: Everyone makes mistakes, and that's perfectly okay

## Roadmap

- [ ] Add support for more real-world scenarios
- [ ] Implement achievement badges for acceptance milestones
- [ ] Create a web interface for easier interaction
- [ ] Add community-driven affirmations
- [ ] Integrate with mental health resources

---

**Remember:** Life doesn't have a Ctrl+Z, but it does have growth, learning, and moving forward. 🌱
