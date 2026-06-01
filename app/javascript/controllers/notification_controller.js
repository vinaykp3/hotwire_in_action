import { Controller } from "@hotwired/stimulus"

// Connects to data-controller="notification"
// Displays error notifications on Turbo fetch errors and auto-dismisses after 5 seconds.
export default class extends Controller {
  static targets = ["container", "message"]

  connect() {
    this.boundShowError = this.showError.bind(this)
    document.addEventListener("turbo:fetch-request-error", this.boundShowError)
  }

  disconnect() {
    document.removeEventListener("turbo:fetch-request-error", this.boundShowError)
    this.clearAutoDismiss()
  }

  showError(event) {
    this.show("A network error occurred. Please try again.")
  }

  show(text) {
    if (this.hasMessageTarget) {
      this.messageTarget.textContent = text
    }
    if (this.hasContainerTarget) {
      this.containerTarget.classList.add("visible")
    }
    this.scheduleAutoDismiss()
  }

  hide() {
    if (this.hasContainerTarget) {
      this.containerTarget.classList.remove("visible")
    }
    this.clearAutoDismiss()
  }

  scheduleAutoDismiss() {
    this.clearAutoDismiss()
    this.dismissTimer = setTimeout(() => {
      this.hide()
    }, 5000)
  }

  clearAutoDismiss() {
    if (this.dismissTimer) {
      clearTimeout(this.dismissTimer)
      this.dismissTimer = null
    }
  }
}
