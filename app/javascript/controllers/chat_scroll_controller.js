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

  scrollToLatest(behavior = "auto") {
    this.element.lastElementChild?.scrollIntoView({ block: "nearest", behavior })
  }
}
