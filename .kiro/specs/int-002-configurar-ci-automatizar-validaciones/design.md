# Design Document

## Overview

Este documento describe el diseño para implementar un pipeline de CI robusto en GitHub Actions para Aurora16. El sistema automatizará validaciones de código, pruebas y seguridad en cada cambio, garantizando calidad y confiabilidad antes de la integración.

**Estado actual del proyecto:**
- Ya existe un workflow básico de CI en `.github/workflows/ci.yml`
- Incluye: Brakeman (security scan), Importmap audit (JS dependencies), RuboCop (linting)
- **Falta**: Ejecución de pruebas automatizadas (RSpec) y escaneo de vulnerabilidades en gems Ruby (Bundler Audit)
- RSpec ya está configurado y funcionando localmente
- RuboCop usa Rails Omakase rules

**Objetivo del diseño:**
Extender el pipeline existente para incluir todas las validaciones necesarias, optimizar el rendimiento con caching y paralelización, y asegurar que el pipeline sea confiable y eficiente.

## Architecture

### High-Level Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                    GitHub Repository                         │
│  (Push to branch / Pull Request created)                    │
└────────────────────┬────────────────────────────────────────┘
                     │
                     ▼
┌─────────────────────────────────────────────────────────────┐
│              GitHub Actions Workflow                         │
│                  (.github/workflows/ci.yml)                  │
└─────────────────────────────────────────────────────────────┘
                     │
        ┌────────────┼────────────┬────────────┐
        ▼            ▼            ▼            ▼
   ┌─────────┐ ┌─────────┐ ┌─────────┐ ┌─────────┐
   │  Lint   │ │  Test   │ │Security │ │Security │
   │  Job    │ │  Job    │ │ Ruby    │ │   JS    │
   │         │ │         │ │  Job    │ │  Job    │
   └─────────┘ └─────────┘ └─────────┘ └─────────┘
        │            │            │            │
        │            │            │            │
        ▼            ▼            ▼            ▼
   ┌─────────────────────────────────────────────┐
   │         Execution Results                    │
   │  ✓ Pass: All checks green                   │
   │  ✗ Fail: Any check fails → Block merge      │
   └─────────────────────────────────────────────┘
```

### Workflow Execution Flow

```mermaid
graph TD
    A[Git Push/PR] --> B[Trigger CI Workflow]
    B --> C{Parallel Jobs}
    C --> D[Lint Job]
    C --> E[Test Job]
    C --> F[Security Ruby Job]
    C --> G[Security JS Job]

    D --> D1[Checkout Code]
    D1 --> D2[Setup Ruby + Cache]
    D2 --> D3[Run RuboCop]

    E --> E1[Checkout Code]
    E1 --> E2[Setup Ruby + Cache]
    E2 --> E3[Setup Database]
    E3 --> E4[Run RSpec]

    F --> F1[Checkout Code]
    F1 --> F2[Setup Ruby + Cache]
    F2 --> F3[Run Brakeman]
    F3 --> F4[Run Bundler Audit]

    G --> G1[Checkout Code]
    G1 --> G2[Setup Ruby + Cache]
    G2 --> G3[Run Importmap Audit]

    D3 --> H{All Jobs Pass?}
    E4 --> H
    F4 --> H
    G3 --> H

    H -->|Yes| I[✓ CI Success]
    H -->|No| J[✗ CI Failure]
