import { Controller } from "@hotwired/stimulus"

// 区分・種類・並び順などを変えた瞬間に、検索フォームを送信する
export default class extends Controller {
  submit() {
    this.element.requestSubmit()
  }
}
