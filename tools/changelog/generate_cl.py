"""
DO NOT MANUALLY RUN THIS SCRIPT.
---------------------------------
This script is designed to generate and push a CL file that can be later compiled.
The body of the changelog is determined by the description of the PR that was merged.
If a commit is pushed without being associated with a PR, or if a PR is missing a CL,
the script is designed to exit as a failure. This is to help keep track of PRs without
CLs and direct commits. See the relating comments in the below source to disable this function.
This script depends on the tags.yml file located in the same directory. You can use that
file to configure the exact tags you'd like this script to use when generating changelog entries.
If this is being used in a /tg/ or Bee downstream, the default tags should work.
Expected environment variables:
-----------------------------------
GITHUB_REPOSITORY: Github action variable representing the active repo (Action provided)
GITHUB_TOKEN: GitHub App installation token or the workflow's automatic GitHub token
GITHUB_SHA: The SHA associated with the commit that triggered the action (Action provided)
"""
import os
import io
import re
from pathlib import Path
from ruamel import yaml
from github import Github, GithubException

CL_BODY = re.compile(r":cl:([^\r\n]+)?\r?\n((.|\n|\r)+?)\r?\n\/:cl:", re.MULTILINE)
CL_SPLIT = re.compile(r"(^\w+):\s+(\w.+)", re.MULTILINE)

# Blessed is the GoOnStAtIoN birb ZeWaKa for thinking of this first
repo = os.getenv("GITHUB_REPOSITORY")
token = os.getenv("GITHUB_TOKEN")
sha = os.getenv("GITHUB_SHA")

git = Github(token)
repo = git.get_repo(repo)
commit = repo.get_commit(sha)
pr_list = commit.get_pulls()

if not pr_list.totalCount:
    print("Direct commit detected")
    exit(0) # Change to '0' if you do not want the action to fail when a direct commit is detected

pr = pr_list[0]

pr_body = pr.body
pr_number = pr.number
pr_author = pr.user.login

write_cl = {}
try:
    cl = CL_BODY.search(pr_body)
    cl_list = CL_SPLIT.findall(cl.group(2))
except AttributeError:
    print("No CL found!")
    exit(0) # Change to '0' if you do not want the action to fail when no CL is provided


author = cl.group(1).strip() if cl.group(1) is not None else ""
write_cl['author'] = author if author else pr_author

write_cl['delete-after'] = True

with open(Path.cwd().joinpath("tools/changelog/tags.yml")) as file:
    tags = yaml.safe_load(file)

write_cl['changes'] = []

for k, v in cl_list:
    if k in tags['tags'].keys(): # Check to see if there are any valid tags, as determined by tags.yml
        v = v.rstrip()
        if v not in list(tags['defaults'].values()): # Check to see if the tags are associated with something that isn't the default text
            write_cl['changes'].append({tags['tags'][k]: v})

if write_cl['changes']:
    with io.StringIO() as cl_contents:
        yaml = yaml.YAML()
        yaml.indent(sequence=4, offset=2)
        yaml.dump(write_cl, cl_contents)
        content = cl_contents.getvalue()

    # Keep master protected: add generated entries on a branch for review.
    changelog_path = f"html/changelogs/AutoChangeLog-pr-{pr_number}.yml"
    try:
        repo.get_contents(changelog_path, ref="master")
        print(f"Changelog for PR #{pr_number} already exists on master.")
        exit(0)
    except GithubException as error:
        if error.status != 404:
            raise

    branch = f"auto/changelog-pr-{pr_number}"
    try:
        repo.get_git_ref(f"heads/{branch}")
    except GithubException as error:
        if error.status != 404:
            raise
        repo.create_git_ref(ref=f"refs/heads/{branch}", sha=repo.get_branch("master").commit.sha)

    # Let GitHub sign both operations as the authenticated bot by omitting author and committer.
    try:
        existing_file = repo.get_contents(changelog_path, ref=branch)
        if existing_file.decoded_content.decode("utf-8") != content:
            repo.update_file(
                changelog_path,
                f"Update automatic changelog for PR #{pr_number}",
                content,
                existing_file.sha,
                branch=branch,
            )
    except GithubException as error:
        if error.status != 404:
            raise
        repo.create_file(
            changelog_path,
            f"Automatic changelog generation for PR #{pr_number}",
            content=content,
            branch=branch,
        )

    pulls = repo.get_pulls(state="open", head=f"{repo.owner.login}:{branch}", base="master")
    if not pulls.totalCount:
        repo.create_pull(
            title=f"Automatic changelog for PR #{pr_number}",
            body=f"Generated changelog entry for [PR #{pr_number}]({pr.html_url}).",
            head=branch,
            base="master",
        )
    print(f"Opened or updated changelog PR for PR #{pr_number}.")
else:
    print("No CL changes detected!")
    exit(0) # Change to a '1' if you want the action to count lacking CL changes as a failure
