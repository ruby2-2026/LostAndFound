import { Controller } from "@hotwired/stimulus"

// 画面上部の「通知」に未読の件数を出す。数十秒ごとに確かめ、
// ブラウザーの通知が許可されていれば、新しい通知をブラウザーの通知でも知らせる
export default class extends Controller {
  static targets = [ "badge" ]
  static values = { url: String, interval: { type: Number, default: 20000 } }
  static LAST_ID_KEY = "lostAndFound.lastNotifiedId"

  connect() {
    this.check()
    this.timer = setInterval(() => this.check(), this.intervalValue)
  }

  disconnect() {
    clearInterval(this.timer)
  }

  async check() {
    try {
      const response = await fetch(this.urlValue, { headers: { Accept: "application/json" } })
      if (!response.ok) return
      const data = await response.json()
      this.showCount(data.unread_count)
      this.notify(data.latest)
    } catch {
      // 通信できないときは次の確認まで待つ
    }
  }

  showCount(count) {
    this.badgeTarget.hidden = count === 0
    this.badgeTarget.textContent = count > 99 ? "99+" : String(count)
    this.badgeTarget.setAttribute("aria-label", `未読 ${count}件`)
  }

  notify(latest) {
    if (!latest.length) return
    const key = this.constructor.LAST_ID_KEY
    const newestId = Math.max(...latest.map((n) => n.id))
    const lastId = Number(localStorage.getItem(key) || 0)
    localStorage.setItem(key, String(Math.max(newestId, lastId)))
    // 初めて確かめたときは、たまっていた分をまとめて出さない
    if (!lastId || !("Notification" in window) || Notification.permission !== "granted") return

    latest.filter((n) => n.id > lastId).reverse().forEach((n) => {
      const notification = new Notification("落とし物マッチング", { body: n.message, tag: `notification-${n.id}` })
      notification.onclick = () => {
        window.focus()
        window.Turbo ? window.Turbo.visit(n.url) : (window.location.href = n.url)
        notification.close()
      }
    })
  }
}
