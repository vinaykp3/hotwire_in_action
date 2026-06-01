# Implementation Plan: Rails Hotwire Task Management App

## Overview

This plan implements a task management application using Ruby on Rails 7+ with Hotwire (Turbo Drive, Turbo Frames, Turbo Streams) and Stimulus controllers. The implementation proceeds incrementally: project setup → authentication → core CRUD → real-time features → UI behaviors → filtering/sorting. Each step builds on the previous, ensuring no orphaned code.

## Tasks

- [x] 1. Project setup and configuration
  - [x] 1.1 Create Rails application with PostgreSQL and configure gems
    - Run `rails new` with MySQL adapter (`-d mysql`), skip unnecessary defaults
    - Add gems to Gemfile: `bcrypt`, `rspec-rails`, `factory_bot_rails`, `faker`, `shoulda-matchers`, `rantly`, `capybara`, `selenium-webdriver`
    - Run `bundle install` and `rails db:create`
    - Configure RSpec with `rails generate rspec:install`
    - Configure FactoryBot and Shoulda Matchers in `spec/rails_helper.rb`
    - Create `spec/properties/` directory for property-based tests
    - Configure Rantly with minimum 100 trials per property
    - _Requirements: All (project foundation)_

- [x] 2. User model and authentication
  - [x] 2.1 Create User model with has_secure_password
    - Generate User model with `email:string password_digest:string`
    - Add database index on email (unique)
    - Implement `has_secure_password` in User model
    - Add validations: email presence, uniqueness (case-insensitive), format; password minimum length 8
    - _Requirements: 1.1, 1.2, 1.3_

  - [ ]* 2.2 Write property test for registration validation
    - **Property 1: Registration validation**
    - Test that registration succeeds iff password >= 8 chars and email is properly formatted
    - Use Rantly to generate random email/password combinations
    - **Validates: Requirements 1.1, 1.3**

  - [ ]* 2.3 Write property test for email uniqueness
    - **Property 2: Email uniqueness**
    - Test that duplicate emails (case-insensitive) are always rejected
    - Use Rantly to generate random email variations
    - **Validates: Requirements 1.2**

  - [x] 2.4 Implement RegistrationsController and views
    - Create `RegistrationsController` with `new` and `create` actions
    - Create signup form view with email and password fields
    - On success: create user, establish session, redirect to task lists
    - On failure: re-render form with validation errors
    - Add route: `resource :registration, only: [:new, :create]` (or `get/post /signup`)
    - _Requirements: 1.1, 1.2, 1.3, 1.4_

  - [x] 2.5 Implement SessionsController and views
    - Create `SessionsController` with `new`, `create`, `destroy` actions
    - Create login form view with email and password fields
    - On success: authenticate user, set session, redirect to task lists
    - On failure: re-render form with generic error "Invalid email or password"
    - On destroy: clear session, redirect to login
    - Add routes: `get/post /login`, `delete /logout`
    - _Requirements: 2.1, 2.2, 2.3, 2.4_

  - [ ]* 2.6 Write property test for authentication correctness
    - **Property 3: Authentication correctness**
    - Test that authentication succeeds iff email matches existing user AND password matches
    - Test that error messages are identical regardless of which field is wrong
    - Use Rantly to generate credential pairs
    - **Validates: Requirements 2.1, 2.2**

  - [x] 2.7 Implement authentication helper and before_action
    - Create `authenticate_user!` method in `ApplicationController`
    - Add `current_user` helper method
    - Add `before_action :authenticate_user!` to protected controllers
    - Redirect unauthenticated users to login page
    - _Requirements: 2.1, 2.3_

- [x] 3. Checkpoint - Ensure authentication tests pass
  - Ensure all tests pass, ask the user if questions arise.

