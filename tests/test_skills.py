import re
import shutil
import subprocess
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent


GUIDELINE_NAME = re.compile(r"`(?:\$\{CLAUDE_PLUGIN_ROOT\}/)?(?:guidelines/)?([a-z][a-z0-9-]*\.md)`")
SECTION_REFERENCE = re.compile(r'(?:"([^"]{3,60})"|\*\*([^*]{3,60})\*\*) in `(?:\$\{CLAUDE_PLUGIN_ROOT\}/)?(?:guidelines/)?([a-z][a-z0-9-]*\.md)`')


def guidelines_named_in(text, guidelines):
    return {name for name in GUIDELINE_NAME.findall(text) if (guidelines / name).exists()}


def sections_of(text):
    lines = text.split("\n")
    starts = [i for i, line in enumerate(lines) if re.match(r"#+ |\*\*[^*]{3,60}\*\*", line)]
    sections = {}
    for position, start in enumerate(starts):
        end = starts[position + 1] if position + 1 < len(starts) else len(lines)
        heading = re.match(r"#+ (.+)|\*\*([^*]{3,60}?)[:.]?\*\*", lines[start])
        name = (heading.group(1) or heading.group(2)).strip()
        sections.setdefault(name, "\n".join(lines[start:end]))
    return sections


def guidelines_missing_one_level_down(plugin):
    guidelines = plugin / "guidelines"
    sections = {path.name: sections_of(path.read_text()) for path in guidelines.glob("*.md")}
    missing = []
    for skill in sorted(plugin.glob("skills/*/SKILL.md")):
        text = skill.read_text()
        named = guidelines_named_in(text, guidelines)
        for quoted, bold, guideline in SECTION_REFERENCE.findall(" ".join(text.split())):
            section = sections.get(guideline, {}).get(quoted or bold)
            if section is None:
                continue
            for needed in guidelines_named_in(section, guidelines) - named - {guideline}:
                missing.append(f"{skill.parent.name} uses {quoted or bold} in {guideline}, which relies on {needed}")
    return sorted(set(missing))


SKILLS_USING_ALL_OF_GIT_WORKFLOW = {"3-organize-commits", "4-open-pr", "5-handle-review", "multi-phase-plan"}
ORGANIZING_AND_PR_HEADINGS = ("Commit Organization Strategy", "Reviewing a PR")
GIT_WORKFLOW = re.compile(r"`(?:\$\{CLAUDE_PLUGIN_ROOT\}/)?(?:guidelines/)?git-workflow\.md`")
ENDS_IN_A_SECTION_NAME = re.compile(r'(?:"[^"]{3,60}"|\*\*[^*]{3,60}\*\*) in $')


def sections_under(text, heading):
    part = text.split(f"\n## {heading}\n", 1)[1].split("\n## ", 1)[0]
    return {heading} | set(sections_of(part))


def organizing_and_pr_sections(plugin):
    text = (plugin / "guidelines" / "git-workflow.md").read_text()
    return set().union(*(sections_under(text, heading) for heading in ORGANIZING_AND_PR_HEADINGS))


def git_workflow_beyond_what_the_skill_uses(plugin):
    organizing_and_pr = organizing_and_pr_sections(plugin)
    found = []
    for skill in sorted(plugin.glob("skills/*/SKILL.md")):
        if skill.parent.name in SKILLS_USING_ALL_OF_GIT_WORKFLOW:
            continue
        text = " ".join(skill.read_text().split())
        if any(not ENDS_IN_A_SECTION_NAME.search(text[:match.start()]) for match in GIT_WORKFLOW.finditer(text)):
            found.append(f"{skill.parent.name} names all of git-workflow.md")
        for quoted, bold, guideline in SECTION_REFERENCE.findall(text):
            if guideline == "git-workflow.md" and (quoted or bold) in organizing_and_pr:
                found.append(f"{skill.parent.name} uses {quoted or bold} in git-workflow.md")
    return sorted(set(found))


