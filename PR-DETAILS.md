## Description

This PR implements the `community-safety-coordinator` smart contract to enable decentralized neighborhood watch programs, incident reporting, and emergency response coordination.

## Key Features

### Volunteer Management
- Register neighborhood watch volunteers with unique IDs
- Track volunteer participation metrics (patrols completed, hours served)
- Manage volunteer activation status
- Maintain volunteer accountability through on-chain records

### Incident Reporting System
- Report safety incidents with detailed information (type, description, location)
- Categorize incidents by severity level (low, medium, high)
- Track incident status progression (reported → investigating → resolved)
- Record incident resolution with volunteer responder attribution
- Aggregate statistics on total incidents and resolution rates

### Patrol Coordination
- Schedule patrol shifts with time blocks and coverage areas
- Track patrol completion status
- Record patrol notes and observations
- Calculate volunteer patrol hours automatically
- Count total patrols per volunteer

### Safety Alert Broadcasting
- Broadcast community-wide safety alerts
- Categorize alerts by severity level
- Track alert issuers and timestamps
- Deactivate alerts when situations are resolved
- Allow both issuers and administrators to deactivate alerts

### Emergency Contact Network
- Register emergency contacts with secure phone hash storage
- Assign contact roles (responder, coordinator, etc.)
- Track contact availability status
- Enable rapid communication during emergencies

### Statistics & Analytics
- Track total incidents reported
- Monitor incident resolution rates
- Count volunteer patrol activities
- Measure community safety engagement

## Technical Implementation

The contract features:
- **Volunteer tracking** with patrol and hour counters
- **Incident lifecycle management** with status transitions
- **Optional responder field** for incident resolution tracking
- **Severity classifications** for both incidents and alerts
- **Hash-based phone storage** for privacy
- **Principal-based authorization** for volunteer actions
- **Owner-only administrative functions** for system management
- **Comprehensive read-only query functions**

## Contract Functions

**Read-Only Functions:**
- `get-volunteer`, `get-volunteer-by-id` - Retrieve volunteer information
- `get-incident` - Get incident details
- `get-patrol` - View patrol schedules
- `get-alert` - Check safety alerts
- `get-emergency-contact` - Access emergency contact info
- `get-total-incidents`, `get-total-resolved` - System statistics
- `get-volunteer-patrol-count` - Track volunteer activity

**Public Functions:**
- `register-volunteer` - Join neighborhood watch
- `update-volunteer-status` - Admin status management
- `report-incident` - Submit safety incidents
- `update-incident-status` - Admin status updates
- `resolve-incident` - Mark incidents as resolved
- `schedule-patrol` - Plan patrol shifts
- `complete-patrol` - Log patrol completion
- `broadcast-alert` - Issue safety alerts
- `deactivate-alert` - Cancel alerts
- `register-emergency-contact` - Add emergency contacts
- `update-contact-availability` - Update availability status

## Validation & Testing

Contract validated with `clarinet check` - all syntax checks pass successfully.

## Community Safety Impact

This platform:
- Strengthens neighborhood connections
- Enables proactive crime prevention
- Improves emergency response coordination
- Creates transparent safety records
- Encourages community participation
- Builds safer neighborhoods through collaboration