- [x] 4. Task list model and CRUD with Turbo Streams/Frames
  - [x] 4.1 Create TaskList model with associations
    - Generate TaskList model with `name:string user:references`
    - Add validations: name presence
    - Add `belongs_to :user` and `has_many :tasks, dependent: :destroy`
    - Add `has_many :task_lists` to User model
    - _Requirements: 3.1, 3.4_

  - [ ]* 4.2 Write property test for task list name validation
    - **Property 4: Task list name validation**
    - Test that creating/updating a TaskList succeeds iff name is non-blank
    - Use Rantly to generate various string inputs including whitespace-only
    - **Validates: Requirements 3.1, 3.5**

  - [ ]* 4.3 Write property test for task list update preserves ownership
    - **Property 5: Task list update preserves ownership**
    - Test that updating name preserves user association and all existing tasks
    - Use Rantly to generate valid names and verify associations remain intact
    - **Validates: Requirements 3.3**

  - [ ]* 4.4 Write property test for cascade deletion integrity
    - **Property 6: Cascade deletion integrity**
    - Test that deleting a TaskList removes exactly the list and all N associated tasks
    - Use Rantly to generate lists with varying numbers of tasks
    - **Validates: Requirements 3.4**

  - [x] 4.5 Implement TaskListsController with Turbo Stream responses
    - Create `TaskListsController` with `index`, `create`, `edit`, `update`, `destroy`
    - Scope all queries to `current_user.task_lists`
    - `index`: render dashboard with all task lists
    - `create`: respond with Turbo Stream append on success, Turbo Stream replace on failure
    - `edit`: respond with Turbo Frame containing edit form
    - `update`: respond with Turbo Frame replacement on success, re-render form on failure
    - `destroy`: respond with Turbo Stream remove
    - Return 404 for task lists not belonging to current user
    - _Requirements: 3.1, 3.2, 3.3, 3.4, 3.5_

  - [x] 4.6 Create TaskList views and partials
    - Create `_task_list.html.erb` partial wrapped in `turbo_frame_tag`
    - Create `_form.html.erb` partial for new/edit forms
    - Create `index.html.erb` with task list display and new list form
    - Create Turbo Stream templates: `create.turbo_stream.erb`, `destroy.turbo_stream.erb`
    - _Requirements: 3.1, 3.2, 3.3, 3.4, 3.5_

- [x] 5. Task model and CRUD with Turbo Streams/Frames
  - [x] 5.1 Create Task model with associations and validations
    - Generate Task model with `title:string description:text due_date:date priority:integer completed:boolean completed_at:datetime task_list:references`
    - Set default: `completed: false`, `priority: 0`
    - Add validations: title presence, priority inclusion in [0, 1, 2]
    - Add `enum priority: { low: 0, medium: 1, high: 2 }`
    - Add `belongs_to :task_list` and `has_many :tasks` to TaskList
    - _Requirements: 4.1, 4.2_

  - [ ]* 5.2 Write property test for task attribute validation
    - **Property 7: Task attribute validation**
    - Test that task creation/update succeeds iff title is non-blank and priority is in [low, medium, high]
    - Test that optional fields (description, due_date) accept nil or valid values
    - Use Rantly to generate various attribute combinations
    - **Validates: Requirements 4.1, 4.2, 4.4, 5.2, 5.4**

  - [x] 5.3 Implement TasksController with Turbo Stream/Frame responses
    - Create `TasksController` with `create`, `edit`, `update`, `destroy`, `toggle`, `index`
    - Nest tasks under task_lists in routes: `resources :task_lists do; resources :tasks; end`
    - Add `patch :toggle` member route on tasks
    - `create`: respond with Turbo Stream append on success, Turbo Frame re-render on failure
    - `edit`: respond with Turbo Frame containing edit form
    - `update`: respond with Turbo Frame replacement on success, re-render form on failure
    - `destroy`: respond with Turbo Stream remove
    - `toggle`: flip completed status, set/clear completed_at, respond with Turbo Stream replace
    - `index`: respond with Turbo Frame for filtered/sorted tasks
    - Authorize access through task_list ownership
    - _Requirements: 4.1, 4.4, 5.1, 5.2, 5.3, 5.4, 6.1_

  - [x] 5.4 Create Task views and partials
    - Create `_task.html.erb` partial wrapped in `turbo_frame_tag` with completion checkbox
    - Create `_form.html.erb` partial for new/edit task forms
    - Create `show.html.erb` for task list detail page with tasks container
    - Create Turbo Stream templates: `create.turbo_stream.erb`, `destroy.turbo_stream.erb`, `toggle.turbo_stream.erb`
    - Include completion count display on task list
    - _Requirements: 4.1, 5.1, 5.2, 5.3, 6.1, 6.3_

