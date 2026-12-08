{
  config,
  pkgs,
  ...
}: let
  qwen = "qwen4-35b-a3b-gsq-rco-iq3_xxs";
in {
  programs.pi-coding-agent = {
    enable = true;
    package = pkgs.pi-coding-agent;
    models.providers.strata = {
      api = "openai-responses";
      baseUrl = "http://[::1]:10985/v1";
      apiKey = "local";
      models = [
        {
          id = qwen;
          contextWindow = 1024 * 256;
          maxTokens = 1024 * 8;
        }
      ];
    };
    settings = {
      theme = "dark";
      extensions = [
        "+builtin:mcp"
        "+builtin:codemode"
      ];
      defaultTools = ["+codemode"];
      defaultModel = qwen;
      defaultProvider = "strata";
      enabledModels = [qwen];
    };
  };

  home.file.".pi/agent/mcp.json".source = config.xdg.configFile."mcp/mcp.json".source;
}
