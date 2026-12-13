import { Controller } from "@hotwired/stimulus"

// チャットの入力欄で Enter を押したら送信する（Shift + Enter は改行）。
// 日本語入力で変換を確定する Enter では送信しない。
export default class extends Controller {
  static targets = [ "input" ]

  keydown(event) {
    if (event.key !== "Enter" || event.shiftKey || event.isComposing || event.keyCode === 229) return

    event.preventDefault()
    if (this.inputTarget.value.trim() === "") return

    this.element.requestSubmit()
  }
}