```

## Components and Interfaces

### 1. GitHub Actions Workflow File

**Location**: `.github/workflows/ci.yml`

**Trigger Events**:
- `push` to any branch
- `pull_request` creation/update

**Jobs Structure**:

#### Job 1: `lint` (Ya existe, mantener)
- **Purpose**: Validar estilo de código con RuboCop
- **Runner**: `ubuntu-latest`
- **Steps**:
  1. Checkout code
  2. Setup Ruby with bundler cache
  3. Run `bin/rubocop -f github`

#### Job 2: `test` (NUEVO - A implementar)
- **Purpose**: Ejecutar suite de pruebas RSpec
- **Runner**: `ubuntu-latest`
- **Steps**:
  1. Checkout code
  2. Setup Ruby with bundler cache
  3. Setup PostgreSQL service
  4. Setup test database (create, schema load)
  5. Run `bundle exec rspec`
  6. Upload test results (opcional, para reporting)

#### Job 3: `scan_ruby` (Ya existe, extender)
- **Purpose**: Escanear vulnerabilidades en código Ruby y dependencias
- **Runner**: `ubuntu-latest`
- **Steps**:
  1. Checkout code
  2. Setup Ruby with bundler cache
  3. Run `bin/brakeman --no-pager` (ya existe)
  4. Run `bundle exec bundler-audit check --update` (NUEVO)

#### Job 4: `scan_js` (Ya existe, mantener)
- **Purpose**: Escanear vulnerabilidades en dependencias JavaScript
- **Runner**: `ubuntu-latest`
- **Steps**:
  1. Checkout code
  2. Setup Ruby with bundler cache
  3. Run `bin/importmap audit`

### 2. Local Development Commands

Para permitir que los developers ejecuten las mismas validaciones localmente:

#### Lint
```bash
bundle exec rubocop
# Auto-fix
bundle exec rubocop -a
```

#### Tests
```bash
bundle exec rspec
# Specific file
bundle exec rspec spec/models/user_spec.rb
# With coverage
COVERAGE=true bundle exec rspec
```

#### Security Scans
```bash
# Brakeman (static analysis)
bundle exec brakeman

# Bundler Audit (gem vulnerabilities)
bundle exec bundler-audit check --update

# Importmap Audit (JS dependencies)
bin/importmap audit
```

### 3. Caching Strategy

**Ruby Dependencies Cache**:
- Managed by `ruby/setup-ruby@v1` action
- Uses `bundler-cache: true`
- Cache key based on `Gemfile.lock`
- Speeds up bundle install significantly

**Database Schema Cache**:
- Not implemented initially (complexity vs benefit)
- Can be added later if test execution time becomes an issue

### 4. PostgreSQL Service Configuration

For the test job, we need a PostgreSQL service container:

```yaml
services:
  postgres:
    image: postgres:18
    env:
      POSTGRES_USER: postgres
      POSTGRES_PASSWORD: postgres
      POSTGRES_DB: aurora16_test
    ports:
      - 5432:5432
    options: >-
      --health-cmd pg_isready
      --health-interval 10s
      --health-timeout 5s
      --health-retries 5
```

**Environment Variables for Test Job**:
```yaml
env:
  DATABASE_URL: postgres://postgres:postgres@localhost:5432/aurora16_test
  RAILS_ENV: test
```

## Data Models

No se requieren cambios en los modelos de datos. Este spec es puramente de infraestructura.

## Error Handling

### Failure Scenarios and Responses

| Scenario | Detection | Response | Developer Action |
|----------|-----------|----------|------------------|
| Lint violations | RuboCop exit code ≠ 0 | Fail job, show violations | Run `rubocop -a` locally, fix remaining issues |
| Test failures | RSpec exit code ≠ 0 | Fail job, show failures | Run `rspec` locally, fix failing tests |
| Security vulnerabilities (Ruby) | Brakeman/Bundler Audit exit code ≠ 0 | Fail job, show CVEs | Update vulnerable gems, review Brakeman findings |
| Security vulnerabilities (JS) | Importmap audit exit code ≠ 0 | Fail job, show vulnerabilities | Update vulnerable packages |
| Database connection failure | PostgreSQL service unhealthy | Fail job, show connection error | Check service configuration |
| Timeout (>10 min) | GitHub Actions timeout | Fail job | Optimize tests, check for hanging processes |

### Exit Codes

All validation tools follow standard Unix exit codes:
- `0`: Success (all checks passed)
- `Non-zero`: Failure (violations/failures detected)

The workflow will fail if ANY job returns a non-zero exit code.

## Testing Strategy

### Pre-CI Testing (Local)

Developers should run these commands before pushing:

```bash
# Full validation suite (recommended)
bundle exec rubocop && bundle exec rspec && bundle exec brakeman && bundle exec bundler-audit check --update

# Quick validation (lint + fast tests)
bundle exec rubocop && bundle exec rspec --tag ~slow
```

### CI Testing

The CI pipeline itself will be tested by:

1. **Positive Test**: Push a valid change → CI should pass
2. **Negative Tests**:
   - Push code with lint violations → CI should fail on lint job
   - Push code with failing test → CI should fail on test job
   - Introduce vulnerable dependency → CI should fail on security job

### Test Coverage

Current test coverage (from existing specs):
- Models: `User`, `Organization` (basic specs exist)
- Requests: `App::CoursesController` (basic specs exist)

**Note**: This spec does NOT require increasing test coverage. It only ensures existing tests run in CI.

## Dependencies

### Existing Dependencies (Already in Gemfile)

```ruby
group :development, :test do
  gem "brakeman", require: false
  gem "rubocop-rails-omakase", require: false
  gem "rspec-rails"
  gem "factory_bot_rails"
  gem "ffaker"
