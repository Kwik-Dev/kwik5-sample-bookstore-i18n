local sceneName = ...
--
local scene = require('controller.scene').new(sceneName, {
    components = {
      layers = { { bg={} }, { hideOverlayBtn={} }, { purchaseBtn={} }, { savingTxt={} }, { savedBtn={} }, { downloadBtn={} }, { defaultIcon={} }, { book02Icon={} }, { book01Icon={} }, { book02_jp={} }, { book02_en={} }, { book01_jp={} }, { book01_en={} }, { infoTxt={} }, { version_jp={} }, { version_en={} }, { saved_jp={} }, { saved_en={} }},
      audios = { },
      groups = { },
      timers = { },
      variables = { },
      page = { "bookstore" }
    },
    commands = { },
    onInit = function(scene) print("onInit") end
})
--
return scene
