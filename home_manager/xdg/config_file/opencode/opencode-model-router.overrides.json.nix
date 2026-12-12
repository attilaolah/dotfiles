{
  activePreset = "openai";
  presets = let
    proxy = "headroom";

    gpt = model: variant: {inherit variant;} // wrap "gpt-${model}";
    claude = model: wrap "claude-${model}";
    wrap = model: {model = "${proxy}/${model}";};
  in {
    openai = {
      fast = gpt "6-luna" "low";
      medium = gpt "6.1-terra" "high";
      heavy = gpt "6.2-sol" "xhigh";
    };
    anthropic = {
      fast = claude "haiku-5-5";
      medium = claude "sonnet-5-5";
      heavy = claude "opus-5-5";
    };
  };
  fallback.global = {
    openai = []; # no fallback
    anthropic = ["openai"];
  };
}
