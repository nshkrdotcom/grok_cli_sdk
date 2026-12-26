defmodule GrokCliSdk.ArgBuilder do
  @moduledoc "Converts `GrokCliSdk.Options` into Grok CLI argv."

  alias CliSubprocessCore.ProviderFeatures
  alias GrokCliSdk.Options

  @spec build_args(Options.t(), String.t()) :: [String.t()]
  def build_args(%Options{} = opts, prompt) when is_binary(prompt) do
    []
    |> add_required_flags(opts)
    |> add_model(opts)
    |> add_reasoning_effort(opts)
    |> add_cwd(opts)
    |> add_resume(opts)
    |> add_continue(opts)
    |> add_mode(opts)
    |> add_sandbox(opts)
    |> add_flag("--approve-mcps", opts.approve_mcps)
    |> add_worktree(opts.worktree)
    |> add_pair("--worktree-ref", opts.worktree_base)
    |> add_flag("--skip-worktree-setup", opts.skip_worktree_setup)
    |> add_repeat("--plugin-dir", opts.plugin_dirs)
    |> add_headers(opts.headers)
    |> add_json_pair("--json-schema", opts.output_schema)
    |> add_pair("--max-turns", opts.max_turns)
    |> add_delimited("--tools", opts.tools)
    |> add_delimited("--disallowed-tools", opts.disallowed_tools)
    |> add_repeat("--allow", opts.allow)
    |> add_repeat("--deny", opts.deny)
    |> add_permission(opts.permission_mode)
    |> add_prompt(prompt)
  end

  defp add_prompt(args, "-" <> _ = prompt), do: args ++ ["--", prompt]
  defp add_prompt(args, prompt), do: args ++ [prompt]

  defp add_required_flags(args, %Options{output_format: output_format} = opts) do
    args = args ++ ["-p", "--output-format", output_format]

    if opts.stream_partial_output do
      args ++ ["--include-partial-messages"]
    else
      args
    end
  end

  defp add_model(args, %Options{} = opts), do: add_pair(args, "--model", resolved_model(opts))

  defp add_reasoning_effort(args, %Options{} = opts),
    do: add_pair(args, "--reasoning-effort", resolved_reasoning(opts))

  defp add_cwd(args, %Options{cwd: cwd}), do: add_pair(args, "--cwd", cwd)
  defp add_resume(args, %Options{resume: resume}), do: add_pair(args, "--resume", resume)

  defp add_continue(args, %Options{continue: continue?}),
    do: add_flag(args, "--continue", continue?)

  defp add_mode(args, %Options{mode: mode}) when mode in [nil, :agent, :default], do: args
  defp add_mode(args, %Options{mode: mode}), do: add_pair(args, "--mode", mode)

  defp add_sandbox(args, %Options{sandbox: true}), do: add_pair(args, "--sandbox", "enabled")
  defp add_sandbox(args, %Options{sandbox: false}), do: args
  defp add_sandbox(args, %Options{sandbox: nil}), do: args
  defp add_sandbox(args, %Options{sandbox: value}), do: add_pair(args, "--sandbox", value)

  defp add_worktree(args, true), do: args ++ ["--worktree"]
  defp add_worktree(args, value) when is_binary(value), do: add_pair(args, "--worktree", value)
  defp add_worktree(args, _value), do: args

  defp add_permission(args, permission_mode) do
    args ++ ProviderFeatures.permission_args(:grok, permission_mode || :default)
  end

  defp add_flag(args, _flag, false), do: args
  defp add_flag(args, _flag, nil), do: args
  defp add_flag(args, flag, true), do: args ++ [flag]

  defp add_pair(args, _flag, value) when value in [nil, ""], do: args
  defp add_pair(args, flag, value), do: args ++ [flag, to_string(value)]

  defp add_repeat(args, _flag, []), do: args

  defp add_repeat(args, flag, values) when is_list(values) do
    Enum.reduce(values, args, fn
      value, acc when is_binary(value) and value != "" -> acc ++ [flag, value]
      _other, acc -> acc
    end)
  end

  defp add_delimited(args, _flag, []), do: args

  defp add_delimited(args, flag, values) when is_list(values) do
    joined =
      values
      |> Enum.filter(&(is_binary(&1) and &1 != ""))
      |> Enum.join(",")

    if joined == "", do: args, else: args ++ [flag, joined]
  end

  defp add_json_pair(args, _flag, nil), do: args

  defp add_json_pair(args, flag, value) when is_map(value) do
    args ++ [flag, Jason.encode!(value)]
  end

  defp add_headers(args, headers) when is_list(headers) do
    Enum.reduce(headers, args, fn
      {name, value}, acc when is_binary(name) and is_binary(value) ->
        acc ++ ["--header", "#{String.trim(name)}: #{String.trim(value)}"]

      value, acc when is_binary(value) and value != "" ->
        acc ++ ["--header", value]

      _other, acc ->
        acc
    end)
  end

  defp add_headers(args, _headers), do: args

  defp resolved_model(%Options{model_payload: payload}) when is_map(payload) do
    Map.get(payload, :resolved_model, Map.get(payload, "resolved_model"))
  end

  defp resolved_model(%Options{model: model}), do: model

  defp resolved_reasoning(%Options{model_payload: payload} = opts) when is_map(payload) do
    Map.get(payload, :reasoning, Map.get(payload, "reasoning")) || opts.reasoning_effort
  end

  defp resolved_reasoning(%Options{reasoning_effort: reasoning_effort}), do: reasoning_effort
end
