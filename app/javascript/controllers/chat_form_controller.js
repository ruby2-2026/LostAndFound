import { Controller } from "@hotwired/stimulus"

// チャットの入力欄で Enter を押したら送信する（Shift + Enter は改行）。
// 日本語入力で変換を確定する Enter では送信しない。
export default class extends Controller {
  static targets = [ "input" ]

  // Safari（iPhone・Mac）は、変換を確定した Enter を compositionend のすぐ後に
  // isComposing が false の keydown として送ってくるので、その直後の Enter は無視する
  static COMPOSITION_GRACE_MS = 100

  connect() {
    this.submitting = false
    this.compositionEndedAt = -Infinity
  }

  compositionEnd(event) {
    this.compositionEndedAt = event.timeStamp
  }

  keydown(event) {
    if (event.key !== "Enter" || event.shiftKey || event.isComposing || event.keyCode === 229) return
    if (event.timeStamp - this.compositionEndedAt < this.constructor.COMPOSITION_GRACE_MS) return

    event.preventDefault()
    // Enter を素早く2回押しても、同じメッセージが2回送られないようにする
    if (this.submitting || this.inputTarget.value.trim() === "") return

    this.submitting = true
    this.element.requestSubmit()
  }

  // 送れたら入力欄を空にする（画面は開き直さないので、スクロール位置とキーボードはそのまま）。
  // 送信に失敗した（入力エラーなど）ときも、もう一度送れるように戻す
  submitEnd(event) {
    this.submitting = false
    if (event.detail.success) this.inputTarget.value = ""
  }
}
