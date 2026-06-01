# Requirements Document

## Introduction

A task management application built with Ruby on Rails and Hotwire. The application allows users to create, organize, and manage tasks with real-time updates powered by Turbo Streams, inline editing via Turbo Frames, SPA-like navigation through Turbo Drive, and interactive UI behaviors using Stimulus controllers. Users can sign up, create task lists, add tasks, mark them complete, and see changes reflected in real-time without full page reloads.

## Glossary

- **Application**: The Rails task management web application
- **User**: An authenticated person interacting with the Application
- **Task**: A unit of work with a title, description, status, and due date
- **Task_List**: A named collection of Tasks belonging to a User
- **Turbo_Drive**: Hotwire component that intercepts link clicks and form submissions to perform navigation without full page reloads
- **Turbo_Frame**: Hotwire component that decomposes pages into independently updatable sections
- **Turbo_Stream**: Hotwire component that delivers real-time partial page updates over WebSocket via ActionCable
- **Stimulus_Controller**: A lightweight JavaScript controller that adds behavior to HTML elements
- **Session**: An authenticated connection between a User and the Application

## Requirements

### Requirement 1: User Registration

**User Story:** As a visitor, I want to create an account, so that I can manage my personal tasks.

#### Acceptance Criteria

1. WHEN a visitor submits a valid registration form with email and password, THE Application SHALL create a new User account and establish a Session
2. WHEN a visitor submits a registration form with an email that already exists, THE Application SHALL display an error message indicating the email is taken
3. WHEN a visitor submits a registration form with a password shorter than 8 characters, THE Application SHALL display a validation error and reject the submission
4. THE Application SHALL use Turbo_Drive to handle registration form submission without a full page reload

### Requirement 2: User Authentication

**User Story:** As a registered user, I want to sign in and out, so that I can securely access my tasks.

#### Acceptance Criteria

1. WHEN a User submits valid credentials on the login form, THE Application SHALL authenticate the User and redirect to the task dashboard
2. WHEN a User submits invalid credentials, THE Application SHALL display an error message without revealing which field is incorrect
3. WHEN a User clicks the sign-out link, THE Application SHALL destroy the Session and redirect to the login page
4. THE Application SHALL use Turbo_Drive to handle login form submission without a full page reload

### Requirement 3: Task List Management

**User Story:** As a user, I want to create and manage task lists, so that I can organize my tasks into categories.

#### Acceptance Criteria

1. WHEN a User submits a new task list form with a valid name, THE Application SHALL create the Task_List and append it to the displayed lists using Turbo_Stream
2. WHEN a User clicks the edit button on a Task_List, THE Application SHALL render an inline edit form within a Turbo_Frame
3. WHEN a User submits an updated Task_List name, THE Application SHALL update the Task_List and replace the Turbo_Frame content with the updated name
4. WHEN a User deletes a Task_List, THE Application SHALL remove the Task_List and all associated Tasks, and remove the element from the page using Turbo_Stream
5. IF a User submits a Task_List form with a blank name, THEN THE Application SHALL display a validation error within the Turbo_Frame

### Requirement 4: Task Creation

**User Story:** As a user, I want to add tasks to my lists, so that I can track work items.

#### Acceptance Criteria

1. WHEN a User submits a new task form with a title, THE Application SHALL create the Task and append it to the task list using Turbo_Stream
2. THE Application SHALL allow a Task to have a title (required), description (optional), due date (optional), and priority level (low, medium, high)
3. WHEN a User creates a Task, THE Application SHALL clear the form inputs using a Stimulus_Controller
4. IF a User submits a task form with a blank title, THEN THE Application SHALL display a validation error within the Turbo_Frame

### Requirement 5: Task Inline Editing

**User Story:** As a user, I want to edit tasks inline without navigating away, so that I can quickly update task details.

#### Acceptance Criteria

1. WHEN a User clicks the edit button on a Task, THE Application SHALL replace the task display with an edit form inside a Turbo_Frame
2. WHEN a User submits the edit form with valid data, THE Application SHALL update the Task and replace the Turbo_Frame content with the updated task display
3. WHEN a User clicks cancel on the edit form, THE Application SHALL restore the original task display within the Turbo_Frame
4. IF a User submits an edit form with invalid data, THEN THE Application SHALL re-render the edit form with validation errors inside the Turbo_Frame

### Requirement 6: Task Completion

**User Story:** As a user, I want to mark tasks as complete, so that I can track my progress.

#### Acceptance Criteria

1. WHEN a User clicks the completion checkbox on a Task, THE Application SHALL toggle the Task status between complete and incomplete using Turbo_Stream
2. WHEN a Task is marked complete, THE Application SHALL apply a visual distinction (strikethrough styling) to the task title using a Stimulus_Controller
3. THE Application SHALL update the task completion count on the Task_List in real-time using Turbo_Stream

### Requirement 7: Task Deletion

**User Story:** As a user, I want to delete tasks, so that I can remove items no longer needed.

#### Acceptance Criteria

1. WHEN a User clicks the delete button on a Task, THE Application SHALL display a confirmation prompt using a Stimulus_Controller
2. WHEN a User confirms deletion, THE Application SHALL remove the Task and remove the element from the page using Turbo_Stream
3. WHEN a User cancels deletion, THE Application SHALL dismiss the confirmation prompt and retain the Task

### Requirement 8: Real-Time Updates via WebSocket

**User Story:** As a user, I want to see task changes in real-time, so that I stay up to date when viewing tasks across multiple browser tabs.

#### Acceptance Criteria

1. WHEN a Task is created in a Task_List, THE Application SHALL broadcast a Turbo_Stream append action to all subscribers of that Task_List channel
2. WHEN a Task is updated, THE Application SHALL broadcast a Turbo_Stream replace action to all subscribers of that Task_List channel
3. WHEN a Task is deleted, THE Application SHALL broadcast a Turbo_Stream remove action to all subscribers of that Task_List channel
4. THE Application SHALL use ActionCable to establish WebSocket connections for Turbo_Stream broadcasts

### Requirement 9: SPA-Like Navigation

**User Story:** As a user, I want smooth page transitions without full reloads, so that the application feels fast and responsive.

#### Acceptance Criteria

1. THE Application SHALL use Turbo_Drive to intercept all internal link clicks and perform navigation without full page reloads
2. THE Application SHALL display a progress bar during Turbo_Drive navigation using a Stimulus_Controller
3. WHEN Turbo_Drive navigation fails due to a network error, THE Application SHALL display an error notification to the User

### Requirement 10: Task Filtering and Sorting

**User Story:** As a user, I want to filter and sort my tasks, so that I can focus on what matters most.

#### Acceptance Criteria

1. WHEN a User selects a filter option (all, active, completed), THE Application SHALL update the displayed tasks within a Turbo_Frame without a full page reload
2. WHEN a User selects a sort option (due date, priority, creation date), THE Application SHALL re-order the displayed tasks within a Turbo_Frame
3. THE Application SHALL preserve the selected filter and sort options during the User Session
