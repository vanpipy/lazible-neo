-- Run from the repo root: nvim --headless -u NONE -l tests/java_workspace.lua
-- Exercise the Java spec without starting JDT LS or looking for installed JDKs.
vim.opt.rtp:prepend(vim.fn.getcwd())
package.loaded["java.jdk"] = {
  runtime_java = function() end,
  runtimes = function() end,
}

local spec = require("plugins.java.jdtls")[1]
-- Model the pinned LazyVim extra's defaults before applying our override.
local cache = vim.fs.joinpath(vim.fn.stdpath("cache"), "jdtls")
local opts = spec.opts(nil, {
  project_name = function(root)
    return root and vim.fs.basename(root)
  end,
  jdtls_config_dir = function(name)
    return vim.fs.joinpath(cache, name, "config")
  end,
  jdtls_workspace_dir = function(name)
    return vim.fs.joinpath(cache, name, "workspace")
  end,
})

local function workspace(root)
  return opts.jdtls_workspace_dir(opts.project_name(root))
end

assert(opts.project_name(nil) == nil, "a rootless buffer must keep the upstream fallback")

local root = vim.uv.cwd()
local first = workspace(root)
local state = vim.fs.joinpath(vim.fn.stdpath("state"), "jdtls")
assert(vim.fs.dirname(vim.fs.dirname(first)) == state, "workspace must live under Neovim state")
assert(workspace(vim.fs.joinpath(root, "lua", "..")) == first, "equivalent paths must share a workspace")

local name = vim.fs.basename(root)
local other_checkout = vim.fs.joinpath(root, "another checkout", name)
assert(workspace(other_checkout) ~= first, "same-named checkouts must not share a workspace")
local config = opts.jdtls_config_dir(opts.project_name(root))
assert(vim.fs.dirname(config) == vim.fs.dirname(first), "config and workspace must use the same project key")
assert(config ~= first, "config and workspace must use separate directories")

io.stdout:write(first .. "\n")
