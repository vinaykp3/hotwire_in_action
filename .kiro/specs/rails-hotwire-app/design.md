# Technical Design Document

## Overview

This document describes the technical design for a task management application built with Ruby on Rails 7+ and Hotwire. The application provides real-time, SPA-like interactions using Turbo Drive for navigation, Turbo Frames for scoped page updates, Turbo Streams for real-time broadcasting, and Stimulus controllers for client-side behavior. ActionCable powers WebSocket connections for live updates across browser tabs.

The architecture follows Rails conventions with a server-rendered HTML approach enhanced by Hotwire, avoiding the complexity of a separate JavaScript frontend framework while delivering a modern, responsive user experience.

## Architecture

### High-Level Architecture

```mermaid
graph TB
    subgraph Client["Browser"]
        TD[Turbo Drive]
        TF[Turbo Frames]
        TS[Turbo Streams Client]
        SC[Stimulus Controllers]
        WS[WebSocket Connection]
    end

    subgraph Server["Rails Application"]
        Router[Rails Router]
        Controllers[Controllers]
        Models[Models]
        Views[Views / Partials]
        AC[ActionCable]
        DB[(MySQL)]
    end

    TD -->|"Intercepts links/forms"| Router
    TF -->|"Scoped requests"| Router
    Router --> Controllers
    Controllers --> Models
    Models --> DB
    Controllers --> Views
    Views -->|"HTML responses"| TD
    Views -->|"Frame responses"| TF
    AC -->|"Broadcasts"| TS
    Models -->|"After callbacks"| AC
    WS <-->|"WebSocket"| AC
    SC -->|"DOM manipulation"| Client
```

### Architectural Decisions

1. **Server-rendered HTML with Hotwire** — No client-side JavaScript framework. All HTML is rendered server-side and delivered via Turbo mechanisms.
2. **MySQL** — Relational database for data integrity and ActiveRecord compatibility.
3. **has_secure_password** — Rails built-in bcrypt authentication rather than Devise, keeping dependencies minimal for this scope.
4. **ActionCable for real-time** — Rails native WebSocket layer integrated with Turbo Streams for broadcasting.
5. **Stimulus for behavior** — Lightweight controllers for form clearing, confirmation dialogs, progress bars, and visual toggles.

### Request Flow Patterns

| Pattern | Mechanism | Use Case |
|---------|-----------|----------|
| Full navigation | Turbo Drive | Page-to-page transitions (login → dashboard) |
| Scoped update | Turbo Frame | Inline editing, filtering, sorting |
| Real-time broadcast | Turbo Stream over ActionCable | Task CRUD reflected across tabs |
| HTTP Stream response | Turbo Stream over HTTP | Immediate feedback after form submission |
| Client behavior | Stimulus | Form reset, confirmation, styling toggles |

## Components and Interfaces

### Controllers (Rails)

| Controller | Responsibility | Key Actions |
|-----------|---------------|-------------|
| `RegistrationsController` | User signup | `new`, `create` |
| `SessionsController` | Authentication | `new`, `create`, `destroy` |
| `TaskListsController` | Task list CRUD | `index`, `create`, `edit`, `update`, `destroy` |
| `TasksController` | Task CRUD + completion | `create`, `edit`, `update`, `destroy`, `toggle` |

### Stimulus Controllers

| Controller | File | Responsibility |
|-----------|------|---------------|
| `form_reset_controller` | `form_reset_controller.js` | Clears form inputs after successful Turbo Stream response |
| `confirmation_controller` | `confirmation_controller.js` | Shows/hides deletion confirmation prompt |
| `task_completion_controller` | `task_completion_controller.js` | Toggles strikethrough styling on completion |
| `progress_bar_controller` | `progress_bar_controller.js` | Shows/hides navigation progress bar during Turbo Drive |
| `notification_controller` | `notification_controller.js` | Displays and auto-dismisses error/success notifications |
| `filter_controller` | `filter_controller.js` | Persists filter/sort selections in session storage |

### ActionCable Channels

| Channel | Purpose | Subscribers |
|---------|---------|-------------|
| `TaskListChannel` | Broadcasts task CRUD events for a specific task list | All users viewing that task list |

### Turbo Frame Identifiers

| Frame ID | Location | Purpose |
|----------|----------|---------|
| `task_list_{id}` | Task list item | Inline editing of task list name |
| `task_{id}` | Task item | Inline editing of task details |
| `tasks_container` | Task list show page | Filtered/sorted task display |
| `new_task_form` | Task list show page | Task creation form |

### API Endpoints