- [x] 6. Checkpoint - Ensure task CRUD tests pass
  - Ensure all tests pass, ask the user if questions arise.

- [x] 7. Task completion toggle
  - [x] 7.1 Implement toggle action and completion tracking
    - Implement `toggle` action in TasksController: flip `completed`, set/clear `completed_at`
    - Update task partial to include checkbox that submits PATCH to toggle
    - Update Turbo Stream response to replace task and update completion count
    - _Requirements: 6.1, 6.3_

  - [ ]* 7.2 Write property test for toggle completion involution
    - **Property 8: Toggle completion is an involution**
    - Test that toggling twice returns task to original completion state
    - Use Rantly to generate tasks in various states
    - **Validates: Requirements 6.1**

  - [ ]* 7.3 Write property test for completion count invariant
    - **Property 9: Completion count invariant**
    - Test that completion count equals exact number of tasks where completed == true
    - Use Rantly to generate task lists with varying completion states
    - **Validates: Requirements 6.3**

- [x] 8. Real-time broadcasting via ActionCable
  - [x] 8.1 Set up ActionCable channel for task lists
    - Create `TaskListChannel` that streams from task list-specific channel
    - Subscribe users when they view a task list page
    - Add `turbo_stream_from @task_list` to task list show view
    - _Requirements: 8.4_

  - [x] 8.2 Add broadcast callbacks to Task model
    - Add `after_create_commit`: broadcast append to task list channel
    - Add `after_update_commit`: broadcast replace to task list channel
    - Add `after_destroy_commit`: broadcast remove from task list channel
    - Use `broadcasts_to :task_list` or explicit broadcast calls with partials
    - _Requirements: 8.1, 8.2, 8.3_

  - [x] 8.3 Add broadcast for task list changes
    - Broadcast task list updates (name change, deletion) to subscribers
    - Update completion count broadcast when tasks are toggled
    - _Requirements: 8.1, 8.2, 8.3_

- [x] 9. Stimulus controllers
  - [x] 9.1 Implement form_reset_controller
    - Create `app/javascript/controllers/form_reset_controller.js`
    - Listen for `turbo:submit-end` event on the form
    - Clear all form inputs on successful submission (status 200 or redirect)
    - Connect to new task form with `data-controller="form-reset"`
    - _Requirements: 4.3_

  - [x] 9.2 Implement confirmation_controller
    - Create `app/javascript/controllers/confirmation_controller.js`
    - Show confirmation prompt when delete button is clicked
    - On confirm: allow the Turbo request to proceed
    - On cancel: dismiss prompt and retain the element
    - Connect to delete buttons with `data-controller="confirmation"`
    - _Requirements: 7.1, 7.2, 7.3_

  - [x] 9.3 Implement task_completion_controller
    - Create `app/javascript/controllers/task_completion_controller.js`
    - Apply strikethrough CSS class when task is marked complete
    - Remove strikethrough when task is marked incomplete
    - React to Turbo Stream replacements to maintain correct styling
    - Connect to task elements with `data-controller="task-completion"`
    - _Requirements: 6.2_

  - [x] 9.4 Implement progress_bar_controller
    - Create `app/javascript/controllers/progress_bar_controller.js`
    - Show progress bar on `turbo:before-fetch-request` event
    - Hide progress bar on `turbo:before-fetch-response` or `turbo:load` event
    - Style with CSS transition for smooth appearance
    - Connect to body or layout element
    - _Requirements: 9.2_

  - [x] 9.5 Implement notification_controller
    - Create `app/javascript/controllers/notification_controller.js`
    - Display error notification on `turbo:fetch-request-error` event
    - Auto-dismiss notifications after a timeout (e.g., 5 seconds)
    - Support success and error notification types
    - Connect to notification container in layout
    - _Requirements: 9.3_

  - [x] 9.6 Implement filter_controller
    - Create `app/javascript/controllers/filter_controller.js`
    - Persist selected filter and sort options in sessionStorage
    - Restore selections on page load
    - Submit filter/sort changes as Turbo Frame requests
    - Connect to filter/sort controls with `data-controller="filter"`
    - _Requirements: 10.3_

- [x] 10. Checkpoint - Ensure Stimulus and real-time tests pass
  - Ensure all tests pass, ask the user if questions arise.

