final: prev: {
  hermes-agent = prev.llm-agents.hermes-agent.override {
    hermes-agent-unwrapped = prev.llm-agents.hermes-agent.unwrapped.overridePythonAttrs (
      old:
        assert final.lib.assertMsg (old.version == "1.1.2")
        "hermes-agent updated to ${old.version}; check if workarounds are still needed"; {
          # Relax httptools<0.9,>=0.6.3 until upstream supports httptools 0.9.x.
          pythonRelaxDeps = assert final.lib.assertMsg
          (!(builtins.elem "httptools" (old.pythonRelaxDeps or [])))
          "llm-agents already relaxes httptools for hermes-agent; drop the workaround";
            (old.pythonRelaxDeps or []) ++ ["httptools"];

          # pname ("hermes-agent-unwrapped") and version ("1.1.2") don't match wheel metadata ("hermes-agent" / "1.0.6").
          dontCheckPythonMetadata =
            assert final.lib.assertMsg
            (!(old.dontCheckPythonMetadata or false))
            "llm-agents already sets dontCheckPythonMetadata for hermes-agent; drop the workaround";
            assert final.lib.assertMsg
            (old.pname != "hermes-agent")
            "hermes-agent-unwrapped pname is now \"hermes-agent\"; check if dontCheckPythonMetadata is still needed"; true;
        }
    );
  };
}
