local sceneName = ...
--
local scene = require('controller.scene').new(sceneName, {
    components = {
      layers = { { bg={} }, { dummy={} }, { book02_jp={} }, { book02_en={} }, { book01_jp={} }, { book01_en={} }, { book02_jp_Banner={} }, { book02_en_Banner={} }, { book01_jp_Banner={} }, { book01_en_Banner={} }, { restoreBtn={} }, { purchaseBtn={} }, { savingTxt={} }, { savedBtn={} }, { downloadBtn={} }},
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
