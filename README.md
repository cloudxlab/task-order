# Task order

Create tasks as a dependency graph and get them back in topological order. It is one static page with no build step.

## Add tasks

| Type | Result |
| --- | --- |
| `Design > Build > Ship` | A chain, in that order |
| `Design > Build, Docs > Ship` | Build and Docs both follow Design, and Ship waits for both |
| `Ship < Tests, Docs` | Ship waits for Tests and Docs |
| `#3 > Ship` | Ship waits for the task numbered 3 |

`#3` means the number shown on the task when you press Add. The link stays with that task if the numbers change later.

You can also paste a list, or drag the **+** on one task onto another. With a task selected, Tab adds the next one, Enter adds one beside it, Space marks it done, F2 renames it and Delete removes it.

The list is grouped into steps, and tasks in the same step can be done in any order. Links that would create a loop are refused.

## Make tasks from a story

Press **From a story**, paste free-flowing text, and Claude or OpenAI finds the tasks and what each one waits for. They are added to your graph as one change, so Undo takes them all back.

This needs your own API key from [Claude](https://platform.claude.com/settings/keys) or [OpenAI](https://platform.openai.com/api-keys), and the cost is billed to it. The page calls the provider you pick directly: Anthropic through its official SDK, bundled in `lib/`, and OpenAI through its Responses API. The models are `claude-opus-5-6` and `gpt-6.2-sol`, set in `index.html`. The key is kept only until you close the page, unless you choose to have the browser remember it. A remembered key is in local storage, which other pages on the same site can read.

## Make tasks with any AI agent

Press **Format for AI** to copy a full description of the text format. Give it to ChatGPT, Claude or another agent with a description of your work, then paste the answer into the box at the top of the page. No API key is needed. The description lives in `index.html`, so update it there if the format changes.

## Where tasks are saved

In your browser's local storage. They don't sync between browsers or devices. Nothing is uploaded, except a story you choose to send to Anthropic or OpenAI.

## Run it

Open `index.html` in a browser.

## Publish it

`./publish.sh ../Folio` creates the GitHub repository and turns on GitHub Pages, using the same account and git settings as the project you point it to. Run it again to push later changes you have committed.
