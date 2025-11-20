# Athletic Health Records Management Smart Contract

## Overview

A decentralized blockchain system for comprehensive athlete health tracking, injury documentation, medical clearance coordination, and performance analytics. This smart contract provides immutable, transparent health records while enabling seamless collaboration between athletes, medical professionals, and sports organizations for optimal athlete safety and care.

## Features

### Core Functionality

- **Athlete Registration and Management**: Register athletes with complete profile information including name, sport, team, position, and birth date
- **Injury Reporting**: Document injuries with detailed information including type, body part, severity, and description
- **Medical Clearance System**: Authorized medical staff can review and clear injuries with recovery time and medical notes
- **Risk Assessment**: Automatic calculation of athlete risk scores based on injury history
- **Team Analytics**: Comprehensive team-level health metrics and performance tracking
- **Sport-Specific Statistics**: Track injury patterns by sport and body part
- **Monthly Reporting**: Aggregated injury data organized by time periods

### Access Control

- **Contract Owner**: Full administrative access including system initialization and medical staff management
- **Medical Staff**: Authorized professionals who can issue medical clearances and assess team risks
- **Athletes**: Can register, update their profiles, and report injuries
- **Public Read Access**: Anyone can view athlete profiles, injury records, and statistics

## Data Structures

### Athlete Profiles

Stores comprehensive athlete information:
- Full name, sport, team, position
- Birth date and registration details
- Medical clearance status
- Injury statistics (total and active injuries)
- Last injury date

### Injury Records

Detailed injury documentation:
- Injury type and affected body part
- Severity level (1-10 scale)
- Date of occurrence and description
- Medical clearance status
- Recovery time and medical notes
- Treatment requirements

### Medical Staff Registry

Authorized healthcare professionals:
- Name and credentials
- Medical specialty
- Authorization details
- Clearances issued count
- Active status

### Team Metrics

Aggregated team-level statistics:
- Total athletes and injuries
- Active and cleared injuries
- High-risk athlete count
- Last update timestamp

### Analytics Data

- Sport-specific injury statistics by body part
- Injury type occurrence tracking
- Monthly aggregated reports

## Constants

### Severity Levels
- Minor: Level 1
- Moderate: Level 5
- Severe: Level 8
- Critical: Level 10

### Risk Assessment Weights
- Total injuries weight: 10
- Active injuries weight: 25

### Blockchain Time Calculations
- Blocks per day: 144
- Blocks per month: 4380
- Blocks per year: 52560

## Public Functions

### System Administration

**init-system()**
- Initializes the health management system
- Restricted to contract owner
- Can only be called once

**add-medical-staff(staff-principal, name, credentials, specialty)**
- Registers new authorized medical professional
- Restricted to contract owner
- Requires valid principal and non-empty strings

**remove-medical-staff(staff-principal)**
- Deactivates medical professional authorization
- Restricted to contract owner
- Sets staff member's active status to false

### Athlete Management

**register-athlete(full-name, sport, team, position, birth-date)**
- Creates new athlete profile in the system
- Returns unique athlete ID
- Links wallet address to athlete profile
- Updates team statistics
- Validates all input parameters

**update-athlete(full-name, sport, team, position)**
- Updates existing athlete profile information
- Must be called by registered athlete's wallet
- Handles team transfer statistics updates
- Validates all input parameters

### Injury Management

**report-injury(athlete-id, injury-type, body-part, severity, occurred-at, description, needs-treatment)**
- Records new injury incident for athlete
- Returns unique injury ID
- Updates athlete clearance status to false
- Increments athlete's injury counters
- Updates team, sport, and monthly statistics
- Validates severity level (1-10)

**clear-injury(injury-id, recovery-time, medical-notes)**
- Issues medical clearance for injury
- Restricted to authorized medical staff
- Updates injury clearance status
- Updates athlete's active injury count
- Increments medical staff clearance counter
- Updates team clearance statistics

### Emergency Functions

**emergency-clear(injury-id, justification)**
- Emergency clearance override for critical situations
- Restricted to contract owner
- Requires detailed justification
- Bypasses normal medical staff requirements

### Analytics and Reporting

**get-team-report(team-name)**
- Generates comprehensive team performance report
- Returns injury rate, clearance rate, and high-risk rate
- Includes benchmark comparisons
- All rates expressed as percentages (multiplied by 100)

**assess-team-risk(team-name)**
- Performs comprehensive risk assessment for team
- Restricted to medical staff
- Updates team metrics timestamp
- Returns high-risk athlete count

**get-system-report()**
- Generates comprehensive system health report
- Restricted to owner or medical staff
- Includes utilization statistics
- Provides performance metrics and clearance rates

