---
name: second-opinion
description: Review a change in parallel with a local Ollama model and compare both results. Testing only.
argument-hint: "[commit | range] [model]"
disable-model-invocation: true
---

# Parallel review with local Ollama

Arguments: `$ARGUMENTS`

- First argument: a commit (reviewed with `git show`) or a range containing `..` (reviewed with `git diff`). Default: `HEAD`.
- Second argument: the Ollama model. Default: `qwen2.5-coder:14b`.

## Steps

1. **Check Ollama.** `GET http://localhost:11434/api/tags` with a 5 second timeout. Stop with a clear message if Ollama is not reachable or the model is not in the list (show the installed models).

2. **Start Ollama's review in the background.** In the session's scratchpad directory:
   - Save the diff to `diff.txt`.
   - Build `ollama-req.json` with `jq -n --rawfile`, never by pasting the diff into a shell string:
     - `model`, `stream: false`, `keep_alive: "30m"`
     - `options.num_ctx`: at least 16384; raise it if the diff is large (roughly 1 token per 3 characters, plus room for the answer), within what the model supports
     - system message: "You are a careful senior code reviewer. Review the git change below for correctness bugs, edge cases, missing tests and unclear code. For each finding give file, line, what is wrong and a concrete failure scenario. If you find nothing real, say so. Do not invent issues."
     - user message: the diff
   - Send `POST http://localhost:11434/api/chat` with `curl -s -m 600 -A ollama-review-check -d @ollama-req.json`, saving the answer to `ollama-review.json`. Run it as a background Bash command.

3. **Review the change yourself without waiting.** Read the diff and the connected code (callers, data written, tests), not only the diff.

4. **Compare once Ollama has finished.** Read `ollama-review.json` (`.message.content`, `.total_duration`, `.prompt_eval_count`). Check every Ollama finding against the actual code before accepting it.

5. **Report:**
   - findings both found
   - real findings only you found
   - real findings only Ollama found
   - Ollama findings rejected, each with the reason
   - Ollama's time and prompt token count, and whether the prompt may have been cut off by `num_ctx`
   - full paths of the saved request and answer files

Only report findings you verified in the code. Change nothing in the repository.
