import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["source", "buttonText"]

  async copy() {
    const text = this.sourceTarget.value
    if (!text.trim()) return

    try {
      await navigator.clipboard.writeText(text)
    } catch (_err) {
      this.sourceTarget.classList.remove("hidden")
      this.sourceTarget.select()
      document.execCommand("copy")
      this.sourceTarget.classList.add("hidden")
    }

    const originalText = this.buttonTextTarget.textContent
    this.buttonTextTarget.textContent = "✓ コピーしました！"
    setTimeout(() => {
      this.buttonTextTarget.textContent = originalText
    }, 2000)
  }
}
