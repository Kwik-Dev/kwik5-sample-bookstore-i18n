-- The bookstore model for a **language-versioned** store: each book exists in
-- two languages, and the reader picks one in the purchase dialog before the
-- assets for that version are downloaded.
--
-- Differences from kwik5-sample-bookstore (one version per book):
--   * books name their versions: versions = { "en", "jp" }. The storefront then
--     looks up `sceneGroup[<book>_<lang>]` (e.g. book01_en) instead of `<book>Icon`,
--     and requests `<URL><book><lang>/assets.json` (bookshop/book01en/).
--   * LIBRARY_PAGES / DIALOG_PAGES are per language, so each language gets its own
--     page module and PSD (libraryEn.psd / libraryJP.psd, dialogEn / dialogJP).
--   * titles/descriptions carry an entry per language.
--
-- components/bookstore/index.lua is the plugin's own example config and writes its
-- URL, TOC and books onto this shared model when it is required, so it is loaded
-- first and the values below are the last write.
local M = {}
--
require("components.bookstore.index")
local pageCommand = require("kwiksher.kwik").pageCommand
local model = require("kwiksher.kwik").model
--
model.debug = false
-- fetched as <URL><book><version>/assets.json at startup; a string is required by
-- this plugin version (downloadManager.init() concatenates it).
model.URL = "http://localhost:8080/bookshop/"
----------
model.TOC = "bookTOC"
model.LIBRARY_PAGES = {
  en = "components.libraryEn",
  jp = "components.libraryJP",
  [""] = "components.libraryEn",
}
model.DIALOG_PAGES = {
  en = "components.dialogEn",
  jp = "components.dialogJP",
  [""] = "components.dialogEn",
}
--
model.name = "catalog01"
--
model.books = {
  book01 = {
    name = "book01",
    versions = { "en", "jp" },
    titles = { en = "Book 01", jp = "ブック 01", [""] = "Book 01" },
    descriptions = { en = "The free book", jp = "無料の本", [""] = "The free book" },
    isFree = true,
    isOnlineImg = true,
    isDownloadable = true,
    image = "App/book01en/assets/images/page1/bg.png",
    productNames = { apple = "book01", google = "book01", amazon = "book01" }
  },
  book02 = {
    name = "book02",
    versions = { "en", "jp" },
    titles = { en = "Book 02", jp = "ブック 02", [""] = "Book 02" },
    descriptions = { en = "The paid book", jp = "有料の本", [""] = "The paid book" },
    isFree = false,
    isOnlineImg = true,
    isDownloadable = true,
    image = "App/book02en/assets/images/page1/bg.png",
    productNames = { apple = "book02", google = "book02", amazon = "book02" }
  }
}
--
model.purchaseAlertMessages = { en = "Your purchase was successful", jp = "購入が完了しました", [""] = "Your purchase was successful" }
model.restoreAlertMessages = { en = "Your items are being restored", jp = "購入履歴を復元しています", [""] = "Your items are being restored" }
model.downloadErrorMessages = { en = "Check network alive to download the content", jp = "ダウンロードするにはネットワーク接続を確認してください", [""] = "Check network alive to download the content" }
model.descriptions = { en = "Kwik 5 bookstore sample (i18n)", jp = "Kwik 5 書店サンプル", [""] = "Kwik 5 bookstore sample (i18n)" }
model.titles = { en = "Library", jp = "本棚", [""] = "Library" }

--
model.gotoSceneEffect = "slideRight"
model.showOverlayEffect = "slideBottom"

--
M.new = function()
  return pageCommand.newBookstore(model)
end
--
M.model = model
--
return M
