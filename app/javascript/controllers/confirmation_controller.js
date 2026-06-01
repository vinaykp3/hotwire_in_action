import { Controller } from "@hotwired/stimulus"

// Connects to data-controller="confirmation"
// Shows a browser confirm() dialog before proceeding with destructive actions.
export default class extends Controller {
  confirm(event) {
    if (!window.confirm("Are you sure?")) {
      event.preventDefault()
      event.stopImmediatePropagation()
    }
  }
}
