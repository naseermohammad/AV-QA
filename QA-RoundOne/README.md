# QA Round One - First Level Testing

## Overview
First level of testing focusing on basic API functionality following the business flow:
1. UoC (Unit of Competency) listing
2. Project creation and management
3. User roles assignment
4. Assessment creation (kba, sba, wba)
5. AssessmentItem creation and listing
6. DiscussionThread management
7. Organization user management

## Test Scripts

### 01-test-uoc-list.sh
- Tests listing all Units of Competency
- Validates access with different user roles (Admin, Lead-Validator, Validator)

### 02-test-project-creation.sh
- Tests project creation
- Validates project creation with Admin role
- Tests access control for other roles

### 03-test-project-list.sh
- Tests listing all projects
- Validates access with different user roles

### 04-test-user-roles.sh
- Tests adding user roles to projects
- Tests updating user roles
- Validates role-based access

### 05-test-assessment-creation.sh
- Tests creating KBA (Knowledge Based Assessment)
- Tests creating SBA (Simulation Based Assessment)
- Tests creating WBA (Workplace Based Assessment)
- Tests file upload signed URL generation

### 06-test-assessment-items.sh
- Tests listing assessment items
- Tests creating Multiple Choice items
- Tests creating True/False items
- Tests creating Short Answer items

### 07-test-discussion-threads.sh
- Tests listing discussion thread items
- Tests creating discussion thread items
- Validates access with different roles

### 08-test-org-users.sh
- Tests creating organization users
- Tests listing organization users

### 09-test-project-get.sh
- Tests getting project by ID
- Tests with different user roles
- Tests error handling for invalid IDs

## Running Tests

### Run all tests:
```bash
./run-all-tests.sh
```

### Run individual test:
```bash
./01-test-uoc-list.sh
```

## Prerequisites

1. Set JWT secret:
```bash
export JWT_SECRET="your-jwt-secret-key"
```

2. Generate JWT tokens:
```bash
cd ../scripts
./generate-jwt.sh
```

3. Set API base URL (optional, defaults to production):
```bash
export API_BASE_URL="https://ace-validator-from-proto-production.up.railway.app"
```

## Test Results

- Test logs: `test-results.log`
- API responses: `responses/` directory
- Temporary test data: `/tmp/test-*.txt`

## Bug Reporting

When bugs are found:
1. Check the response files in `responses/` directory
2. Review `test-results.log` for details
3. Create a GitHub Issue using `../ISSUE_TEMPLATE.md`
4. Include request/response details and expected vs actual behavior