- [x] 11. Task filtering and sorting
  - [x] 11.1 Implement filtering in TasksController#index
    - Accept `filter` param: "all", "active", "completed"
    - Apply scope: all returns everything, active returns `completed: false`, completed returns `completed: true`
    - Respond within `tasks_container` Turbo Frame
    - _Requirements: 10.1_

  - [x] 11.2 Implement sorting in TasksController#index
    - Accept `sort` param: "due_date", "priority", "created_at"
    - Apply ordering: due_date ascending (nulls last), priority descending, created_at descending
    - Combine with active filter
    - _Requirements: 10.2_

  - [x] 11.3 Create filter/sort UI controls
    - Add filter buttons (All, Active, Completed) to task list show page
    - Add sort dropdown (Due Date, Priority, Created) to task list show page
    - Wire controls to submit Turbo Frame requests to `tasks#index`
    - Highlight active filter/sort selection
    - _Requirements: 10.1, 10.2, 10.3_

  - [ ]* 11.4 Write property test for filter correctness
    - **Property 10: Filter correctness**
    - Test that "all" returns every task, "active" returns only incomplete, "completed" returns only complete
    - Use Rantly to generate task lists with random completion states
    - **Validates: Requirements 10.1**

  - [ ]* 11.5 Write property test for sort correctness
    - **Property 11: Sort correctness**
    - Test that results are ordered correctly for each sort option
    - Use Rantly to generate tasks with random due_dates, priorities, and created_at values
    - **Validates: Requirements 10.2**

- [x] 12. SPA navigation with Turbo Drive
  - [x] 12.1 Configure Turbo Drive and verify SPA navigation
    - Ensure `turbo-rails` gem is included and Turbo Drive is enabled globally
    - Verify all internal links use Turbo Drive (no full page reloads)
    - Add `data-turbo="false"` only to external links or file downloads if needed
    - Test navigation between login, dashboard, and task list pages
    - _Requirements: 9.1_

  - [x] 12.2 Add layout and navigation structure
    - Create application layout with navigation bar (task lists link, logout link)
    - Add notification container for Stimulus notification controller
    - Add progress bar element for Stimulus progress bar controller
    - Style with CSS for clean, responsive layout
    - _Requirements: 9.1, 9.2, 9.3_

- [x] 13. Integration and system tests
  - [ ]* 13.1 Write request specs for authentication flow
    - Test registration with valid/invalid data
    - Test login with valid/invalid credentials
    - Test logout destroys session
    - Test protected routes redirect to login
    - _Requirements: 1.1, 1.2, 1.3, 2.1, 2.2, 2.3_

  - [ ]* 13.2 Write request specs for task list CRUD
    - Test create responds with Turbo Stream
    - Test edit responds with Turbo Frame
    - Test update responds with Turbo Frame
    - Test destroy responds with Turbo Stream
    - Test authorization (404 for other user's lists)
    - _Requirements: 3.1, 3.2, 3.3, 3.4, 3.5_

  - [ ]* 13.3 Write request specs for task CRUD and toggle
    - Test create responds with Turbo Stream
    - Test edit responds with Turbo Frame
    - Test update responds with Turbo Frame
    - Test destroy responds with Turbo Stream
    - Test toggle responds with Turbo Stream
    - _Requirements: 4.1, 5.1, 5.2, 6.1, 7.2_

  - [ ]* 13.4 Write system tests for full user workflows
    - Test complete flow: signup → create list → add task → complete → delete
    - Test inline editing of task lists and tasks
    - Test filter and sort interactions
    - Test real-time updates across browser tabs (if feasible with Capybara)
    - _Requirements: All_

- [x] 14. Final checkpoint - Ensure all tests pass
  - Ensure all tests pass, ask the user if questions arise.

## Notes

- Tasks marked with `*` are optional and can be skipped for faster MVP
- Each task references specific requirements for traceability
- Checkpoints ensure incremental validation
- Property tests validate universal correctness properties using the `rantly` gem with 100+ trials
- Unit tests validate specific examples and edge cases
- The implementation uses Ruby on Rails 7+ with Hotwire (Turbo + Stimulus) throughout
- All real-time features use ActionCable with Turbo Streams broadcasting
