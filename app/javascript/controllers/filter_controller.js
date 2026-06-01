import { Controller } from "@hotwired/stimulus"

// Connects to data-controller="filter"
// Persists filter/sort selections in sessionStorage and submits as Turbo Frame requests.
export default class extends Controller {
  static targets = ["filterButton", "sortSelect"]
  static values = { url: String }

  connect() {
    this.restoreSelections()
  }

  filter(event) {
    const value = event.currentTarget.dataset.filterValue
    sessionStorage.setItem("taskFilter", value)
    this.highlightActiveFilter(value)
    this.submitFilterRequest()
  }

  sort(event) {
    const value = event.currentTarget.value
    sessionStorage.setItem("taskSort", value)
    this.submitFilterRequest()
  }

  restoreSelections() {
    const savedFilter = sessionStorage.getItem("taskFilter")
    const savedSort = sessionStorage.getItem("taskSort")

    if (savedFilter) {
      this.highlightActiveFilter(savedFilter)
    }

    if (savedSort && this.hasSortSelectTarget) {
      this.sortSelectTarget.value = savedSort
    }

    if (savedFilter || savedSort) {
      this.submitFilterRequest()
    }
  }

  highlightActiveFilter(activeValue) {
    this.filterButtonTargets.forEach((button) => {
      button.classList.toggle("active", button.dataset.filterValue === activeValue)
    })
  }

  submitFilterRequest() {
    const filter = sessionStorage.getItem("taskFilter") || "all"
    const sort = sessionStorage.getItem("taskSort") || "created_at"
    const url = this.urlValue

    if (!url) return

    const params = new URLSearchParams({ filter, sort })
    const frameUrl = `${url}?${params.toString()}`

    const frame = document.querySelector("turbo-frame#tasks_container")
    if (frame) {
      frame.src = frameUrl
    }
  }
}
