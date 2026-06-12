// rails-design-system
// Accessible modal built on the native <dialog> element. Uses showModal() for
// the built-in backdrop, focus trap, and Esc-to-close — minimal JS.
//
//   <div data-controller="modal">
//     <button data-action="modal#open">Open</button>
//     <dialog data-modal-target="dialog"
//             data-action="click->modal#backdropClose close->modal#onClose">
//       …content…
//       <button data-action="modal#close" formmethod="dialog">Close</button>
//     </dialog>
//   </div>
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["dialog"]

  open() {
    if (this.dialogTarget.open) return
    this.dialogTarget.showModal()
    document.body.style.overflow = "hidden"
  }

  close() {
    this.dialogTarget.close()
  }

  // Close when the backdrop (the dialog element itself) is clicked, not content.
  backdropClose(event) {
    if (event.target === this.dialogTarget) this.close()
  }

  onClose() {
    document.body.style.overflow = ""
  }
}
