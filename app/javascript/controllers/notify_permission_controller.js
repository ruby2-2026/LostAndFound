import { Controller } from "@hotwired/stimulus"

// 「このブラウザーの通知をオンにする」ボタン。ブラウザーの通知の許可を求める
export default class extends Controller {
  static targets = [ "button", "status" ]

  connect() {
    this.render()
  }

  async request() {
    await Notification.requestPermission()
    this.render()
  }

  render() {
    if (!("Notification" in window)) {
      this.statusTarget.textContent = "このブラウザーは通知に対応していません。iPhone はホーム画面に追加すると使えることがあります。画面上部の「通知」で確認してください。"
      return
    }
    const permission = Notification.permission
    this.buttonTarget.hidden = permission !== "default"
    this.statusTarget.textContent = {
      granted: "このブラウザーの通知はオンです。このサイトを開いている間、新しい通知が届くとお知らせします。",
      denied: "このブラウザーの通知はブロックされています。ブラウザーの設定から許可できます。",
      default: ""
    }[permission]
  }
}
