data:extend({
  {
    type = "selection-tool",
    name = "salvo-artillery-tool",

    icon = "__base__/graphics/icons/artillery-targeting-remote.png",
    icon_size = 64,

    flags = {"only-in-cursor", "spawnable"},
    stack_size = 1,

    --  Factorio 2.0
    select = {
      mode = {"any-entity"},
      cursor_box_type = "entity",
      border_color = {r = 1, g = 0, b = 0},   
    },

    alt_select = {
      mode = {"any-entity"},
      cursor_box_type = "entity",
      border_color = {r = 0, g = 1, b = 0},   
    }
  },
{
    type = "custom-input",
    name = "give-salvo-tool",
    key_sequence = "CONTROL + R"
}
})
