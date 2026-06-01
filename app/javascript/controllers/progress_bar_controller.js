import { Controller } from "@hotwired/stimulus"

// Connects to data-controller="progress-bar"
// Shows/hides a progress bar during Turbo Drive navigation.
export default class extends Controller {
  static targets = ["bar"]

  connect() {
    this.boundShow = this.show.bind(this)
    this.boundHide = this.hide.bind(this)

    document.addEventListener("turbo:before-fetch-request", this.boundShow)
    document.addEventListener("turbo:before-fetch-response", this.boundHide)
    document.addEventListener("turbo:load", this.boundHide)
  }

  disconnect() {
    document.removeEventListener("turbo:before-fetch-request", this.boundShow)
    document.removeEventListener("turbo:before-fetch-response", this.boundHide)
    document.removeEventListener("turbo:load", this.boundHide)
  }

  show() {
    if (this.hasBarTarget) {
      this.barTarget.classList.add("visible")
    }
  }

  hide() {
    if (this.hasBarTarget) {
      this.barTarget.classList.remove("visible")
    }
  }
}
