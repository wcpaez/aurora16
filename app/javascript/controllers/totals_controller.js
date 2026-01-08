import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = [
    "theoreticalCredits", "practicalCredits", "totalCredits",
    "theoreticalHours", "practicalHours", "totalHours"
  ]

  calculate() {
    this.updateCreditsTotal()
    this.updateHoursTotal()
  }

  updateCreditsTotal() {
    if (this.hasTotalCreditsTarget) {
      const theoretical = parseInt(this.theoreticalCreditsTarget.value) || 0
      const practical = parseInt(this.practicalCreditsTarget.value) || 0
      this.totalCreditsTarget.textContent = theoretical + practical
    }
  }

  updateHoursTotal() {
    if (this.hasTotalHoursTarget) {
      const theoretical = parseInt(this.theoreticalHoursTarget.value) || 0
      const practical = parseInt(this.practicalHoursTarget.value) || 0
      this.totalHoursTarget.textContent = theoretical + practical
    }
  }
}
