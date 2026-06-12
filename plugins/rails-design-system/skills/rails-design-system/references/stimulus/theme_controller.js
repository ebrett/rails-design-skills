// rails-design-system
// Theme toggle. Reads/writes localStorage["rds-theme"] and toggles the .dark
// class on <html>. Pairs with the boot script in the layout <head>, which
// applies the saved preference before paint to avoid a flash.
//
//   <div data-controller="theme">
//     <button data-action="theme#toggle" data-theme-target="button">…</button>
//   </div>
import { Controller } from "@hotwired/stimulus"

const KEY = "rds-theme"

export default class extends Controller {
  static targets = ["button"]

  connect() {
    this.#sync()
  }

  toggle() {
    const next = this.#isDark() ? "light" : "dark"
    localStorage.setItem(KEY, next)
    document.documentElement.classList.toggle("dark", next === "dark")
    this.#sync()
  }

  #isDark() {
    return document.documentElement.classList.contains("dark")
  }

  #sync() {
    if (!this.hasButtonTarget) return
    const dark = this.#isDark()
    this.buttonTarget.setAttribute("aria-pressed", String(dark))
    this.buttonTarget.dataset.themeState = dark ? "dark" : "light"
  }
}
