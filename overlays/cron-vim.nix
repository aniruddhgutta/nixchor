(final: prev: {
  cron = prev.cron.override {
    # remove vim hard-dependency
    vim = null;
    lib = prev.lib // {
      getExe' = _: _: "vi";
    };
  };
})
