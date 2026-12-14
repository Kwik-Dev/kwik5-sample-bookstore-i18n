local _M = {}

local bookstore = require("components.bookstore.index").new()
local status = require("App.bookstoreStatus")
local project = require("App.bookstore")
--
function _M:init(UI)
end
--
function _M:create(UI)
  local sceneGroup = UI.sceneGroup
  local layers = UI.layers
  --
  --for k, v in pairs(UI.props) do print(k, v) end
  bookstore:init(sceneGroup, UI.props)
end
--
function _M:didShow(UI)
  local layers = UI.layers
  bookstore:setSceneGroup(UI.sceneGroup)
end
--
--
-- The page lifecycle calls `destroy` (componentLocalHandler:_destroy); `toDispose` is the
-- kwik4 name and is kept only so an older runtime still tears the store down.
function _M:destroy(UI)
  bookstore:destroy()
end
_M.toDispose = _M.destroy
--
return _M