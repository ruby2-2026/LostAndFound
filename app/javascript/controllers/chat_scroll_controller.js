import { Controller } from "@hotwired/stimulus"

// チャットを開いたときと、新しいメッセージが届いたときに、いちばん新しいメッセージまでスクロールする
export default class extends Controller {
  connect() {
    this.scrollToLatest()
    this.observer = new MutationObserver(() => this.scrollToLatest("smooth"))
    this.observer.observe(this.element, { childList: true })
  }

  disconnect() {
    this.observer?.disconnect()
  }

  // 入力欄があれば入力欄まで（そのすぐ上に最新のメッセージが見える）、なければ最新のメッセージまで
  scrollToLatest(behavior = "auto") {
    const target = document.getElementById("chat_form") || this.element.lastElementChild
    target?.scrollIntoView({ block: "end", behavior })
  }
}
