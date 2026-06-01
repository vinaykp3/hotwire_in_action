import { Controller } from "@hotwired/stimulus"

// Connects to data-controller="form-reset"
// Clears form inputs after a successful Turbo Stream submission.
export default class extends Controller {
  connect() {
    this.boundReset = this.reset.bind(this)
    this.element.addEventListener("turbo:submit-end", this.boundReset)
  }

  disconnect() {
    this.element.removeEventListener("turbo:submit-end", this.boundReset)
  }

  reset(event) {
    if (event.detail.success) {
      this.element.reset()
    }
  }
}
