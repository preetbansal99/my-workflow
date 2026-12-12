#!/usr/bin/env python3
"""
IMPROVE_DESCRIPTION.PY - Improve skill description using OpenClaw agent CLI

Takes eval results (from run_eval.py) and generates an improved
description by running an OpenClaw agent with the failures.

Uses OpenClaw's agent CLI to analyze failures and suggest improvements.
"""

import argparse
import json
import subprocess
import sys
from pathlib import Path


def parse_skill_md(skill_path: Path) -> tuple[str, str, str]:
    """Parse a SKILL.md file, returning (name, description, full_content)."""
    content = (skill_path / "SKILL.md").read_text()
    lines = content.split("\n")

    if lines[0].strip() != "---":
        raise ValueError("SKILL.md missing frontmatter (no opening ---)")

    end_idx = None
    for i, line in enumerate(lines[1:], start=1):
        if line.strip() == "---":
            end_idx = i
            break

    if end_idx is None:
        raise ValueError("SKILL.md missing frontmatter (no closing ---)")

    name = ""
    description = ""
    frontmatter_lines = lines[1:end_idx]
    i = 0
    while i < len(frontmatter_lines):
        line = frontmatter_lines[i]
        if line.startswith("name:"):
            name = line[len("name:") :].strip().strip('"').strip("'")
        elif line.startswith("description:"):
            value = line[len("description:") :].strip()
            if value in (">", "|", ">-", "|-"):
                continuation_lines: list[str] = []
                i += 1
                while i < len(frontmatter_lines) and (
                    frontmatter_lines[i].startswith("  ")
                    or frontmatter_lines[i].startswith("\t")
                ):
                    continuation_lines.append(frontmatter_lines[i].strip())
                    i += 1
                description = " ".join(continuation_lines)
                continue
            else:
                description = value.strip('"').strip("'")
        i += 1

    return name, description, content


def improve_description(
    skill_name: str,
    skill_content: str,
    current_description: str,
    eval_results: dict,
    history: list[dict],
    agent_id: str = "main",
    log_dir: Path | None = None,
    iteration: int | None = None,
) -> str:
    """Call OpenClaw agent to improve the description based on eval results."""
    failed_triggers = [
        r for r in eval_results["results"] if r["should_trigger"] and not r["pass"]
    ]
    false_triggers = [
        r for r in eval_results["results"] if not r["should_trigger"] and not r["pass"]
    ]

    train_score = (
        f"{eval_results['summary']['passed']}/{eval_results['summary']['total']}"
    )
    scores_summary = f"Train: {train_score}"

    prompt = f"""You are optimizing a skill description for an OpenClaw skill called "{skill_name}". A "skill" is a reusable prompt with progressive disclosure -- there's a title and description that the agent sees when deciding whether to use the skill, and then if it does use the skill, it reads the SKILL.md file which has lots more details.

The description appears in the agent's available skills list. When a user sends a query, the agent decides whether to invoke the skill based solely on the title and this description. Your goal is to write a description that triggers for relevant queries, and doesn't trigger for irrelevant ones.

Here's the current description:
<current_description>
"{current_description}"
</current_description>

Current scores ({scores_summary}):
<scores_summary>
"""

    if failed_triggers:
        prompt += "FAILED TO TRIGGER (should have triggered but didn't):\n"
        for r in failed_triggers:
            prompt += (
                f'  - "{r["query"]}" (triggered {r["triggers"]}/{r["runs"]} times)\n'
            )
        prompt += "\n"

    if false_triggers:
        prompt += "FALSE TRIGGERS (triggered but shouldn't have):\n"
        for r in false_triggers:
            prompt += (
                f'  - "{r["query"]}" (triggered {r["triggers"]}/{r["runs"]} times)\n'
            )
        prompt += "\n"

    if history:
        prompt += "PREVIOUS ATTEMPTS (do NOT repeat these — try something structurally different):\n\n"
        for h in history:
            train_s = f"{h.get('passed', 0)}/{h.get('total', 0)}"
            prompt += f"<attempt score={train_s}>\n"
            prompt += f'Description: "{h["description"]}"\n'
            if "results" in h:
                prompt += "Train results:\n"
                for r in h["results"]:
                    status = "PASS" if r["pass"] else "FAIL"
                    prompt += f'  [{status}] "{r["query"][:80]}" (triggered {r["triggers"]}/{r["runs"]})\n'
            if h.get("note"):
                prompt += f"Note: {h['note']}\n"
            prompt += "</attempt>\n\n"

    prompt += f"""</scores_summary>

Skill content (for context on what the skill does):
<skill_content>
{skill_content}
</skill_content>

Based on the failures, write a new and improved description that is more likely to trigger correctly. When I say "based on the failures", it's a bit of a tricky line to walk because we don't want to overfit to the specific cases you're seeing. So what I DON'T want you to do is produce an ever-expanding list of specific queries that this skill should or shouldn't trigger for. Instead, try to generalize from the failures to broader categories of user intent and situations where this skill would be useful or not useful. The reason for this is twofold:

1. Avoid overfitting
2. The list might get loooong and it's injected into ALL queries and there might be a lot of skills, so we don't want to blow too much space on any given description.

Concretely, your description should not be more than about 100-200 words, even if that comes at the cost of accuracy. There is a hard limit of 1024 characters — descriptions over that will be truncated, so stay comfortably under it.

Here are some tips that we've found to work well in writing these descriptions:
- The skill should be phrased in the imperative -- "Use this skill for" rather than "this skill does"
- The skill description should focus on the user's intent, what they are trying to achieve, vs. the implementation details of how the skill works.
- The description competes with other skills for the agent's attention — make it distinctive and immediately recognizable.
- If you're getting lots of failures after repeated attempts, change things up. Try different sentence structures or wordings.

I'd encourage you to be creative and mix up the style in different iterations since you'll have multiple opportunities to try different approaches and we'll just grab the highest-scoring one at the end.

Please respond with only the new description text, nothing else. Do NOT wrap it in XML tags like <new_description>, just give me the plain text.
"""

    try:
        result = subprocess.run(
            ["openclaw", "agent", "--agent", agent_id, "--message", prompt, "--json"],
            capture_output=True,
            text=True,
            timeout=300,
        )

        if result.returncode != 0:
            raise RuntimeError(f"OpenClaw agent failed: {result.stderr}")

        response = json.loads(result.stdout)
        description = (
            response.get("result", {}).get("payloads", [{}])[0].get("text", "")
        )

        import re

        description = re.sub(r"<[^>]+>", "", description).strip().strip('"').strip("'")

        char_count = len(description)
        over_limit = char_count > 1024

        transcript: dict = {
            "iteration": iteration,
            "prompt": prompt,
            "response": description,
            "char_count": char_count,
            "over_limit": over_limit,
        }

        if over_limit:
            shorten_prompt = (
                f"{prompt}\n\n"
                f"---\n\n"
                f"A previous attempt produced this description, which at "
                f"{char_count} characters is over the 1024-character hard limit:\n\n"
                f'"{description}"\n\n'
                f"Rewrite it to be under 1024 characters while keeping the most "
                f"important trigger words and intent coverage. Respond with only "
                f"the new description, no XML tags or explanations."
            )
            result = subprocess.run(
                [
                    "openclaw",
                    "agent",
                    "--agent",
                    agent_id,
                    "--message",
                    shorten_prompt,
                    "--json",
                ],
                capture_output=True,
                text=True,
                timeout=300,
            )

            if result.returncode != 0:
                raise RuntimeError(f"OpenClaw agent failed: {result.stderr}")

            response = json.loads(result.stdout)
            shortened = (
                response.get("result", {}).get("payloads", [{}])[0].get("text", "")
            )
            shortened = re.sub(r"<[^>]+>", "", shortened).strip().strip('"').strip("'")

            transcript["rewrite_prompt"] = shorten_prompt
            transcript["rewrite_response"] = shortened
            transcript["rewrite_char_count"] = len(shortened)
            description = shortened

        transcript["final_description"] = description

        if log_dir:
            log_dir.mkdir(parents=True, exist_ok=True)
            log_file = log_dir / f"improve_iter_{iteration or 'unknown'}.json"
            log_file.write_text(json.dumps(transcript, indent=2))

        return description

    except subprocess.TimeoutExpired:
        raise RuntimeError("OpenClaw agent timed out after 300 seconds")
    except json.JSONDecodeError as e:
        raise RuntimeError(f"Failed to parse OpenClaw response: {e}")
    except Exception as e:
        raise RuntimeError(f"Failed to improve description: {e}")