**batch-update-team(team-name, force-recalc)**
- Batch updates team statistics
- Restricted to contract owner
- Optional force recalculation of all metrics

## Read-Only Functions

### Profile Lookups
- **get-athlete(athlete-id)**: Retrieve athlete profile by ID
- **get-athlete-by-wallet(wallet)**: Retrieve athlete profile by wallet address
- **get-injury(injury-id)**: Retrieve complete injury record
- **get-medical-staff(staff-principal)**: Retrieve medical staff profile

### Status Checks
- **is-medical-staff(staff-principal)**: Verify if principal is active medical staff
- **is-athlete-cleared(athlete-id)**: Check if athlete is medically cleared
- **has-active-injuries(athlete-id)**: Check if athlete has active injuries

### Statistics
- **get-system-stats()**: Compile system-wide statistics
- **get-team-metrics(team-name)**: Retrieve team health metrics
- **get-sport-stats(sport, body-part)**: Sport-specific injury statistics
- **get-injury-type-stats(injury-type)**: Injury type occurrence statistics
- **get-monthly-report(year, month)**: Monthly injury report
- **get-risk-score(athlete-id)**: Calculate athlete risk score
- **get-high-risk-count(team-name)**: High-risk athlete count for team

### Counters
- **get-injury-counter()**: Current injury ID counter
- **get-athlete-counter()**: Current athlete ID counter

## Error Codes

- **ERR-OWNER-ONLY (u100)**: Operation restricted to contract owner
- **ERR-NOT-FOUND (u101)**: Requested entity does not exist
- **ERR-ALREADY-EXISTS (u102)**: Entity already exists in system
- **ERR-UNAUTHORIZED-ACCESS (u103)**: Caller lacks required permissions
- **ERR-INVALID-INPUT-DATA (u104)**: Input validation failed
- **ERR-CLEARANCE-REQUIRED (u105)**: Medical clearance required
- **ERR-INVALID-SEVERITY-LEVEL (u106)**: Severity must be between 1-10
- **ERR-FUTURE-DATE-NOT-ALLOWED (u107)**: Date cannot be in the future
- **ERR-NOT-MEDICALLY-CLEARED (u108)**: Athlete not medically cleared

## Risk Assessment Algorithm

Risk score is calculated as:
```
Risk Score = (Total Injuries × 10) + (Active Injuries × 25)
```

Active injuries carry significantly more weight than historical injuries to prioritize current health concerns.

## Validation Rules

### String Inputs
- All strings are sanitized to prevent empty values
- Minimum length requirements enforced for critical fields
- Maximum lengths: 30, 50, 100, 200, or 300 characters depending on field

### Numeric Inputs
- Severity levels: 1-10 (inclusive)
- Birth dates and injury dates: Must not exceed current block height
- Athlete IDs and injury IDs: Must reference existing records

### Principal Validation
- Must not be zero address (SP000000000000000000002Q6VF78)
- Must be unique for athlete wallet registration

## Usage Examples

### Registering an Athlete
```clarity
(contract-call? .athletic-health register-athlete
  "John Smith"
  "Basketball"
  "Lakers"
  "Point Guard"
  u1000000)
```

### Reporting an Injury
```clarity
(contract-call? .athletic-health report-injury
  u1
  "ACL Tear"
  "Knee"
  u8
  u1050000
  "Injury occurred during practice drill"
  true)
```

### Clearing an Injury
```clarity
(contract-call? .athletic-health clear-injury
  u1
  u30
  "Completed physical therapy. Full range of motion restored. Cleared for full contact.")
```

### Checking Risk Score
```clarity
(contract-call? .athletic-health get-risk-score u1)
```

## Statistics and Analytics

The contract automatically maintains several analytics dimensions:

1. **Team Level**: Tracks injury rates, clearance rates, and high-risk athletes per team
2. **Sport Level**: Analyzes injury patterns by sport and body part
3. **Injury Type**: Monitors occurrence and severity trends by injury type
4. **Temporal**: Monthly aggregated reports for trend analysis
5. **System Wide**: Overall utilization and performance metrics

## Security Considerations

- Immutable injury records ensure data integrity
- Role-based access control prevents unauthorized modifications
- Input validation on all public functions
- Medical clearances require authorized staff credentials
- Emergency override requires contract owner authorization

## Best Practices

1. **Medical Staff**: Always provide detailed medical notes when clearing injuries
2. **Athletes**: Report injuries promptly with accurate severity assessments
3. **Teams**: Regularly review team metrics and high-risk athlete counts
4. **Administrators**: Maintain up-to-date medical staff registry

## Limitations

- String lengths are fixed and cannot exceed defined maximums
- Injury severity scale is limited to 1-10
- Time calculations based on blockchain block heights
- Once recorded, injury data cannot be deleted (only cleared)