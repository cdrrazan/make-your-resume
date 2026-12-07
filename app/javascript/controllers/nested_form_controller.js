import { Controller } from "@hotwired/stimulus"

/**
 * Adds and removes rows of a Rails nested-attributes form (educations,
 * experiences, projects), replacing the old Cocoon/jQuery behaviour.
 *
 * Markup:
 *   <div data-controller="nested-form" data-nested-form-placeholder-value="NEW_EDUCATION">
 *     <div data-nested-form-target="container">
 *       <div data-nested-form-item data-new-record="false">…<input name="…[_destroy]">…</div>
 *     </div>
 *     <template data-nested-form-target="template">…NEW_EDUCATION…</template>
 *     <button data-action="nested-form#add">Add</button>
 *   </div>
 *
 * Each row's remove button calls `nested-form#remove`.
 */
export default class extends Controller {
  static targets = ["container", "template"]
  static values = { placeholder: String }

  /**
   * Appends a new row from the template, giving it a unique child index so
   * Rails treats it as a new record.
   * @param {Event} event
   */
  add(event) {
    event.preventDefault()
    const index = `${Date.now()}${Math.floor(Math.random() * 1000)}`
    const html = this.templateTarget.innerHTML.replaceAll(this.placeholderValue, index)
    this.containerTarget.insertAdjacentHTML("beforeend", html)
  }

  /**
   * Removes a row. Unsaved rows are dropped from the page; saved rows are
   * hidden and flagged with `_destroy` so Rails deletes them on submit.
   * @param {Event} event
   */
  remove(event) {
    event.preventDefault()
    const item = event.target.closest("[data-nested-form-item]")
    if (!item) return

    if (item.dataset.newRecord === "true") {
      item.remove()
    } else {
      item.hidden = true
      const destroyField = item.querySelector("input[name$='[_destroy]']")
      if (destroyField) destroyField.value = "1"
    }
  }
}