def main():
    parser = argparse.ArgumentParser(
        description="Improve a skill description based on eval results"
    )
    parser.add_argument(
        "--eval-results",
        required=True,
        help="Path to eval results JSON (from run_eval.py)",
    )
    parser.add_argument("--skill-path", required=True, help="Path to skill directory")
    parser.add_argument(
        "--agent-id",
        default="main",
        help="OpenClaw agent ID to use (default: main)",
    )
    parser.add_argument(
        "--history",
        default=None,
        help="Path to history JSON (previous attempts)",
    )
    parser.add_argument(
        "--verbose",
        action="store_true",
        help="Print thinking to stderr",
    )
    parser.add_argument(
        "--log-dir",
        default=None,
        help="Directory to save iteration logs",
    )
    args = parser.parse_args()

    skill_path = Path(args.skill_path)
    if not (skill_path / "SKILL.md").exists():
        print(f"Error: No SKILL.md found at {skill_path}", file=sys.stderr)
        sys.exit(1)

    eval_results = json.loads(Path(args.eval_results).read_text())
    history = []
    if args.history:
        history = json.loads(Path(args.history).read_text())

    name, _, content = parse_skill_md(skill_path)
    current_description = eval_results.get("description", "")

    if args.verbose:
        print(f"Current: {current_description}", file=sys.stderr)
        print(
            f"Score: {eval_results['summary']['passed']}/{eval_results['summary']['total']}",
            file=sys.stderr,
        )

    log_dir = Path(args.log_dir) if args.log_dir else None

    new_description = improve_description(
        skill_name=name,
        skill_content=content,
        current_description=current_description,
        eval_results=eval_results,
        history=history,
        agent_id=args.agent_id,
        log_dir=log_dir,
        iteration=None,
    )

    if args.verbose:
        print(f"Improved: {new_description}", file=sys.stderr)

    output = {
        "description": new_description,
        "history": history
        + [
            {
                "description": current_description,
                "passed": eval_results["summary"]["passed"],
                "failed": eval_results["summary"]["failed"],
                "total": eval_results["summary"]["total"],
                "results": eval_results["results"],
            }
        ],
    }
    print(json.dumps(output, indent=2))


if __name__ == "__main__":
    main()
