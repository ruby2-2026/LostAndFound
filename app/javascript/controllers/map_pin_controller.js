import { Controller } from "@hotwired/stimulus"

// 地図をクリック（タップ）した場所にピンを立て、位置（%）を隠し欄に入れる
export default class extends Controller {
  static targets = [ "area", "pin", "x", "y", "clear" ]

  connect() {
    this.render()
  }

  place(event) {
    const rect = this.areaTarget.getBoundingClientRect()
    const x = Math.min(Math.max((event.clientX - rect.left) / rect.width * 100, 0), 100)
    const y = Math.min(Math.max((event.clientY - rect.top) / rect.height * 100, 0), 100)
    this.xTarget.value = x.toFixed(2)
    this.yTarget.value = y.toFixed(2)
    this.render()
  }

  clear() {
    this.xTarget.value = ""
    this.yTarget.value = ""
    this.render()
  }

  render() {
    const x = this.xTarget.value
    const y = this.yTarget.value
    const pinned = x !== "" && y !== ""
    this.pinTarget.hidden = !pinned
    this.clearTarget.hidden = !pinned
    if (pinned) {
      this.pinTarget.style.left = x + "%"
      this.pinTarget.style.top = y + "%"
    }
  }
}
