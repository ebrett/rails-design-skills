// rails-design-system
// Dropdown menu. Toggles a panel, closes on outside-click and Esc, manages
// aria-expanded. Keep the trigger and panel inside the controller element.
//
//   <div data-controller="dropdown" class="relative">
//     <button data-action="dropdown#toggle" data-dropdown-target="trigger"
//             aria-haspopup="true" aria-expanded="false">Menu</button>
//     <div data-dropdown-target="menu" class="hidden …" role="menu">…</div>
//   </div>
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["trigger", "menu"]

  connect() {
    this.close = this.close.bind(this)
    this.onKey = this.onKey.bind(this)
  }

  disconnect() {
    this.#teardown()
  }

  toggle(event) {
    event.stopPropagation()
    this.menuTarget.classList.contains("hidden") ? this.open() : this.close()
  }

  open() {
    this.menuTarget.classList.remove("hidden")
    if (this.hasTriggerTarget) this.triggerTarget.setAttribute("aria-expanded", "true")
    document.addEventListener("click", this.close)
    document.addEventListener("keydown", this.onKey)
  }

  close() {
    this.menuTarget.classList.add("hidden")
    if (this.hasTriggerTarget) this.triggerTarget.setAttribute("aria-expanded", "false")
    this.#teardown()
  }

  onKey(event) {
    if (event.key === "Escape") this.close()
  }

  #teardown() {
    document.removeEventListener("click", this.close)
    document.removeEventListener("keydown", this.onKey)
  }
}
