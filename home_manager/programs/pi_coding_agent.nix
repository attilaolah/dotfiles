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
      baseUrl = "http://localhost:10985/v1";
      apiKey = "local";
      models = [
        {
          id = qwen;
          contextWindow = 262144;
          maxTokens = 8192;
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
      enabledModels = [
        qwen
        "gpt-5.6-*"
        "gpt-6-*"
      ];
    };
  };

  home.file.".pi/agent/mcp.json".source = config.xdg.configFile."mcp/mcp.json".source;
}
