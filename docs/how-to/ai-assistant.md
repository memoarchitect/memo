# Build a model with an AI assistant

An AI assistant can guide you through a MEMO model. It asks about your device, writes the SysML, runs the check and tells you what is still open. You need to know your device, not SysML.

The instructions it follows are the skills in the GitHub repository [memo-skills](https://github.com/memoarchitect/memo-skills). They work with the MEMO 2 packages that you have installed, and nothing in your project has to change.

## Start with one prompt

Give this to an assistant that can read GitHub, and answer its questions:

```text
Guide me through a MEMO model of my medical device. Follow skills/memo-guide/SKILL.md, and the files it refers to, in the
GitHub repository memoarchitect/memo-skills (branch main).
```

An assistant without access to your project folder can write the model but cannot check it. Run `memo validate` yourself.

## Install the skills in Claude Code

```text
/plugin marketplace add memoarchitect/memo-skills
/plugin install memo@memo-skills
```

Then open your project and say what you want. For another assistant, see the [README of memo-skills](https://github.com/memoarchitect/memo-skills#install).

## What you can ask

| Say | The assistant |
| --- | --- |
| "Guide me through the model" | Follows one scenario through all layers first, then widens the model |
| "What is missing?" | Goes through the steps and says which are done, which are open and why |
| "Let's do the hazards" | Works on that step alone |
| "Bring this specification into the model" | Lists what is new or different, agrees the list with you, then adds it |
| "Explain the model to a clinician" | Retells it without SysML, from what the model says |

## What stays with you

The assistant proposes. Risk estimates, their acceptability, software safety classes, limits and clinical claims are your decisions, and it leaves `TBD` where it has no answer. A model without findings is consistent. It does not show that the device is safe or complies with a standard, so review the changes as you review any design input.
