# Decentralized Smart Parking Management System

A comprehensive blockchain-based parking spot management platform built on the Stacks blockchain, enabling real-time reservations, automated payments, and decentralized ownership of parking spaces.

## Overview

This smart contract provides a complete solution for managing parking spaces in a decentralized manner. It allows parking spot owners to register their spaces, set pricing, and earn revenue, while users can reserve spots, make payments, and track their parking history.

## Features

### Core Functionality
- **Parking Spot Registration**: Property owners can register parking spaces with custom pricing
- **Real-time Reservations**: Users can reserve parking spots in advance
- **Automated Billing**: Transparent, blockchain-based payment processing
- **Multiple Spot Types**: Support for regular, handicap-accessible, EV charging, and VIP spots
- **Session Management**: Complete check-in/check-out system with time tracking

### Advanced Features
- **User Account Management**: Built-in wallet system for deposits and withdrawals
- **Performance Analytics**: Track spot utilization and revenue metrics
- **Reputation System**: User scoring based on parking behavior
- **Penalty System**: Automated overtime charges and enforcement
- **Emergency Controls**: Administrative functions for system maintenance

## Contract Architecture

### Data Structures

#### Parking Spots
- Spot identifier and ownership details
- Location description and category
- Pricing and availability status
- Current occupancy information

#### Reservations
- Time-based booking system
- Cost calculations and payment tracking
- Reservation status management

#### User Accounts
- Balance management for payments
- Parking history and statistics
- Reputation scoring system

#### Sessions
- Check-in/check-out tracking
- Duration-based billing
- Performance analytics

## Spot Categories

1. **Regular Parking Spot** (ID: 1) - Standard parking spaces
2. **Handicap Accessible Spot** (ID: 2) - ADA compliant spaces
3. **Electric Vehicle Charging Spot** (ID: 3) - EV charging stations
4. **VIP Premium Parking Spot** (ID: 4) - Premium location spaces

## Getting Started

### Prerequisites
- Stacks wallet with STX tokens
- Access to Stacks blockchain network
- Basic understanding of smart contract interactions

### Deployment
1. Deploy the contract to the Stacks blockchain
2. The deploying address becomes the contract administrator
3. Configure system parameters as needed

## Usage Guide

### For Parking Spot Owners

#### Register a New Parking Spot
```clarity
(register-new-parking-spot "Downtown Lot A, Space 15" u1 u2000000)
```
- Parameters: location description, spot category, hourly rate in microSTX
- Returns: New spot identifier

#### Modify Spot Settings
```clarity
(modify-parking-spot-settings u1 u2500000 true)
```
- Parameters: spot ID, new hourly rate, operational status
- Only spot owners can modify their spots

### For Users

#### Add Funds to Account
```clarity
(add-funds-to-account u10000000)
```
- Deposits STX tokens to your contract balance
- Required for making reservations and payments

#### Create a Reservation
```clarity
(create-parking-reservation u1 u1234567890 u3600)
```
- Parameters: spot ID, start timestamp, duration in seconds
- Automatically deducts payment from account balance

#### Start Parking Session
```clarity
(begin-parking-session u1)
```
- Check in to your reserved or available spot
- Starts the billing timer

#### Complete Parking Session
```clarity
(complete-parking-session u1)
```
- Check out and finalize payment
- Calculates total cost based on actual usage

### Read-Only Functions

#### Check Spot Details
```clarity
(get-parking-spot-details u1)
```

#### View Account Balance
```clarity
(get-user-account-balance 'SP1234...)
```

#### Calculate Session Cost
```clarity
(calculate-parking-session-cost u1 u3600)
```

#### Check Spot Availability
```clarity
(check-spot-availability-for-timeframe u1 u1234567890 u1234571490)
```

## System Parameters

### Default Configuration
- **Standard Hourly Rate**: 1,000,000 microSTX (1 STX)
- **Penalty Rate**: 500,000 microSTX per hour (0.5 STX)
- **Maximum Reservation Duration**: 86,400 seconds (24 hours)
- **Owner Revenue Share**: 90%
- **Platform Commission**: 10%

### Administrative Functions
Only the contract administrator can:
- Update system pricing parameters
- Configure reservation limits
- Perform emergency spot unlocks
- Modify system-wide settings

## Error Codes

| Code | Description |
|------|-------------|
| 100  | Unauthorized access |
| 101  | Parking spot not found |
| 102  | Spot already occupied |
| 103  | Spot not currently occupied |
| 104  | Invalid payment amount |
| 105  | Reservation already exists |
| 106  | Reservation does not exist |
| 107  | Reservation time expired |
| 108  | Insufficient user balance |
| 109  | Invalid time parameters |
| 110  | Parking spot disabled |
| 111  | Checkout already completed |
| 112  | Invalid spot type specified |
| 113  | Invalid input parameters |

## Economic Model

### Revenue Distribution
- **Spot Owner**: 90% of parking fees
- **Platform**: 10% commission
- **Penalties**: Additional charges for overtime parking

### Pricing Structure
- Hourly rates set by individual spot owners
- Automatic calculation based on actual usage time
- Penalty charges for exceeding paid time
- Reservation fees charged upfront

### Reputation System
- Users start with a score of 100
- Score increases by 5% for penalty-free sessions
- Score decreases by 5% when penalties are incurred
- Maximum reputation score: 200

## Security Features

### Access Control
- Spot owners can only modify their own spots
- Users can only access their reservations and sessions
- Administrator functions restricted to contract deployer

### Payment Security
- All payments held in contract escrow
- Automatic fund distribution upon session completion
- Withdrawal protection against insufficient balances

### Data Validation
- Input parameter validation for all functions
- Spot and reservation identifier verification
- Time parameter boundary checks

## Analytics and Reporting

### User Statistics
- Total parking sessions completed
- Total amount spent
- Penalties incurred
- Reputation score tracking

### Spot Performance
- Total sessions hosted
- Revenue generated
- Average session duration
- Maintenance timestamps

## Best Practices

### For Spot Owners
1. Set competitive pricing based on location
2. Maintain accurate location descriptions
3. Keep spots in operational status
4. Monitor performance analytics regularly

### For Users
1. Maintain sufficient account balance
2. Arrive on time for reservations
3. Complete check-out promptly to avoid penalties
4. Monitor reputation score

## Troubleshooting

### Common Issues
- **Insufficient Balance**: Ensure adequate funds before reserving
- **Spot Unavailable**: Check availability before attempting reservation
- **Access Denied**: Verify you own the spot or reservation
- **Invalid Parameters**: Check input format and ranges

### Emergency Situations
- Contact administrator for stuck sessions
- Emergency unlock available for critical issues
- System maintenance may temporarily affect availability

## Development and Testing

### Local Testing
1. Deploy contract to local Stacks network
2. Create test accounts and fund them
3. Register test parking spots
4. Simulate reservation and parking scenarios

### Integration
- Compatible with Stacks wallets
- RESTful API integration possible
- Mobile app integration supported