end

group :test do
  gem "shoulda-matchers"
end
```

### New Dependencies Required

```ruby
group :development, :test do
  gem "bundler-audit", require: false
end
```

**Bundler Audit**:
- Purpose: Check for vulnerable versions of gems
- Maintains a database of known CVEs
- Command: `bundle exec bundler-audit check --update`
- Exit code: Non-zero if vulnerabilities found

### GitHub Actions Dependencies

All actions use official, maintained versions:
- `actions/checkout@v4`: Checkout repository code
- `ruby/setup-ruby@v1`: Setup Ruby environment with caching

## Documentation Structure

### 1. README Updates (Optional)

Add a "CI/CD" section to the main README:

```markdown
## CI/CD

This project uses GitHub Actions for continuous integration.

### Running Validations Locally

Before pushing code, run:

```bash
# Lint
bundle exec rubocop

# Tests
bundle exec rspec

# Security scans
bundle exec brakeman
bundle exec bundler-audit check --update
```

### CI Pipeline

The CI pipeline runs automatically on:
- Every push to any branch
- Every pull request

It validates:
- Code style (RuboCop)
- Tests (RSpec)
- Security vulnerabilities (Brakeman, Bundler Audit, Importmap Audit)

All checks must pass before merging.
```

### 2. Workflow Documentation

The workflow file itself should include comments explaining each job and step.

## Implementation Phases

### Phase 1: Add Bundler Audit Dependency
- Add `bundler-audit` gem to Gemfile
- Run `bundle install`
- Test locally: `bundle exec bundler-audit check --update`

### Phase 2: Extend Security Job
- Add Bundler Audit step to existing `scan_ruby` job
- Test that it fails on vulnerable dependencies

### Phase 3: Add Test Job
- Create new `test` job in workflow
- Configure PostgreSQL service
- Setup database
- Run RSpec
- Test that it fails on test failures

### Phase 4: Optimize Performance
- Verify bundler cache is working
- Ensure jobs run in parallel
- Measure total execution time (target: <10 minutes)

### Phase 5: Documentation
- Update README with CI information
- Add comments to workflow file
- Document local validation commands

## Rationale for Key Decisions

### 1. Why extend existing workflow instead of creating new one?

**Decision**: Extend `.github/workflows/ci.yml` instead of creating a new file.

**Rationale**:
- The project already has a CI workflow with 3 jobs
- Adding jobs to existing workflow is simpler than managing multiple workflows
- All validation jobs are related (code quality + security)
- Easier to maintain a single workflow file

### 2. Why use Bundler Audit instead of other tools?

**Decision**: Use `bundler-audit` for Ruby dependency scanning.

**Rationale**:
- Lightweight and fast
- Maintained by rubysec.com (trusted source)
- Simple CLI interface
- Already used by many Rails projects
- Complements Brakeman (which does static code analysis, not dependency scanning)

### 3. Why PostgreSQL 18 for CI?

**Decision**: Use `postgres:18` Docker image in CI.

**Rationale**:
- Matches production environment exactly (production uses PostgreSQL 18.0)
- Rails 8.1 supports PostgreSQL 18
- Official Docker image, well-maintained
- Fast startup with health checks
- Ensures consistency between CI and production environments

### 4. Why not add test coverage reporting initially?

**Decision**: Don't add SimpleCov or coverage reporting in this spec.

**Rationale**:
- Scope creep - this spec is about CI automation, not coverage
- Can be added later as a separate enhancement
- Current focus is on running existing tests, not measuring coverage
- Keeps implementation simple and focused

### 5. Why fail on ANY vulnerability severity?

**Decision**: Fail CI on any detected vulnerability, regardless of severity.

**Rationale**:
- Aligns with intent requirement: "Fallar el pipeline ante cualquier vulnerabilidad detectada, sin excepción por severidad"
- Security-first approach
- Forces team to address vulnerabilities promptly
- Can be relaxed later if needed (e.g., allow low severity with justification)

### 6. Why 10-minute timeout target?

**Decision**: Target <10 minutes for full CI execution.

**Rationale**:
- Balance between thoroughness and developer experience
- Parallel jobs reduce total time
- Bundler cache significantly speeds up Ruby setup
- Current test suite is small, should execute quickly
- Can be optimized further if needed (e.g., test parallelization)

### 7. Why not use matrix strategy for multiple Ruby versions?

**Decision**: Test only against Ruby version in `.ruby-version` file.

**Rationale**:
- Project uses a single Ruby version (3.4.7)
- Not a library/gem that needs multi-version support
- Reduces CI time and complexity
- Can be added later if multi-version support is needed

### 8. Why separate security jobs for Ruby and JS?

**Decision**: Keep `scan_ruby` and `scan_js` as separate jobs.

**Rationale**:
- Already implemented this way
- Clear separation of concerns
- Easier to identify which type of vulnerability was found
- JS scanning (importmap) is independent of Ruby scanning
- Allows for different failure handling if needed in the future

## Performance Considerations

### Expected Execution Times

Based on typical Rails 8 projects with similar setup:

| Job | Estimated Time | Notes |
|-----|----------------|-------|
| `lint` | 30-60 seconds | Fast, only static analysis |
| `test` | 2-5 minutes | Depends on test count (currently ~10 tests) |
| `scan_ruby` | 1-2 minutes | Brakeman + Bundler Audit |
| `scan_js` | 30 seconds | Importmap audit is fast |
| **Total (parallel)** | **5-7 minutes** | Jobs run in parallel |

### Optimization Strategies

1. **Bundler Cache**: Enabled via `bundler-cache: true` (saves 1-2 minutes per job)
2. **Parallel Jobs**: All jobs run simultaneously (saves 5-10 minutes vs sequential)
3. **Database Setup**: Use `db:test:prepare` instead of `db:migrate` (faster)
4. **Minimal Dependencies**: Only install gems needed for testing

### Future Optimizations (Out of Scope)

- Test parallelization with `parallel_tests` gem
- Database schema caching
- Docker layer caching for faster Ruby setup
- Conditional job execution (e.g., skip tests if only docs changed)

## Security Considerations

### Secrets Management

No secrets are required for this CI pipeline. All operations are read-only:
- Code checkout (public or repo access via GitHub token)
- Dependency installation (public gems)
- Test execution (local database)

### Vulnerability Database Updates

Bundler Audit maintains a local database of CVEs. The `--update` flag ensures the database is current before scanning:

```bash
bundle exec bundler-audit check --update
```

This downloads the latest vulnerability data from rubysec.com.

### False Positives

If a vulnerability is a false positive or cannot be fixed immediately:
- Document the decision (e.g., in a security.md file)
- Consider using `.bundler-audit.yml` to ignore specific advisories (with justification)
- This should be rare and require team approval

## Monitoring and Observability

### GitHub Actions UI

All execution results are visible in:
- **Actions tab**: Full history of workflow runs
- **Pull Requests**: Status checks show pass/fail for each job
- **Commit status**: Green checkmark or red X on commits

### Logs and Artifacts

Each job produces logs accessible via GitHub Actions UI:
- Lint violations with file/line numbers
- Test failures with stack traces
- Security vulnerabilities with CVE details

### Notifications

GitHub automatically notifies:
- PR author when CI fails
- Commit author when push triggers failed CI

No additional notification setup required.

## Rollout Plan

### Step 1: Local Validation (Week 1)
- Add bundler-audit gem
- Test all validation commands locally
- Ensure existing tests pass
- Fix any existing lint violations

### Step 2: CI Extension (Week 1)
- Update workflow file with new jobs
- Test with a feature branch
- Verify all jobs execute correctly

### Step 3: Team Communication (Week 1)
- Announce CI changes to team
- Share local validation commands
- Document in README

### Step 4: Enforcement (Week 2)
- Enable branch protection rules (require CI to pass)
- Monitor for issues
- Iterate on any problems

## Success Metrics

The implementation will be considered successful when:

1. ✅ CI workflow executes on every push and PR
2. ✅ All 4 jobs (lint, test, scan_ruby, scan_js) run in parallel
3. ✅ Lint job fails on RuboCop violations
4. ✅ Test job fails on RSpec failures
5. ✅ Security jobs fail on vulnerabilities
6. ✅ Total execution time < 10 minutes
7. ✅ Developers can run all validations locally
8. ✅ CI status visible in PRs and commits
9. ✅ No false positives blocking legitimate changes
10. ✅ Team understands how to fix CI failures

