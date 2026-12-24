-- Render images inline in markdown (kitty graphics protocol); text styling is render-markdown.nvim
return {
  "folke/snacks.nvim",
  opts = {
    image = {
      doc = { inline = true, max_width = 80, max_height = 40 },
    },
  },
}