class StaticChecks(unittest.TestCase):
    def copy_of_the_repository(self):
        directory = tempfile.TemporaryDirectory()
        self.addCleanup(directory.cleanup)
        copy = Path(directory.name)
        shutil.copytree(ROOT / "plugins" / "aido" / "skills", copy / "plugins" / "aido" / "skills")
        shutil.copytree(ROOT / "plugins" / "aido" / "guidelines", copy / "plugins" / "aido" / "guidelines")
        shutil.copytree(ROOT / "plugins" / "aido" / "evals", copy / "plugins" / "aido" / "evals", ignore=shutil.ignore_patterns("results"))
        shutil.copytree(ROOT / "docs" / "readme", copy / "docs" / "readme")
        shutil.copy(ROOT / "README.md", copy / "README.md")
        (copy / "tests").mkdir()
        shutil.copy(ROOT / "tests" / "skills.sh", copy / "tests" / "skills.sh")
        return copy

    def run_checks(self, copy):
        return subprocess.run(["bash", str(copy / "tests" / "skills.sh")], capture_output=True, text=True)

    def replace_in(self, path, old, new):
        text = path.read_text()
        self.assertIn(old, text)
        path.write_text(text.replace(old, new))

    def test_every_skill_names_the_guidelines_its_sections_rely_on(self):
        missing = guidelines_missing_one_level_down(ROOT / "plugins" / "aido")

        self.assertEqual(missing, [])

    def test_a_section_relying_on_a_guideline_the_skill_does_not_name_is_found(self):
        copy = self.copy_of_the_repository()
        guideline = copy / "plugins" / "aido" / "guidelines" / "pr-roadmap.md"
        self.replace_in(guideline, "## PR Roadmap Format\n", "## PR Roadmap Format\n\nAs \"Don't Generate Tests in a Loop\" in `testing-principles.md` describes.\n")

        missing = guidelines_missing_one_level_down(copy / "plugins" / "aido")

        self.assertIn("multi-phase-plan uses PR Roadmap Format in pr-roadmap.md, which relies on testing-principles.md", missing)

    def test_only_the_skills_that_organize_commits_or_open_or_review_a_pr_use_all_of_git_workflow(self):
        found = git_workflow_beyond_what_the_skill_uses(ROOT / "plugins" / "aido")

        self.assertEqual(found, [])

    def test_a_skill_loading_all_of_git_workflow_without_organizing_commits_is_found(self):
        copy = self.copy_of_the_repository()
        skill = copy / "plugins" / "aido" / "skills" / "multi-phase-sync" / "SKILL.md"
        skill.write_text(skill.read_text() + "\nLoad `${CLAUDE_PLUGIN_ROOT}/guidelines/git-workflow.md`.\n")

        found = git_workflow_beyond_what_the_skill_uses(copy / "plugins" / "aido")

        self.assertIn("multi-phase-sync names all of git-workflow.md", found)

    def test_a_skill_using_the_organizing_rules_without_organizing_commits_is_found(self):
        copy = self.copy_of_the_repository()
        skill = copy / "plugins" / "aido" / "skills" / "multi-phase-sync" / "SKILL.md"
        skill.write_text(skill.read_text() + '\nShape them as "Shape by Mode" in `git-workflow.md` describes.\n')

        found = git_workflow_beyond_what_the_skill_uses(copy / "plugins" / "aido")

        self.assertIn("multi-phase-sync uses Shape by Mode in git-workflow.md", found)

    def test_a_skill_using_a_section_added_under_the_organizing_rules_without_organizing_commits_is_found(self):
        copy = self.copy_of_the_repository()
        guideline = copy / "plugins" / "aido" / "guidelines" / "git-workflow.md"
        self.replace_in(guideline, "### Shape by Mode\n", "### Squashing Fixups\n\nSquash each fixup into its commit.\n\n### Shape by Mode\n")
        skill = copy / "plugins" / "aido" / "skills" / "multi-phase-sync" / "SKILL.md"
        skill.write_text(skill.read_text() + '\nSquash them as "Squashing Fixups" in `git-workflow.md` describes.\n')

        found = git_workflow_beyond_what_the_skill_uses(copy / "plugins" / "aido")

        self.assertIn("multi-phase-sync uses Squashing Fixups in git-workflow.md", found)

    def test_the_test_driven_cycle_leaves_out_what_the_agent_does_unasked_or_other_guidelines_say(self):
        tdd = (ROOT / "plugins" / "aido" / "guidelines" / "tdd.md").read_text()
        cycle = tdd[:tdd.index("## The Modes")]

        dropped = [rule for rule in (
            "write the tests before the code they cover",
            "add or change tests for each change",
            "add only the most valuable and relevant tests",
            "commit stand-alone refactoring",
            "Then start the next unit",
        ) if rule in cycle]

        self.assertEqual(dropped, [])

    def test_the_repository_passes(self):
        result = self.run_checks(self.copy_of_the_repository())

        self.assertEqual(result.returncode, 0, result.stdout)

    def test_a_reference_to_a_missing_section_fails(self):
        copy = self.copy_of_the_repository()
        self.replace_in(copy / "plugins" / "aido" / "guidelines" / "tdd.md", "## The Modes", "## The Ways")

        result = self.run_checks(copy)

        self.assertEqual(result.returncode, 1)
        self.assertIn('FAIL - "The Modes" exists in guidelines/tdd.md', result.stdout)

    def test_a_bold_reference_to_a_heading_fails(self):
        copy = self.copy_of_the_repository()
        skill = copy / "plugins" / "aido" / "skills" / "2-implement" / "SKILL.md"
        skill.write_text(skill.read_text() + '\nAs **The Modes** in `tdd.md` describes.\n')

        result = self.run_checks(copy)

        self.assertEqual(result.returncode, 1)
        self.assertIn("FAIL - **The Modes** is a bold label in guidelines/tdd.md", result.stdout)

    def test_a_reference_to_a_missing_file_fails(self):
        copy = self.copy_of_the_repository()
        (copy / "plugins" / "aido" / "guidelines" / "tdd.md").rename(copy / "plugins" / "aido" / "guidelines" / "tests.md")

        result = self.run_checks(copy)

        self.assertEqual(result.returncode, 1)
        self.assertIn('FAIL - "The Modes" exists in guidelines/tdd.md', result.stdout)

    def test_a_named_guideline_that_does_not_exist_fails(self):
        copy = self.copy_of_the_repository()
        (copy / "plugins" / "aido" / "guidelines" / "pr-roadmap.md").rename(copy / "plugins" / "aido" / "guidelines" / "roadmap.md")

        result = self.run_checks(copy)

        self.assertEqual(result.returncode, 1)
        self.assertIn("FAIL - every guideline and skill the skills name exists, not: guidelines/pr-roadmap.md", result.stdout)

    def test_a_removed_approval_question_fails(self):
        copy = self.copy_of_the_repository()
        self.replace_in(copy / "plugins" / "aido" / "guidelines" / "planning-approvals.md", '"Is the plan approved?"', '"Good?"')

        result = self.run_checks(copy)

        self.assertEqual(result.returncode, 1)
        self.assertIn("FAIL - guidelines/planning-approvals.md keeps: Is the plan approved?", result.stdout)

    def test_a_removed_evidence_rule_fails(self):
        copy = self.copy_of_the_repository()
        skill = copy / "plugins" / "aido" / "skills" / "2-implement" / "SKILL.md"
        self.replace_in(skill, "Never record a criterion as met without its\nevidence.", "Record every criterion.")

        result = self.run_checks(copy)

        self.assertEqual(result.returncode, 1)
        self.assertIn("FAIL - skills/2-implement/SKILL.md keeps: Never record a criterion as met without its evidence", result.stdout)

    def test_a_skill_without_the_ending_block_fails(self):
        copy = self.copy_of_the_repository()
        skill = copy / "plugins" / "aido" / "skills" / "verify" / "SKILL.md"
        self.replace_in(skill, '"Ending a Skill" in', '"Ending" in')

        result = self.run_checks(copy)

        self.assertEqual(result.returncode, 1)
        self.assertIn("FAIL - verify ends with the ending block", result.stdout)

    def test_a_skill_not_starting_with_the_copilot_guideline_fails(self):
        copy = self.copy_of_the_repository()
        skill = copy / "plugins" / "aido" / "skills" / "verify" / "SKILL.md"
        self.replace_in(skill, "# Verify\n", "# Verify\n\nCheck the branch first.\n")

        result = self.run_checks(copy)

        self.assertEqual(result.returncode, 1)
        self.assertIn("FAIL - verify loads the Copilot CLI guideline first", result.stdout)

    def test_a_reference_to_a_missing_skill_fails(self):
        copy = self.copy_of_the_repository()
        self.replace_in(copy / "README.md", "`/aido:verify`", "`/aido:check`")

        result = self.run_checks(copy)

        self.assertEqual(result.returncode, 1)
        self.assertIn("FAIL - /aido:check names an existing skill", result.stdout)

    def test_a_skill_grader_matching_no_skill_fails(self):
        copy = self.copy_of_the_repository()
        grader = copy / "plugins" / "aido" / "evals" / "implement-offers-to-organize" / "graders" / "starts-no-organizing.md"
        self.replace_in(grader, "input_match: 'organize-commits'", "input_match: 'tidy-commits'")

        result = self.run_checks(copy)

        self.assertEqual(result.returncode, 1)
        self.assertIn("FAIL - implement-offers-to-organize/graders/starts-no-organizing.md matches an existing skill", result.stdout)

    def test_another_skill_suggesting_conventions_fails(self):
        copy = self.copy_of_the_repository()
        skill = copy / "plugins" / "aido" / "skills" / "verify" / "SKILL.md"
        skill.write_text(skill.read_text() + "\nFollow `${CLAUDE_PLUGIN_ROOT}/guidelines/evolving-guidelines.md`.\n")

        result = self.run_checks(copy)

        self.assertEqual(result.returncode, 1)
        self.assertIn("FAIL - only 5-handle-review suggests conventions, not verify", result.stdout)

    def test_handling_a_review_without_suggesting_conventions_fails(self):
        copy = self.copy_of_the_repository()
        skill = copy / "plugins" / "aido" / "skills" / "5-handle-review" / "SKILL.md"
        self.replace_in(skill, "guidelines/evolving-guidelines.md", "guidelines/git-workflow.md")

        result = self.run_checks(copy)

        self.assertEqual(result.returncode, 1)
        self.assertIn("FAIL - 5-handle-review suggests conventions", result.stdout)

    def test_review_guidance_restated_in_the_skill_fails(self):
        copy = self.copy_of_the_repository()
        skill = copy / "plugins" / "aido" / "skills" / "5-handle-review" / "SKILL.md"
        skill.write_text(skill.read_text() + "\nWorth examining:\n")

        result = self.run_checks(copy)

        self.assertEqual(result.returncode, 1)
        self.assertIn("FAIL - 5-handle-review points to evolving-guidelines.md instead of restating it", result.stdout)

    def test_a_finding_with_an_old_field_fails(self):
        copy = self.copy_of_the_repository()
        guideline = copy / "plugins" / "aido" / "guidelines" / "specification-structure.md"
        guideline.write_text(guideline.read_text() + "\n- **Competing explanations:** …\n")

        result = self.run_checks(copy)

        self.assertEqual(result.returncode, 1)
        self.assertIn("FAIL - guidelines/specification-structure.md records a finding in the five fields", result.stdout)


    def test_another_copy_of_the_design_check_brief_fails(self):
        copy = self.copy_of_the_repository()
        skill = copy / "plugins" / "aido" / "skills" / "verify" / "SKILL.md"
        skill.write_text(skill.read_text() + "\n- `systemic-refactoring.md` and the rules it points to in\n  `code-standards.md`, copied\n")

        result = self.run_checks(copy)

        self.assertEqual(result.returncode, 1)
        self.assertIn("FAIL - only subagents.md says what a design-check brief copies", result.stdout)

    def test_organizing_commits_explaining_its_test_run_again_fails(self):
        copy = self.copy_of_the_repository()
        skill = copy / "plugins" / "aido" / "skills" / "3-organize-commits" / "SKILL.md"
        skill.write_text(skill.read_text() + "\nThe commits were tested while they were built.\n")

        result = self.run_checks(copy)

        self.assertEqual(result.returncode, 1)
        self.assertIn("FAIL - only git-workflow.md says why organizing commits runs the tests once", result.stdout)

    def test_pointing_into_a_skill_for_a_rule_fails(self):
        copy = self.copy_of_the_repository()
        guideline = copy / "plugins" / "aido" / "guidelines" / "github-issues.md"
        guideline.write_text(guideline.read_text() + "\nFollow the PR description rules in `/aido:4-open-pr`.\n")

        result = self.run_checks(copy)

        self.assertEqual(result.returncode, 1)
        self.assertIn("FAIL - no guideline points into a skill for a rule", result.stdout)

    def test_another_reason_for_not_hard_wrapping_fails(self):
        copy = self.copy_of_the_repository()
        skill = copy / "plugins" / "aido" / "skills" / "4-open-pr" / "SKILL.md"
        skill.write_text(skill.read_text() + "\nGitHub shows a single newline as a line break.\n")

        result = self.run_checks(copy)

        self.assertEqual(result.returncode, 1)
        self.assertIn("FAIL - only github-issues.md says why GitHub bodies aren't hard-wrapped", result.stdout)

    def test_pointing_into_map_architecture_for_the_index_rules_fails(self):
        copy = self.copy_of_the_repository()
        skill = copy / "plugins" / "aido" / "skills" / "verify" / "SKILL.md"
        skill.write_text(skill.read_text() + "\nRead the index as `${CLAUDE_PLUGIN_ROOT}/skills/map-architecture/SKILL.md` describes.\n")

        result = self.run_checks(copy)

        self.assertEqual(result.returncode, 1)
        self.assertIn("FAIL - no skill points into map-architecture for the index rules", result.stdout)

    def test_a_fixture_with_acceptance_results_outside_their_heading_fails(self):
        copy = self.copy_of_the_repository()
        fixture = copy / "plugins" / "aido" / "evals" / "verify-accepts-a-real-test" / "fixture.sh"
        self.replace_in(fixture, "### Acceptance\n\n", "")

        result = self.run_checks(copy)

        self.assertEqual(result.returncode, 1)
        self.assertIn("FAIL - verify-accepts-a-real-test/fixture.sh records acceptance results last, under ### Acceptance", result.stdout)

    def test_a_note_after_the_acceptance_results_fails(self):
        copy = self.copy_of_the_repository()
        fixture = copy / "plugins" / "aido" / "evals" / "implement-review-records-refactorings" / "fixture.sh"
        self.replace_in(fixture, "- AC1: met — `test_todo.sh`\n", "- AC1: met — `test_todo.sh`\n- the final design review was skipped\n")

        result = self.run_checks(copy)

        self.assertEqual(result.returncode, 1)
        self.assertIn("FAIL - implement-review-records-refactorings/fixture.sh records acceptance results last, under ### Acceptance", result.stdout)


    def test_a_verification_report_without_conventions_fails(self):
        copy = self.copy_of_the_repository()
        skill = copy / "plugins" / "aido" / "skills" / "verify" / "SKILL.md"
        self.replace_in(skill, "\n## Conventions\n", "\n## Rules\n")

        result = self.run_checks(copy)

        self.assertEqual(result.returncode, 1)
        self.assertIn("FAIL - the verification report lists conventions after deviations", result.stdout)

    def test_a_skill_naming_a_commit_that_settles_the_spec_fails(self):
        copy = self.copy_of_the_repository()
        skill = copy / "plugins" / "aido" / "skills" / "4-open-pr" / "SKILL.md"
        skill.write_text(skill.read_text() + "\nThe last commit is `revert: docs: feature specification`.\n")

        result = self.run_checks(copy)

        self.assertEqual(result.returncode, 1)
        self.assertIn("FAIL - only closing-the-specification.md, and specification-file.md to read a closed spec, name the commits that settle the spec", result.stdout)

    def test_settling_the_spec_after_the_push_fails(self):
        copy = self.copy_of_the_repository()
        skill = copy / "plugins" / "aido" / "skills" / "4-open-pr" / "SKILL.md"
        self.replace_in(skill, "## Step 0.75: Settle the Specification", "## Settling")
        skill.write_text(skill.read_text() + "\n## Step 5: Settle the Specification\n")

        result = self.run_checks(copy)

        self.assertEqual(result.returncode, 1)
        self.assertIn("FAIL - 4-open-pr settles the spec after the verification offer, before the push", result.stdout)


    def test_the_loop_asking_which_tests_to_run_fails(self):
        copy = self.copy_of_the_repository()
        skill = copy / "plugins" / "aido" / "skills" / "2-implement" / "SKILL.md"
        skill.write_text(skill.read_text() + '\nAsk "Which tests should the loop run after each item?"\n')

        result = self.run_checks(copy)

        self.assertEqual(result.returncode, 1)
        self.assertIn("FAIL - nothing asks which tests the implementation loop runs, not: plugins/aido/skills/2-implement/SKILL.md", result.stdout)

    def test_the_readme_mentioning_the_loop_test_question_fails(self):
        copy = self.copy_of_the_repository()
        readme = copy / "README.md"
        readme.write_text(readme.read_text() + "\nThe loop asks whether to check each item with the whole test suite or only the relevant tests.\n")

        result = self.run_checks(copy)

        self.assertEqual(result.returncode, 1)
        self.assertIn("FAIL - nothing asks which tests the implementation loop runs, not: README.md", result.stdout)

    def test_a_long_guideline_without_contents_fails(self):
        copy = self.copy_of_the_repository()
        guideline = copy / "plugins" / "aido" / "guidelines" / "pr-roadmap.md"
        guideline.write_text(guideline.read_text() + "\nA line.\n" * 50)

        result = self.run_checks(copy)

        self.assertEqual(result.returncode, 1)
        self.assertIn("FAIL - guidelines/pr-roadmap.md opens with its contents", result.stdout)

    def test_contents_missing_a_section_fails(self):
        copy = self.copy_of_the_repository()
        guideline = copy / "plugins" / "aido" / "guidelines" / "code-standards.md"
        guideline.write_text(guideline.read_text() + "\n## A Section Left Out\n")

        result = self.run_checks(copy)

        self.assertEqual(result.returncode, 1)
        self.assertIn("FAIL - guidelines/code-standards.md lists A Section Left Out in its contents", result.stdout)

    def test_a_heading_inside_a_code_block_is_not_a_section(self):
        copy = self.copy_of_the_repository()
        guideline = copy / "plugins" / "aido" / "guidelines" / "tdd.md"
        guideline.write_text(guideline.read_text() + "\n```markdown\n## A Heading In An Example\n```\n")

        result = self.run_checks(copy)

        self.assertNotIn("A Heading In An Example", result.stdout)

if __name__ == "__main__":
    unittest.main()
