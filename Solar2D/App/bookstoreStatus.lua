-- Book status for the library page.
--
-- The store itself (components/bookstore/**) belongs to the plugin and ships as
-- Lua bytecode in lua_modules/, so its view helpers cannot be edited in a
-- project. This module is project glue, built from the same three calls its
-- state machine makes (components/bookstore/smc/bookstoreFSM.lua:87-127 and
-- view/thumbnailUtil.lua:70-82):
--
--   purchased  IAP.getInventoryValue("unlock_" .. book.name)  (isFree counts)
--   downloaded downloadManager.hasDownloaded(book, version)   -- <book><ver>/copyright.txt
--   update     downloadManager.isUpdateAvailable(book, version)
--
-- It draws nothing: the library page owns its look. `statusLine()` fills a text
-- layer of the page (this sample's `statusTxt`), `pending()` answers "what still has
-- to be fetched".
--
-- Wiring used by this sample (components/library/page/bookstore.lua):
--
--   status.init(project.model, props.lang)
--   UI.sceneGroup.statusTxt.text = status.statusLine()    -- a page layer, so it renders

local M = {}

local downloadManager = require("components.bookstore.controller.downloadManager")
local IAP             = require("components.bookstore.controller.IAP")

local WORDS = {
  saved  = { en = "saved",  jp = "保存済" },
  update = { en = "update", jp = "更新" },
  get    = { en = "get",    jp = "取得" },
  buy    = { en = "buy",    jp = "購入" },
}

local state = { model = nil, lang = "", busy = false }

local function pick(tbl, lang)
  return (tbl and (tbl[lang] or tbl.en or tbl[""])) or ""
end

-- statusOf(book, version) -> "saved" | "update" | "get" | "buy"
function M.statusOf(book, version)
  local purchased = book.isFree or IAP.getInventoryValue("unlock_" .. book.name) == true
  local downloaded = (book.isDownloadable == false) or downloadManager.hasDownloaded(book, version)
  if downloaded then
    return downloadManager.isUpdateAvailable(book, version) and "update" or "saved"
  end
  return purchased and "get" or "buy"
end

-- targets() -> { {book, version, label}, … }, one per book (or per version)
local function targets(model)
  local out = {}
  for _, book in pairs(model.books) do
    if book.versions and #book.versions > 0 then
      for _, version in ipairs(book.versions) do
        out[#out + 1] = { book = book, version = version, label = book.name .. " " .. version }
      end
    else
      out[#out + 1] = { book = book, version = "", label = book.name }
    end
  end
  table.sort(out, function(a, b) return a.label < b.label end)
  return out
end

function M.init(model, lang)
  state.model, state.lang = model, lang or ""
end

-- statusLine() -> "bookFree: saved   bookOne: buy"
function M.statusLine()
  if not state.model then return "" end
  local parts = {}
  for _, target in ipairs(targets(state.model)) do
    local kind = M.statusOf(target.book, target.version)
    parts[#parts + 1] = target.label .. ": " .. pick(WORDS[kind], state.lang)
  end
  return table.concat(parts, "   ")
end

-- pending() -> the books that are paid for, downloadable and not on the device yet
function M.pending()
  local out = {}
  if not state.model then return out end
  for _, target in ipairs(targets(state.model)) do
    local book, version = target.book, target.version
    local purchased = book.isFree or IAP.getInventoryValue("unlock_" .. book.name) == true
    if purchased and book.isDownloadable and not downloadManager.hasDownloaded(book, version) then
      out[#out + 1] = { book = book, version = version }
    end
  end
  return out
end

-- downloadAll is NOT shipped, and the reason is in the plugin, not in this file.
--
-- The route exists: getInstance() returns the live state machine, and
-- `smc:clickImage(book)` -> `DialogMap.BookPurchased:startDownload(book, version)`
-- are legal transitions (verified: the dialog opens, reaches DialogMap.BookPurchased,
-- and startDownload runs). Two defects in plugin 20261210-1115 then stop it:
--
--   1. NetworkMap.Downloading:Entry calls `ctxt:startDownload()` with no argument,
--      while the store's startDownload needs a book — the console prints
--      "Error smc:startDownload id is null" plus a traceback on every download.
--   2. the download bookkeeping reports nothing to fetch: the first call logs
--      "startDownload  downloadable_<book>.json 0", so no zip is requested, no
--      copyright.txt is written and hasDownloaded() stays false.
--
-- Fixing either belongs in kwik5-plugin (smc/bookstore_sm.lua, controller/
-- downloadManager.lua — the module is bytecode in an installed project), together
-- with the queue the plugin already stubs (`isDownloadQueue()` / `onDownloadQueue`).
-- Until then the supported path is the reader pressing Download in the dialog, one
-- book at a time.


return M