| Method | Path | Controller#Action | Response Format |
|--------|------|-------------------|-----------------|
| GET | `/signup` | `registrations#new` | HTML |
| POST | `/signup` | `registrations#create` | Turbo Drive redirect |
| GET | `/login` | `sessions#new` | HTML |
| POST | `/login` | `sessions#create` | Turbo Drive redirect |
| DELETE | `/logout` | `sessions#destroy` | Turbo Drive redirect |
| GET | `/task_lists` | `task_lists#index` | HTML (dashboard) |
| POST | `/task_lists` | `task_lists#create` | Turbo Stream |
| GET | `/task_lists/:id/edit` | `task_lists#edit` | Turbo Frame |
| PATCH | `/task_lists/:id` | `task_lists#update` | Turbo Frame / Turbo Stream |
| DELETE | `/task_lists/:id` | `task_lists#destroy` | Turbo Stream |
| POST | `/task_lists/:id/tasks` | `tasks#create` | Turbo Stream |
| GET | `/tasks/:id/edit` | `tasks#edit` | Turbo Frame |
| PATCH | `/tasks/:id` | `tasks#update` | Turbo Frame / Turbo Stream |
| DELETE | `/tasks/:id` | `tasks#destroy` | Turbo Stream |
| PATCH | `/tasks/:id/toggle` | `tasks#toggle` | Turbo Stream |
| GET | `/task_lists/:id/tasks` | `tasks#index` | Turbo Frame (filtered) |

## Data Models

### Entity Relationship Diagram

```mermaid
erDiagram
    User ||--o{ TaskList : "has many"
    TaskList ||--o{ Task : "has many"

    User {
        bigint id PK
        string email UK
        string password_digest
        datetime created_at
        datetime updated_at
    }

    TaskList {
        bigint id PK
        bigint user_id FK
        string name
        datetime created_at
        datetime updated_at
    }

    Task {
        bigint id PK
        bigint task_list_id FK
        string title
        text description
        date due_date
        integer priority
        boolean completed
        datetime completed_at
        datetime created_at
        datetime updated_at
    }
```

### Model Validations

**User**
- `email`: presence, uniqueness (case-insensitive), format validation
- `password`: minimum 8 characters (on create/update when changing)
- `has_secure_password`

**TaskList**
- `name`: presence
- `user_id`: presence
- `dependent: :destroy` on tasks association

**Task**
- `title`: presence
- `task_list_id`: presence
- `priority`: inclusion in `[0, 1, 2]` (low, medium, high)
- `completed`: defaults to `false`

### Priority Enum

```ruby
enum priority: { low: 0, medium: 1, high: 2 }
```


## Correctness Properties

*A property is a characteristic or behavior that should hold true across all valid executions of a system — essentially, a formal statement about what the system should do. Properties serve as the bridge between human-readable specifications and machine-verifiable correctness guarantees.*

### Property 1: Registration validation

*For any* email and password combination, user registration SHALL succeed if and only if the password is at least 8 characters long and the email is properly formatted. Passwords shorter than 8 characters SHALL always be rejected.

**Validates: Requirements 1.1, 1.3**

### Property 2: Email uniqueness

*For any* email address, if a User already exists with that email, attempting to register a new User with the same email (case-insensitive) SHALL be rejected with a uniqueness error.

**Validates: Requirements 1.2**

### Property 3: Authentication correctness

*For any* credential pair submitted to login, authentication SHALL succeed if and only if the email matches an existing User and the password matches that User's stored password. For any invalid credential pair, the error message SHALL be identical regardless of whether the email or password was incorrect.

**Validates: Requirements 2.1, 2.2**

### Property 4: Task list name validation

*For any* string, creating or updating a Task_List SHALL succeed if and only if the name is non-blank (not empty and not composed entirely of whitespace).

**Validates: Requirements 3.1, 3.5**

### Property 5: Task list update preserves ownership

*For any* Task_List and any valid new name, updating the Task_List name SHALL persist the new name while preserving the user association and all existing tasks.

**Validates: Requirements 3.3**

### Property 6: Cascade deletion integrity

*For any* Task_List containing N tasks, deleting the Task_List SHALL remove exactly the Task_List and all N associated Tasks from the database, leaving no orphaned records.

**Validates: Requirements 3.4**

### Property 7: Task attribute validation

*For any* combination of task attributes, task creation or update SHALL succeed if and only if the title is non-blank and the priority is one of [low, medium, high]. Optional fields (description, due_date) SHALL be accepted when nil or when containing valid values.

**Validates: Requirements 4.1, 4.2, 4.4, 5.2, 5.4**

### Property 8: Toggle completion is an involution

*For any* Task, toggling completion SHALL flip the `completed` status from its current value. Toggling twice SHALL return the Task to its original completion state (involution property).

**Validates: Requirements 6.1**

### Property 9: Completion count invariant

