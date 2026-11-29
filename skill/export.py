"""Export the live Alexa skill manifest and interaction model into skill-package/.

Run once (or whenever the skill is changed in the console) on a machine with
the ask CLI logged in:

    python3 skill/export.py <skill-id> [locale] [stage]

The output is what `ask deploy -t skill-metadata` reads back.
"""
import json
import pathlib
import subprocess
import sys

HERE = pathlib.Path(__file__).resolve().parent
PKG = HERE / "skill-package"


def smapi(*args):
    out = subprocess.run(["ask", "smapi", *args], check=True, capture_output=True, text=True).stdout
    return json.loads(out)


def main():
    if len(sys.argv) < 2:
        sys.exit(__doc__)
    skill_id = sys.argv[1]
    locale = sys.argv[2] if len(sys.argv) > 2 else "en-GB"
    stage = sys.argv[3] if len(sys.argv) > 3 else "development"

    manifest = smapi("get-skill-manifest", "-s", skill_id, "-g", stage)
    if "manifest" in manifest and "publishingInformation" not in manifest:
        manifest = manifest["manifest"]
    (PKG).mkdir(parents=True, exist_ok=True)
    (PKG / "skill.json").write_text(json.dumps({"manifest": manifest}, indent=2) + "\n")

    model = smapi("get-interaction-model", "-s", skill_id, "-g", stage, "-l", locale)
    model = model.get("interactionModel", model)
    model_dir = PKG / "interactionModels" / "custom"
    model_dir.mkdir(parents=True, exist_ok=True)
    (model_dir / f"{locale}.json").write_text(json.dumps({"interactionModel": model}, indent=2) + "\n")

    # ask CLI project files. Terraform owns the Lambda, so no
    # skillInfrastructure entry: `ask deploy` must never touch the function.
    (HERE / "ask-resources.json").write_text(json.dumps({
        "askcliResourcesVersion": "2020-03-31",
        "profiles": {
            "default": {
                "skillMetadata": {"src": "./skill-package"},
                "code": {},
            }
        },
    }, indent=2) + "\n")

    states_dir = HERE / ".ask"
    states_dir.mkdir(exist_ok=True)
    (states_dir / "ask-states.json").write_text(json.dumps({
        "askcliStatesVersion": "2020-03-31",
        "profiles": {"default": {"skillId": skill_id, "code": {}}},
    }, indent=2) + "\n")

    endpoint = manifest.get("apis", {}).get("custom", {}).get("endpoint", {})
    print(f"Wrote skill-package/ for {skill_id} ({locale}, {stage}).")
    print(f"Manifest endpoint: {endpoint.get('uri', '(none)')}")
    print("Check it matches the Terraform lambda_arn output.")


if __name__ == "__main__":
    main()
