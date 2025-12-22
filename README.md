# Ace Validator Assessment Service - QA Testing Project

This QA project tests the REST APIs for the Ace Validator Assessment Service following the business flow: Project → UoC/Qualification → Assessments (kba, sba, wba) → AssessmentItems → DiscussionThreads.

## Project Structure

```
AV-QA/
├── QA-RoundOne/          # First level of testing
├── QA-RoundTwo/          # Second level of testing
├── QA-RoundThree/        # Third level of testing
├── developer-portal/     # Swagger UI web portal for API testing
│   ├── index.html        # Swagger UI portal
│   ├── start-portal.sh   # Portal startup script
│   └── README.md         # Portal documentation
├── scripts/
│   ├── generate-jwt.sh   # JWT token generation script
│   └── common.sh         # Common test utilities
├── ISSUE_TEMPLATE.md     # GitHub Issues template for bug reporting
├── setup.sh              # Quick setup script
└── README.md            # This file
```

## Prerequisites

- `curl` command-line tool
- `jq` for JSON parsing (optional but recommended)
- `openssl` for JWT token generation
- Bash shell (Linux/macOS/Git Bash on Windows)

## Setup

### Quick Setup
Run the setup script:
```bash
./setup.sh
```

This will:
- Check prerequisites
- Generate JWT tokens for test users
- Create necessary directories

### Manual Setup

1. Set the JWT secret:
```bash
export JWT_SECRET="your-jwt-secret-key"
```

2. Generate JWT tokens for test users:
```bash
cd scripts
./generate-jwt.sh
```

This will generate tokens for:
- `admin-user-001` (Admin role)
- `admin-user-002` (Lead-Validator role)
- `admin-user-003` (Validator role)

3. Set the API base URL (optional):
```bash
export API_BASE_URL="https://ace-validator-from-proto-production.up.railway.app"
```

## Test Accounts

- **admin-user-001**: Admin role
- **admin-user-002**: Lead-Validator role
- **admin-user-003**: Validator role

## Developer Portal

An interactive web-based portal for testing APIs using Swagger UI:

### Docker Deployment (Recommended)

```bash
cd developer-portal
./docker-start.sh
# Portal available at: http://localhost:8080
```

### Alternative: Simple HTTP Server

```bash
cd developer-portal
./start-portal.sh
# Or: python3 -m http.server 8080
```

**Features:**
- 📚 Interactive API documentation
- 🔐 JWT token management
- 🧪 Test APIs directly from browser
- 📝 View full request/response details
- 🐳 Docker deployment with nginx

See [developer-portal/README.md](developer-portal/README.md) for detailed usage.
See [developer-portal/DOCKER.md](developer-portal/DOCKER.md) for Docker deployment guide.

## Running Tests

### QA-RoundOne
```bash
cd QA-RoundOne
# Run all tests
./run-all-tests.sh
# Or run individual test scripts
./01-test-uoc-list.sh
```

### QA-RoundTwo
```bash
cd QA-RoundTwo
./run-all-tests.sh
```

### QA-RoundThree
```bash
cd QA-RoundThree
./run-all-tests.sh
```

## Business Flow Testing Order

1. **UoC Setup**: List and create Units of Competency
2. **Qualification Setup**: Create qualifications linked to UoCs
3. **Project Creation**: Create projects tied to UoC and Qualification
4. **User Roles**: Add user roles to projects
5. **Assessments**: Create kba, sba, and wba assessments
6. **AssessmentItems**: Create and manage assessment items
7. **DiscussionThreads**: Create and manage discussion threads for assessment items
8. **File Upload**: Test file upload functionality
9. **Payments**: Test payment processing (if applicable)

## Bug Reporting

When bugs are found, create a GitHub Issue using the template in `ISSUE_TEMPLATE.md`. Include:
- API endpoint tested
- Request/Response details
- Expected vs Actual behavior
- Test script used
- Test user role

## Notes

- All API calls require JWT authentication via the Authorization header
- Test scripts save responses to `responses/` directory for analysis
- Failed tests will be logged in `test-results.log`

