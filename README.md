# Procrastination-Refactor-Backlog

> Turns 'I'll do it later' into a well-structured, never-executed roadmap.

## Overview

The Procrastination-Refactor-Backlog is a blockchain-based system built on the Stacks network using Clarity smart contracts. This project gamifies procrastination by providing a transparent, immutable ledger of tasks that are perpetually scheduled but never quite completed.

## Features

### Smart Contracts

#### 1. Deadline Illusion Stabilizer
Projects confidence that there's still 'plenty of time' until there isn't. This contract manages task deadlines with optimistic time estimations and progressive urgency levels.

**Key Functionality:**
- Create tasks with flexible deadlines
- Track deadline extensions and modifications
- Calculate "perceived time remaining" vs actual time
- Maintain illusion scores for each task
- Emergency deadline panic mode activation

#### 2. Tab Multiplication Engine
Optimizes browser tab count growth until the fan becomes inspirational. This contract tracks and manages digital distractions and context-switching patterns.

**Key Functionality:**
- Register and track open tabs/contexts
- Monitor tab growth rates
- Calculate productivity impact scores
- Award achievements for maximum simultaneous tabs
- Track thermal impact metrics (fan speed correlation)

## Architecture

The system consists of two independent smart contracts that don't interact with each other, maintaining simplicity while providing comprehensive procrastination tracking capabilities.

### Data Structures

Both contracts utilize Clarity's native data types:
- `uint` for counters, scores, and timestamps
- `principal` for user identification
- `string-ascii` and `string-utf8` for descriptions
- Maps for efficient data storage and retrieval
- Lists for tracking collections

## Getting Started

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity smart contract development tool
- [Node.js](https://nodejs.org/) - For running tests
- [Git](https://git-scm.com/) - Version control

### Installation

```bash
# Clone the repository
git clone https://github.com/lamiisa2752-prog/Procrastination-Refactor-Backlog.git

# Navigate to project directory
cd Procrastination-Refactor-Backlog

# Check contract syntax
clarinet check

# Run tests
npm test
```

### Project Structure

```
Procrastination-Refactor-Backlog/
├── contracts/
│   ├── deadline-illusion-stabilizer.clar
│   └── tab-multiplication-engine.clar
├── tests/
│   ├── deadline-illusion-stabilizer.test.ts
│   └── tab-multiplication-engine.test.ts
├── settings/
│   ├── Devnet.toml
│   ├── Testnet.toml
│   └── Mainnet.toml
├── Clarinet.toml
├── package.json
└── README.md
```

## Usage

### Deadline Illusion Stabilizer

```clarity
;; Create a new task with deadline
(contract-call? .deadline-illusion-stabilizer create-task 
    "Refactor legacy codebase" 
    u10080) ;; 7 days in minutes

;; Extend deadline (procrastinate)
(contract-call? .deadline-illusion-stabilizer extend-deadline 
    u1 
    u1440) ;; Add 1 day

;; Check illusion score
(contract-call? .deadline-illusion-stabilizer get-illusion-score u1)
```

### Tab Multiplication Engine

```clarity
;; Register a new tab
(contract-call? .tab-multiplication-engine open-tab 
    "https://stackoverflow.com/questions/...") 

;; Update tab count
(contract-call? .tab-multiplication-engine record-tab-count u47)

;; Check productivity impact
(contract-call? .tab-multiplication-engine calculate-productivity-impact)
```

## Development

### Running Tests

```bash
clarinet test
```

### Checking Contract Syntax

```bash
clarinet check
```

### Console Interaction

```bash
clarinet console
```

## Smart Contract Details

### Security Features

- Principal-based authentication for user actions
- Read-only functions for safe data queries
- Bounded iterations to prevent gas exhaustion
- Input validation on all public functions

### Error Handling

Both contracts implement comprehensive error codes:
- `u100`: Unauthorized access
- `u101`: Task/Tab not found
- `u102`: Invalid parameters
- `u103`: Operation not allowed

## Contributing

This is a demonstration project showcasing Clarity smart contract development. Feel free to fork and experiment with your own procrastination tracking mechanisms.

## Testing Philosophy

Our contracts are tested against realistic procrastination scenarios:
- ✓ Creating tasks with impossible deadlines
- ✓ Extending deadlines multiple times
- ✓ Opening tabs faster than closing them
- ✓ Achieving maximum tab count records

## Roadmap

- [ ] Add task prioritization (someday)
- [ ] Implement tab categorization (eventually)
- [ ] Create deadline reminder system (maybe)
- [ ] Build analytics dashboard (when I get around to it)
- [ ] Write more tests (definitely tomorrow)

## License

MIT License - Feel free to procrastinate with this code.

## Acknowledgments

Special thanks to:
- Coffee, for making deadlines seem less urgent
- Browser tabs, for providing endless distraction
- Stack Overflow, for being there when nothing works
- Future self, who will definitely fix all of this

## Contact

GitHub: [@lamiisa2752-prog](https://github.com/lamiisa2752-prog)

---

*Remember: Today's procrastination is tomorrow's legacy code.*
