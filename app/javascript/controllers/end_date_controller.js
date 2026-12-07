import { Controller } from "@hotwired/stimulus"

/**
 * Hides the end-date field while "currently working here" / "ongoing" is
 * ticked, and clears it so the record is saved as still running.
 *
 * Markup:
 *   <div data-controller="end-date">
 *     <div data-end-date-target="field"><input data-end-date-target="input"></div>
 *     <input type="checkbox" data-end-date-target="checkbox" data-action="end-date#toggle">
 *   </div>
 */
export default class extends Controller {
  static targets = ["field", "input", "checkbox"]

  connect() {
    this.toggle()
  }

  /** Shows or hides the end date to match the checkbox. */
  toggle() {
    const ongoing = this.checkboxTarget.checked
    this.fieldTarget.hidden = ongoing
    if (ongoing) this.inputTarget.value = ""
  }
}
