# Food Traceability System

A farm-to-table food traceability platform built on the Stacks blockchain that tracks ingredients through the supply chain for enhanced safety and transparency.

## Overview

The Food Traceability System provides a comprehensive solution for tracking food products from their origin through every stage of the supply chain to the end consumer. By leveraging blockchain technology, this platform ensures immutable records of food handling, processing, and distribution, enabling rapid recall management and building consumer trust through transparency.

## Key Features

### Origin Verification
- Track food origin at farm or production facility
- Record grower information and geographic location
- Document harvest dates and production details

### Supply Chain Monitoring
- Record every custody transfer and processing step
- Track washing, cutting, packaging, and distribution
- Timestamp all supply chain events

### Handling Conditions
- Monitor temperature, humidity, and environmental conditions
- Track storage and transport conditions
- Prevent spoilage through real-time monitoring

### Recall Management
- Enable quick trace-forward and trace-back capabilities
- Identify all affected products and destinations within minutes
- Integrate with lot numbers and batch codes
- Minimize unnecessary waste through precise recall scope

### Certifications & Compliance
- Maintain organic, fair trade, and non-GMO certifications
- Track humane animal treatment certifications
- Store verification documentation

### Consumer Transparency
- Enable QR code and barcode scanning at stores and restaurants
- Display complete product journey and sourcing details
- Show farm stories and producer information
- Provide sustainability metrics (water usage, carbon footprint, biodiversity impact)

### Allergen Tracking
- Alert consumers to allergens based on personal profiles
- Provide detailed ingredient analysis
- Support dietary restriction management

### Freshness Management
- Track expiration dates
- Provide freshness indicators
- Help reduce food waste from expired products

### Feedback Loop
- Facilitate direct feedback to producers
- Enable quality issue reporting
- Support appreciation messages through supply chain

### Recall Notifications
- Notify consumers of affected product purchases
- Provide return instructions and safety information

## Smart Contracts

### supply-chain-tracker
Records food origin, tracks custody transfers, monitors handling conditions, maintains certifications, enables recall functionality, and provides granular ingredient tracking for complex processed foods.

### consumer-interface
Enables consumer scanning, displays sourcing details, shows sustainability metrics, manages allergen alerts, tracks freshness, facilitates producer feedback, and provides recall notifications.

## Technology Stack

- **Blockchain**: Stacks (Clarity smart contracts)
- **Development Framework**: Clarinet
- **Smart Contract Language**: Clarity

## Getting Started

### Prerequisites
- Clarinet installed
- Node.js and npm
- Stacks wallet for deployment

### Installation

```bash
# Clone the repository
git clone https://github.com/AlexanderTremblay787/food-traceability-system.git

# Navigate to project directory
cd food-traceability-system

# Install dependencies
npm install

# Check contracts
clarinet check
```

### Testing

```bash
# Run tests
npm test
```

## Use Cases

1. **Food Safety**: Rapid identification and isolation of contaminated products during food safety incidents
2. **Consumer Trust**: Transparent information about food origins and handling practices
3. **Sustainability**: Track and communicate environmental impact metrics to conscious consumers
4. **Allergen Management**: Protect consumers with dietary restrictions through detailed ingredient tracking
5. **Waste Reduction**: Minimize food waste through better expiration tracking and precise recall management
6. **Producer Connection**: Build direct relationships between consumers and food producers

## Benefits

- **Traceability**: Complete visibility of food journey from farm to table
- **Safety**: Rapid response to contamination events protecting public health
- **Transparency**: Build consumer trust through verifiable supply chain data
- **Efficiency**: Reduce recall costs through precise product identification
- **Sustainability**: Support environmentally conscious purchasing decisions
- **Quality**: Enable feedback loops improving food quality across supply chain

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

## License

This project is licensed under the MIT License.

## Contact

For questions or support, please open an issue in the GitHub repository.
