import { Controller } from "@hotwired/stimulus"

// Connects to data-controller="task-completion"
// Toggles a "completed" CSS class based on the completed value.
export default class extends Controller {
  static values = { completed: Boolean }

  connect() {
    this.toggleCompleted()
  }

  completedValueChanged() {
    this.toggleCompleted()
  }

  toggleCompleted() {
    this.element.classList.toggle("completed", this.completedValue)
  }
}
