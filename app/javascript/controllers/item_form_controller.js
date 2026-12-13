import { Controller } from "@hotwired/stimulus"

// 「拾いました」のときだけ、保管場所の入力欄を表示する
export default class extends Controller {
  static targets = [ "storagePlace" ]

  connect() {
    this.toggleStoragePlace()
  }

  toggleStoragePlace() {
    const selectedKind = this.element.querySelector('input[name$="[kind]"]:checked')?.value
    const showStoragePlace = selectedKind === "found"
    this.storagePlaceTarget.hidden = !showStoragePlace

    if (!showStoragePlace) {
      this.storagePlaceTarget.querySelector("input").value = ""
    }
  }
}