*For any* Task_List with tasks in various completion states, the reported completion count SHALL equal the exact number of tasks where `completed == true`.

**Validates: Requirements 6.3**

### Property 10: Filter correctness

*For any* set of tasks in a Task_List and any filter option (all, active, completed), the filtered result SHALL contain exactly the tasks matching that filter: "all" returns every task, "active" returns only tasks where `completed == false`, "completed" returns only tasks where `completed == true`.

**Validates: Requirements 10.1**

### Property 11: Sort correctness

*For any* set of tasks in a Task_List and any sort option (due_date, priority, created_at), the sorted result SHALL be ordered according to that field in the expected direction (ascending for due_date, descending for priority, descending for created_at).

**Validates: Requirements 10.2**

## Error Handling

### Validation Errors

| Context | Behavior | Delivery |
|---------|----------|----------|
| Registration form | Display field-specific errors (email taken, password too short) | Turbo Drive re-render with error messages |
| Login form | Display generic "Invalid email or password" message | Turbo Drive re-render |
| Task list form | Display "Name can't be blank" within Turbo Frame | Turbo Frame response (422 status) |
| Task form | Display field-specific validation errors within Turbo Frame | Turbo Frame response (422 status) |
| Task edit form | Re-render edit form with errors within Turbo Frame | Turbo Frame response (422 status) |

### Authorization Errors

- Accessing another user's task lists or tasks returns 404 (not 403) to avoid information leakage
- Unauthenticated requests redirect to login page via `before_action :authenticate_user!`

### Network and WebSocket Errors

- Turbo Drive navigation failures trigger a `turbo:fetch-request-error` event caught by the notification Stimulus controller
- ActionCable disconnections are handled by Turbo Streams' built-in reconnection logic
- Failed form submissions return appropriate HTTP status codes (422 for validation, 500 for server errors)

### Response Status Codes

| Status | Usage |
|--------|-------|
| 200 | Successful GET, successful Turbo Frame response |
| 302 | Redirect after successful create (non-Turbo Stream) |
| 422 | Validation failure (renders form with errors) |
| 404 | Resource not found or unauthorized access |
| 500 | Unexpected server error |

## Testing Strategy

### Testing Framework

- **RSpec** for all test types
- **FactoryBot** for test data generation
- **Faker** for random data
- **Shoulda Matchers** for model validation specs
- **rspec-property** (or **rantly** gem) for property-based testing
- **Capybara + Selenium** for system/integration tests

### Dual Testing Approach

#### Property-Based Tests

Property-based tests validate universal properties across many generated inputs. Each property test runs a minimum of 100 iterations with randomly generated data.

- Tag format: **Feature: rails-hotwire-app, Property {number}: {property_text}**
- Library: `rantly` gem for Ruby property-based testing
- Location: `spec/properties/`
- Configuration: minimum 100 trials per property

Properties to test:
- Registration validation (Property 1)
- Email uniqueness (Property 2)
- Authentication correctness (Property 3)
- Task list name validation (Property 4)
- Task list update preserves ownership (Property 5)
- Cascade deletion integrity (Property 6)
- Task attribute validation (Property 7)
- Toggle completion involution (Property 8)
- Completion count invariant (Property 9)
- Filter correctness (Property 10)
- Sort correctness (Property 11)

#### Unit Tests (Example-Based)

Unit tests cover specific examples, edge cases, and integration points:

- Model specs: specific validation scenarios, association behavior
- Controller specs: request/response cycle, Turbo Stream format verification
- Helper specs: view helper methods

#### Integration Tests

Integration tests verify Hotwire component wiring and ActionCable broadcasting:

- Turbo Drive form submissions (Requirements 1.4, 2.4)
- Turbo Stream broadcasts via ActionCable (Requirements 8.1, 8.2, 8.3)
- Stimulus controller behavior (Requirements 4.3, 6.2, 7.1, 9.2)
- WebSocket connection establishment (Requirement 8.4)

#### System Tests

End-to-end tests with Capybara verifying full user workflows:

- Registration → Login → Create list → Add task → Complete task → Delete
- Real-time updates across multiple browser sessions
- SPA-like navigation without page reloads

### Test Organization

```
spec/
├── properties/          # Property-based tests
│   ├── user_registration_spec.rb
│   ├── authentication_spec.rb
│   ├── task_list_validation_spec.rb
│   ├── task_validation_spec.rb
│   ├── task_completion_spec.rb
│   ├── task_filtering_spec.rb
│   └── task_sorting_spec.rb
├── models/              # Model unit tests
├── requests/            # Controller/request tests
├── channels/            # ActionCable channel tests
├── system/              # Full system tests with Capybara
└── support/             # Shared helpers, factories
```
