defmodule GrokCliSdk.MixProject do
  use Mix.Project

  @app :grok_cli_sdk
  @version "0.5.0"
  @source_url "https://github.com/nshkrdotcom/grok_cli_sdk"
  @homepage_url "https://hex.pm/packages/grok_cli_sdk"
  @docs_url "https://hexdocs.pm/grok_cli_sdk"

  def project do
    [
      app: @app,
      version: @version,
      elixir: "~> 1.19",
      elixirc_paths: elixirc_paths(Mix.env()),
      start_permanent: Mix.env() == :prod,
      deps: deps(),
      aliases: aliases(),
      description: description(),
      package: package(),
      docs: docs(),
      dialyzer: dialyzer(),
      name: "GrokCliSdk",
      source_url: @source_url,
      homepage_url: @homepage_url
    ]
  end

  def application do
    [
      extra_applications: [:logger],
      mod: {GrokCliSdk.Application, []}
    ]
  end

  def cli do
    [
      preferred_envs: [
        ci: :test,
        "test.live": :test
      ]
    ]
  end

  defp elixirc_paths(:test), do: ["lib", "test/support"]
  defp elixirc_paths(_env), do: ["lib"]

  defp deps do
    [
      cli_subprocess_core_dep(),
      {:jason, "~> 1.4.5"},
      {:zoi, "~> 0.19.0 or ~> 0.20.1"},
      {:ex_doc, "~> 0.40.5", only: :dev, runtime: false},
      {:dialyxir, "~> 1.4.9", only: [:dev, :test], runtime: false},
      {:credo, "~> 1.7.19", only: [:dev, :test], runtime: false}
    ]
  end

  defp description do
    "Elixir SDK for the Grok CLI with streaming, governed launch, MCP helpers, and ASM integration."
  end

  defp cli_subprocess_core_dep do
    sibling_dep(:cli_subprocess_core, "~> 0.12.0", "../cli_subprocess_core")
  end

  defp sibling_dep(app, requirement, relative_path) do
    if local_sibling?(relative_path) do
      {app, path: relative_path, override: true}
    else
      {app, requirement}
    end
  end

  defp local_sibling?(relative_path) do
    not hex_packaging_task?() and
      not Enum.member?(Path.split(__DIR__), "deps") and
      File.exists?(Path.expand(Path.join(relative_path, "mix.exs"), __DIR__))
  end

  defp hex_packaging_task? do
    Enum.any?(System.argv(), &(&1 in ["hex.build", "hex.publish"]))
  end

  defp package do
    [
      name: "grok_cli_sdk",
      description: description(),
      licenses: ["MIT"],
      links: %{
        "GitHub" => @source_url,
        "Hex" => @homepage_url,
        "HexDocs" => @docs_url,
        "Changelog" => "#{@source_url}/blob/main/CHANGELOG.md",
        "License" => "#{@source_url}/blob/main/LICENSE",
        "Grok CLI" => "https://x.ai"
      },
      maintainers: ["nshkrdotcom"],
      files: ~w(lib assets guides examples mix.exs README.md LICENSE CHANGELOG.md),
      exclude_patterns: [
        "**/_build/**",
        "**/deps/**",
        "**/doc/**",
        "**/*.beam",
        "**/*.plt",
        "**/*.plt.hash",
        "examples/_output/**"
      ]
    ]
  end

  defp docs do
    [
      main: "readme",
      name: "GrokCliSdk",
      source_ref: "v#{@version}",
      source_url: @source_url,
      homepage_url: @docs_url,
      assets: %{"assets" => "assets"},
      logo: "assets/grok_cli_sdk.svg",
      extras: [
        "README.md": [title: "Overview"],
        "guides/getting-started.md": [title: "Getting Started"],
        "guides/options.md": [title: "Options"],
        "guides/models.md": [title: "Models"],
        "guides/configuration.md": [title: "Configuration"],
        "guides/authentication.md": [title: "Authentication"],
        "guides/streaming.md": [title: "Streaming"],
        "guides/synchronous.md": [title: "Synchronous Runs"],
        "guides/sessions.md": [title: "Sessions"],
        "guides/error-handling.md": [title: "Error Handling"],
        "guides/architecture.md": [title: "Architecture"],
        "guides/governed-launch.md": [title: "Governed Launch"],
        "guides/asm-integration.md": [title: "ASM Integration"],
        "guides/mcp.md": [title: "MCP"],
        "guides/testing.md": [title: "Testing"],
        "guides/provider_behavior_manifest.md": [title: "Provider Behavior Manifest"],
        "guides/migrating-to-0.3.md": [title: "Migrating to 0.3"],
        "examples/README.md": [title: "Examples", filename: "examples"],
        "CHANGELOG.md": [title: "Changelog"],
        LICENSE: [title: "License"]
      ],
      groups_for_extras: [
        "Project Overview": ["README.md"],
        Foundations: [
          "guides/getting-started.md",
          "guides/options.md",
          "guides/models.md",
          "guides/configuration.md",
          "guides/authentication.md"
        ],
        Runtime: [
          "guides/streaming.md",
          "guides/synchronous.md",
          "guides/sessions.md",
          "guides/error-handling.md"
        ],
        "Stack Integration": [
          "guides/architecture.md",
          "guides/governed-launch.md",
          "guides/asm-integration.md",
          "guides/mcp.md"
        ],
        Operations: [
          "guides/provider_behavior_manifest.md",
          "guides/testing.md"
        ],
        Examples: ["examples/README.md"],
        Reference: ["guides/migrating-to-0.3.md", "CHANGELOG.md", "LICENSE"]
      ],
      groups_for_modules: [
        "Public API": [
          GrokCliSdk
        ],
        Configuration: [
          GrokCliSdk.Options,
          GrokCliSdk.Configuration,
          GrokCliSdk.CLI,
          GrokCliSdk.ArgBuilder,
          GrokCliSdk.Models
        ],
        "Commands & Sessions": [
          GrokCliSdk.Command,
          GrokCliSdk.Session,
          GrokCliSdk.MCP
        ],
        "Governed & Runtime": [
          GrokCliSdk.GovernedLaunch,
          GrokCliSdk.Stream,
          GrokCliSdk.Runtime.CLI
        ],
        Types: [
          GrokCliSdk.Types,
          GrokCliSdk.Types.InitEvent,
          GrokCliSdk.Types.MessageEvent,
          GrokCliSdk.Types.ThinkingEvent,
          GrokCliSdk.Types.ToolUseEvent,
          GrokCliSdk.Types.ToolResultEvent,
          GrokCliSdk.Types.ResultEvent,
          GrokCliSdk.Types.ErrorEvent,
          GrokCliSdk.Types.Stats
        ],
        Errors: [GrokCliSdk.Error],
        Internals: [
          GrokCliSdk.Schema,
          GrokCliSdk.Schema.Options,
          GrokCliSdk.Application
        ]
      ]
    ]
  end

  defp dialyzer do
    [
      plt_add_apps: [:mix],
      plt_core_path: "priv/plts/core",
      plt_local_path: "priv/plts"
    ]
  end

  defp aliases do
    [
      ci: [
        "format --check-formatted",
        "compile --warnings-as-errors",
        "test",
        "credo --strict",
        "dialyzer"
      ],
      "examples.all": ["cmd bash examples/run_all.sh"],
      "test.live": ["test --include live"]
    ]
  end
end
