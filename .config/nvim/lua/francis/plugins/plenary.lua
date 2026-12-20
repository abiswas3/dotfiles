-- Base dependencies that many plugins rely on.
-- plenary.nvim provides common Lua utility functions (async, paths, testing, etc.)
return {
    "nvim-lua/plenary.nvim",
    { import = "francis.plugins.snacks" },
}
