defmodule ElixirIpsum.MixProject do
  use Mix.Project

  def project do
    [
      app: :elixir_ipsum,
      version: "1.0.0",
      elixir: "~> 1.20",
      elixirc_paths: elixirc_paths(Mix.env()),
      start_permanent: Mix.env() == :prod,
      deps: deps(),
      aliases: aliases(),
      compilers: [:phoenix_live_view] ++ Mix.compilers(),
      listeners: [Phoenix.CodeReloader]
    ]
  end

  def application do
    [
      mod: {ElixirIpsum.Application, []},
      extra_applications: [:logger, :runtime_tools]
    ]
  end

  def cli, do: [preferred_envs: [check: :test]]

  defp elixirc_paths(:test), do: ["lib", "test/support"]
  defp elixirc_paths(_), do: ["lib"]

  defp deps do
    [
      {:phoenix, "~> 1.8.19"},
      {:phoenix_html, "~> 4.4"},
      # Only for HEEx templates. There are no LiveViews in this app.
      {:phoenix_live_view, "~> 1.2"},
      {:phoenix_live_reload, "~> 1.7", only: :dev},
      {:open_api_spex, "~> 3.22"},
      {:jason, "~> 1.4"},
      {:bandit, "~> 1.16"}
    ]
  end

  defp aliases do
    [check: ["format --check-formatted", "compile --warnings-as-errors", "test"]]
  end
end
