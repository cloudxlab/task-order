# Task order

Create tasks as a dependency graph and get them back in topological order. It is one static page with no build step.

## Add tasks

| Type | Result |
| --- | --- |
| `Design > Build > Ship` | A chain, in that order |
| `Design > Build, Docs > Ship` | Build and Docs both follow Design, and Ship waits for both |
| `Ship < Tests, Docs` | Ship waits for Tests and Docs |

You can also paste a list, or drag the **+** on one task onto another. With a task selected, Tab adds the next one, Enter adds one beside it, Space marks it done, F2 renames it and Delete removes it.

The list is grouped into steps, and tasks in the same step can be done in any order. Links that would create a loop are refused.

## Where tasks are saved

In your browser's local storage. They are never uploaded, and they don't sync between browsers or devices.

## Run it

Open `index.html` in a browser.

## Publish it

`./publish.sh ../Folio` creates the GitHub repository and turns on GitHub Pages, using the same account and git settings as the project you point it to. Run it again to push later changes you have committed.
