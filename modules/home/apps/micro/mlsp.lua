-- Replaces mlsp's own config.lua
local defaultLanguageServerOptions = {
    shortName = nil,
    cmd = "",
    args = {},
    filetypes = nil,
    initializationOptions = nil,
    onInitialized = nil,
}

languageServer = {
    basedpyright = { shortName = "pyright", cmd = "basedpyright-langserver", args = {"--stdio"} },
    bashls = { shortName = "bash", cmd = "bash-language-server", args = {"start"} },
    cssls = { shortName = "css", cmd = "vscode-css-language-server", args = {"--stdio"} },
    htmlls = { shortName = "html", cmd = "vscode-html-language-server", args = {"--stdio"} },
    jsonls = { shortName = "json", cmd = "vscode-json-language-server", args = {"--stdio"} },
    kotlinls = { shortName = "kotlin", cmd = "kotlin-language-server" },
    nilServer = {
        shortName = "nil",
        cmd = "nil",
        initializationOptions = { formatting = { command = {"nixfmt"} } },
    },
    ruff = {
        cmd = "ruff",
        args = {"server"},
        onInitialized = function(client)
            client.serverCapabilities.hoverProvider = false
        end,
    },
    taplo = { cmd = "taplo", args = {"lsp", "stdio"} },
    texlab = { cmd = "texlab" },
    tsls = { shortName = "ts", cmd = "typescript-language-server", args = {"--stdio"} },
    yamlls = { shortName = "yaml", cmd = "yaml-language-server", args = {"--stdio"} },
}

defaultLanguageServerOptions.__index = defaultLanguageServerOptions
for _, server in pairs(languageServer) do
    setmetatable(server, defaultLanguageServerOptions)
end

gotoMode = {
    default     = "default",
    currentPane = "currentPane",
}

local servers = {
    css        = { languageServer.cssls },
    html       = { languageServer.htmlls },
    javascript = { languageServer.tsls },
    json       = { languageServer.jsonls },
    kotlin     = { languageServer.kotlinls },
    nix        = { languageServer.nilServer },
    python     = { languageServer.basedpyright, languageServer.ruff },
    shell      = { languageServer.bashls },
    tex        = { languageServer.texlab },
    toml       = { languageServer.taplo },
    typescript = { languageServer.tsls },
    yaml       = { languageServer.yamlls },
}

local defaults = {}
for filetype, list in pairs(servers) do
    defaults[filetype] = list[1]
end

settings = {
    tabAutocomplete = true,
    autostart = servers,
    defaultLanguageServer = defaults,
    ignoreBuffersWithUnknownFiletype = true,
    showDiagnostics = {
        error       = true,
        warning     = true,
        information = true,
        hint        = false
    },
    gotoMode = gotoMode.default,
}
